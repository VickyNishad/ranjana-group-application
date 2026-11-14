/// Riverpod retry policy for the whole app: never retry automatically.
///
/// Riverpod 3 retries failing providers by default. For this site a failure
/// is either permanent (e.g. unknown product slug → "not found") or should
/// be retried by the user via an explicit "Try again" button, so automatic
/// retries would only delay feedback.
Duration? noAutomaticRetry(int retryCount, Object error) => null;
