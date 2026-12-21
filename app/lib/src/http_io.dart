import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/io.dart' as cio;

/// Desktop client (later): plain dart:io HTTP client.
connect.HttpClient createClient() => cio.createHttpClient(io.HttpClient());

String defaultBaseUrl() => const String.fromEnvironment('ADMINAXIS_URL', defaultValue: 'https://localhost:8443');

/// Links from e-mails open in the browser only.
String? takeResetToken() => null;
