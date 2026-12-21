import 'dart:convert';
import 'dart:typed_data';

import 'file_pick_io.dart' if (dart.library.js_interop) 'file_pick_web.dart' as impl;

/// A file chosen by the person.
class PickedFile {
  PickedFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

Future<PickedFile?> pickFile({String accept = ''}) => impl.pickFile(accept: accept);

/// Hands a file to the person (the browser's download). False when this
/// client cannot.
bool saveFile(String name, Uint8List bytes, {String mime = 'application/octet-stream'}) =>
    impl.saveFile(name, bytes, mime: mime);

/// A certificate file as PEM text. Windows exports DER by default; the
/// bytes are only wrapped, the server checks that it is a certificate.
String certificatePem(Uint8List bytes) {
  final text = latin1.decode(bytes);
  if (text.contains('-----BEGIN')) return text;
  final b64 = base64.encode(bytes);
  final lines = [for (var i = 0; i < b64.length; i += 64) b64.substring(i, i + 64 > b64.length ? b64.length : i + 64)];
  return '-----BEGIN CERTIFICATE-----\n${lines.join('\n')}\n-----END CERTIFICATE-----\n';
}
