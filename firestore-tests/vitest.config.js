import { defineConfig } from "vitest/config";

// The emulator can take well over vitest's default 10 seconds to load the
// rules on a slow laptop; the tests themselves are quick.
export default defineConfig({
  test: {
    hookTimeout: 60_000,
    testTimeout: 30_000,
  },
});
