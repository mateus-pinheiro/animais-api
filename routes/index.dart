import 'package:dart_frog/dart_frog.dart';

/// Health check / root.
Response onRequest(RequestContext context) {
  return Response.json(
    body: <String, dynamic>{
      'service': 'animais_api',
      'status': 'ok',
    },
  );
}
