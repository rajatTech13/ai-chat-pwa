/// Domain-level errors. The UI only ever sees these, never raw exceptions.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Cannot reach the server. Check your internet connection.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Invalid or missing API key.']);
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure([
    super.message = 'Rate limit reached. Please wait a moment and retry.',
  ]);
}

final class ContentBlockedFailure extends Failure {
  const ContentBlockedFailure([
    super.message = 'The response was blocked by the safety filters.',
  ]);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error. Please try again.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}
