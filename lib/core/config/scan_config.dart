/// Document scanning settings. The scan server itself lives in
/// `scan-server/` (a Cloudflare Worker); its README has the setup steps.
library;

/// The deployed scan server, e.g. `https://binone-scan.<name>.workers.dev`.
/// Empty until it is deployed: the Scan screen then says scanning isn't set
/// up yet. Not a secret — the Claude key stays on the server.
const scanServerUrl = 'https://binone-scan.charukashyap999.workers.dev';

/// Pages a photographed document may have (one photo per page).
const scanMaxPhotos = 12;

/// Photos are shrunk to this width before sending: sharp enough to read,
/// small enough to upload quickly on mobile data.
const scanPhotoMaxWidth = 2000.0;

/// JPEG quality (0–100) for those photos.
const scanPhotoQuality = 80;

/// Largest document sent; keep in step with MAX_UPLOAD_MB in
/// scan-server/wrangler.toml.
const scanMaxUploadBytes = 30 * 1024 * 1024;

/// How long to wait for the server before giving up.
const scanTimeout = Duration(minutes: 3);
