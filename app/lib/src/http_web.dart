import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/web.dart' as web;

/// In the browser: fetch, which sends the session cookie (same origin).
connect.HttpClient createClient() => web.createHttpClient();

/// The panel is served by the Control Plane, so the API is at its origin.
String defaultBaseUrl() => Uri.base.origin;
