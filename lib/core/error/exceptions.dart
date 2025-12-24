class ServerException implements Exception {
  final String message;
  final String? code;
  final List<String>? details;
  final int? statusCode;

  ServerException({
    required this.message,
    this.code,
    this.details,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;

  NetworkException([this.message = 'No internet connection']);

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;

  CacheException([this.message = 'Cache error']);

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;

  UnauthorizedException([this.message = 'Unauthorized']);

  @override
  String toString() => message;
}
