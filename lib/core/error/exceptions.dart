/// Low-level exceptions thrown by data sources.
/// The repository catches them and converts them to [Failure]s.
class ContentBlockedException implements Exception {
  const ContentBlockedException(this.reason);

  final String reason;
}

class EmptyResponseException implements Exception {
  const EmptyResponseException();
}
