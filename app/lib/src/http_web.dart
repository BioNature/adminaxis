import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/web.dart' as web;
import 'package:web/web.dart' as dom;

/// In the browser: fetch, which sends the session cookie (same origin).
connect.HttpClient createClient() => web.createHttpClient();

/// The panel is served by the Control Plane, so the API is at its origin.
String defaultBaseUrl() => Uri.base.origin;

/// The token of a link "…/#reset=TOKEN" from a password reset e-mail, taken
/// out of the address bar (so it is not left in the history).
String? takeResetToken() {
  final f = Uri.base.fragment;
  if (!f.startsWith('reset=')) return null;
  final token = f.substring('reset='.length);
  dom.window.history.replaceState(null, '', '${Uri.base.origin}${Uri.base.path}');
  return token.isEmpty ? null : token;
}
