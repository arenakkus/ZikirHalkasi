// Pure validation module; not an upload endpoint.
// Metadata must come from trusted server-side file inspection.
export function validateMedia(settings, inspected, dailyCount) {
  if (!settings || !inspected || !Number.isSafeInteger(dailyCount) || dailyCount < 0) return false;
  const {kind, bytes, durationSeconds} = inspected;
  const {dailyLimit, photoMaxBytes, videoMaxBytes, videoMaxSeconds} = settings;
  if (!Number.isSafeInteger(dailyLimit) || dailyLimit < 1 || dailyLimit > 20 || dailyCount >= dailyLimit) return false;
  if (!Number.isSafeInteger(bytes) || bytes <= 0) return false;
  if (kind === 'photo') return settings.photosEnabled === true &&
    Number.isSafeInteger(photoMaxBytes) && photoMaxBytes <= 512000 && bytes <= photoMaxBytes;
  if (kind === 'video') return settings.videosEnabled === true &&
    Number.isSafeInteger(videoMaxBytes) && videoMaxBytes <= 2097152 && bytes <= videoMaxBytes &&
    Number.isSafeInteger(videoMaxSeconds) && videoMaxSeconds <= 30 &&
    Number.isFinite(durationSeconds) && durationSeconds > 0 && durationSeconds <= videoMaxSeconds;
  return false;
}
