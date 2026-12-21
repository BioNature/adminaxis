import 'dart:typed_data';

import 'file_pick.dart';

/// Desktop client (later): a native file dialog.
Future<PickedFile?> pickFile({String accept = ''}) async => null;

/// Desktop client (later): a native save dialog.
bool saveFile(String name, Uint8List bytes, {String mime = 'application/octet-stream'}) => false;
