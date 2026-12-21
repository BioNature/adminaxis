import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'file_pick.dart';

/// Opens the browser's file dialog; null when the person cancels.
Future<PickedFile?> pickFile({String accept = ''}) {
  final done = Completer<PickedFile?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept;
  input.onchange = ((web.Event _) {
    final f = input.files?.item(0);
    if (f == null) {
      if (!done.isCompleted) done.complete(null);
      return;
    }
    f.arrayBuffer().toDart.then((buf) {
      if (!done.isCompleted) done.complete(PickedFile(f.name, Uint8List.view(buf.toDart)));
    });
  }).toJS;
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!done.isCompleted) done.complete(null);
    }).toJS,
  );
  input.click();
  return done.future;
}

/// Downloads bytes as a file named name.
bool saveFile(String name, Uint8List bytes, {String mime = 'application/octet-stream'}) {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..style.display = 'none';
  web.document.body?.append(a);
  a.click();
  a.remove();
  Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  return true;
}
