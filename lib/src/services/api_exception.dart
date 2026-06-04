/// A domain error services raise to signal an HTTP-mappable failure. Controllers
/// catch these and translate [statusCode]/[message] into a JSON error response.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message, {this.code});

  ApiException.badRequest(String message, {String? code})
      : this(400, message, code: code);

  ApiException.unauthorized([String message = 'Unauthorized'])
      : this(401, message, code: 'unauthorized');

  ApiException.forbidden([String message = 'Forbidden'])
      : this(403, message, code: 'forbidden');

  ApiException.notFound([String message = 'Not found'])
      : this(404, message, code: 'not_found');

  ApiException.conflict(String message, {String? code})
      : this(409, message, code: code);

  final int statusCode;
  final String message;
  final String? code;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'error': message,
        if (code != null) 'code': code,
      };

  @override
  String toString() => 'ApiException($statusCode, $message)';
}
