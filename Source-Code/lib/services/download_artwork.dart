import 'dart:typed_data';

import 'download_artwork_stub.dart'
    if (dart.library.js_interop) 'download_artwork_web.dart'
    as platform;

Future<void> downloadArtwork(Uint8List bytes, {required String filename}) {
  return platform.downloadArtwork(bytes, filename: filename);
}
