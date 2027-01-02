enum Problem {
  network('Cannot reach the server. Check your connection.'),
  timeout('Connection timed out. Try again.'),
  tls('Certificate validation failed. Check your server certificate.'),
  url('Enter an HTTP or HTTPS address without credentials, query or fragment.'),
  credentials('Invalid credentials. Check your username and password.'),
  expired('Session expired. Sign in again.'),
  revoked('Session revoked. Sign in again.'),
  disabled('Account disabled or locked. Contact your administrator.'),
  password('Change your password in the CLIRelay portal before signing in.'),
  rate('Too many requests. Wait before retrying.'),
  response('Unexpected server response. Check the deployment and API version.'),
  unavailable('Quota unavailable. Refresh to try again.'),
  key('Key unavailable. Select an active key or check its permissions.'),
  storage('Unlock your system keyring or use session-only mode.'),
  notification('Check desktop notification permissions.'),
  permission('Check file permissions and try again.'),
  conflict(
    'Codex changed while this preview was open. Review setup to reload the current configuration, then preview again.',
  ),
  providerTaken(
    'This provider ID already has different connection settings. Choose another provider ID.',
  ),
  profileTaken(
    'This CLI profile already exists. Choose another profile name to keep it intact.',
  ),
  releaseFeed(
    'Cannot check for updates. Check your connection and public release URL.',
  ),
  update('Update verification failed. Check the release source and retry.'),
  cancelled('Operation cancelled.');

  const Problem(this.message);
  final String message;
}

class Failure implements Exception {
  const Failure(this.problem, [this.retryAfter]);
  final Problem problem;
  final Duration? retryAfter;
  bool get signedOut => const {
    Problem.expired,
    Problem.revoked,
    Problem.disabled,
    Problem.password,
  }.contains(problem);
  @override
  String toString() => problem.message;
  static Failure from(Object error, [Problem fallback = Problem.response]) =>
      error is Failure ? error : Failure(fallback);
}
