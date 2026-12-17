/// Errors the data layer can surface to the presentation layer.
///
/// Every repository method throws one of these instead of raw I/O or parsing
/// exceptions, so screens can map each case to a localized message.
sealed class AppFailure implements Exception {
  const AppFailure();
}

/// The device is offline, the request timed out or the connection dropped.
final class NetworkFailure extends AppFailure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure';
}

/// The requested resource does not exist (HTTP 404).
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(this.path);

  final String path;

  @override
  String toString() => 'NotFoundFailure($path)';
}

/// The server answered with an unexpected status code.
final class ServerFailure extends AppFailure {
  const ServerFailure(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ServerFailure($statusCode)';
}

/// The response could not be parsed into the expected shape.
final class DataFailure extends AppFailure {
  const DataFailure(this.message);

  final String message;

  @override
  String toString() => 'DataFailure($message)';
}
