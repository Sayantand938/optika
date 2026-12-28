/// Typed errors thrown by the engine.
///
/// Per AGENTS.md Rule 6: the engine throws typed exceptions, the server
/// converts them to JSON error responses, frontends display the message.
library;

/// Thrown when input data violates a business rule.
class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}

/// Thrown when a requested record does not exist.
class NotFoundException implements Exception {
  final String message;
  const NotFoundException(this.message);

  @override
  String toString() => 'NotFoundException: $message';
}

/// Thrown when an operation conflicts with the current state of the
/// data — e.g. deleting a dropdown option that existing records still
/// reference. Maps to HTTP 409 in the server lane.
class ConflictException implements Exception {
  final String message;
  const ConflictException(this.message);

  @override
  String toString() => 'ConflictException: $message';
}
