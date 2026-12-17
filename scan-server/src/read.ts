import Anthropic, { toFile } from "@anthropic-ai/sdk";

import { SYSTEM_PROMPT } from "./schema";

export type Effort = "low" | "medium" | "high" | "xhigh" | "max";

export type ReadOutcome =
  | { kind: "ok"; fields: unknown }
  | { kind: "refused" }
  | { kind: "incomplete" };

/** Which call to Anthropic failed, for the logs. */
export class ReadFailure extends Error {
  constructor(
    readonly step: "upload" | "read",
    readonly cause: unknown,
  ) {
    super(`scan ${step} failed`);
  }
}

/** What the app may send: one PDF, or one photo. */
export const DOCUMENT_TYPES: Record<string, "document" | "image"> = {
  "application/pdf": "document",
  "image/jpeg": "image",
  "image/png": "image",
  "image/webp": "image",
};

/**
 * Claude's answer as the app's result. Pure, so it can be tested without
 * calling the API.
 */
export function interpretResponse(
  response: Pick<Anthropic.Message, "stop_reason" | "content">,
): ReadOutcome {
  if (response.stop_reason === "refusal") return { kind: "refused" };
  if (response.stop_reason === "max_tokens") return { kind: "incomplete" };
  const fields = jsonObjectIn(
    response.content.map((block) => (block.type === "text" ? block.text : "")).join(""),
  );
  return fields === null ? { kind: "incomplete" } : { kind: "ok", fields };
}

/**
 * The JSON object in Claude's reply, tolerating a ```json fence or a short
 * sentence around it; null if there is none. The app checks every field, so
 * the shape is not checked here.
 */
export function jsonObjectIn(text: string): Record<string, unknown> | null {
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  if (start < 0 || end <= start) return null;
  try {
    const value: unknown = JSON.parse(text.slice(start, end + 1));
    return value !== null && typeof value === "object" && !Array.isArray(value)
      ? (value as Record<string, unknown>)
      : null;
  } catch {
    return null;
  }
}

/**
 * Uploads the document, asks Claude to fill SCAN_SCHEMA from it, and deletes
 * the upload again. Uploading (instead of sending the bytes inside the JSON
 * request) keeps the server's own work tiny, which matters on the free plan's
 * 10 ms of CPU per request.
 */
export async function readPolicyDocument(
  client: Anthropic,
  document: { bytes: ArrayBuffer; mediaType: string },
  options: { model: string; effort: Effort },
): Promise<ReadOutcome> {
  const blockType = DOCUMENT_TYPES[document.mediaType];
  if (!blockType) throw new Error("unsupported document type");

  const uploaded = await client.files
    .upload({
      file: await toFile(
        document.bytes,
        blockType === "document" ? "policy.pdf" : "policy-photo.jpg",
        { type: document.mediaType },
      ),
      // Uploads are visible to the whole workspace, so they are deleted right
      // after reading; the expiry is a backstop if that delete fails.
      expires_in_seconds: 3600,
    })
    .catch((error: unknown) => {
      throw new ReadFailure("upload", error);
    });
  try {
    const source = { type: "file" as const, file_id: uploaded.id };
    const response = await client.messages
      .create({
      model: options.model,
      max_tokens: 16000,
      // The instructions (with the ~90-field schema) are the same in every
      // scan, so they are cached: repeat scans within 5 minutes pay a small
      // fraction for them.
      system: [{ type: "text", text: SYSTEM_PROMPT, cache_control: { type: "ephemeral" } }],
      // No output_config.format: the schema is too big for the API's
      // compiled grammar, so it goes in the prompt and the reply is parsed
      // (see schema.ts).
      output_config: { effort: options.effort },
      messages: [
        {
          role: "user",
          content: [
            blockType === "document"
              ? { type: "document", source }
              : { type: "image", source },
            {
              type: "text",
              text: "Read this insurance document. Reply with only the JSON object described above.",
            },
          ],
        },
      ],
      })
      .catch((error: unknown) => {
        throw new ReadFailure("read", error);
      });
    // Token counts only, never document content: used to measure cost per scan.
    console.log(
      JSON.stringify({
        event: "scan",
        stop: response.stop_reason,
        model: options.model,
        input_tokens: response.usage.input_tokens,
        cache_read_tokens: response.usage.cache_read_input_tokens ?? 0,
        cache_write_tokens: response.usage.cache_creation_input_tokens ?? 0,
        output_tokens: response.usage.output_tokens,
      }),
    );
    return interpretResponse(response);
  } finally {
    await client.files.delete(uploaded.id).catch(() => {
      console.error("could not delete an uploaded file; it expires within an hour");
    });
  }
}
