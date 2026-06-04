import 'package:animais_api/src/db/database.dart';
import 'package:dart_frog/dart_frog.dart';

/// Root middleware: provides the shared [Database] pool to every handler and
/// adds permissive CORS so the Flutter web build can call the local API.
Handler middleware(Handler handler) {
  return handler
      .use(requestLogger())
      .use(_cors())
      .use(provider<Database>((_) => Database.instance));
}

Middleware _cors() {
  return (Handler handler) {
    return (RequestContext context) async {
      const Map<String, String> corsHeaders = <String, String>{
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PATCH, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
      };
      if (context.request.method == HttpMethod.options) {
        return Response(headers: corsHeaders);
      }
      final Response response = await handler(context);
      return response.copyWith(
        headers: <String, String>{...response.headers, ...corsHeaders},
      );
    };
  };
}
