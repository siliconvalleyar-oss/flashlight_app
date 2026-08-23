/// Domain-level failure raised by [FlashService] operations.
class FlashException implements Exception {
  /// Creates an exception with a user-facing [message].
  const FlashException(this.message);

  /// Human readable explanation of what went wrong.
  final String message;

  @override
  String toString() => 'FlashException: $message';
}
