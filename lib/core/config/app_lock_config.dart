/// The app locks again after being in the background this long (and always
/// when it starts). Short trips — answering a call, the fingerprint prompt
/// itself — don't lock it.
const appLockAfter = Duration(minutes: 2);
