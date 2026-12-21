import 'dart:typed_data';

import 'package:image/image.dart' as img;

abstract final class AvatarJpegEncoder {
  static const maxSide = 1024;
  static const maxBytes = 5 * 1024 * 1024;
}

/// The backend ignores EXIF. Decode and bake orientation, then re-encode
/// pixels as a fresh JPEG in an isolate (the native cropper can retain EXIF).
Uint8List? encodeAvatarJpeg(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final oriented = img.bakeOrientation(decoded);
  final square = img.copyResizeCropSquare(
    oriented,
    size: [
      oriented.width,
      oriented.height,
      AvatarJpegEncoder.maxSide,
    ].reduce((a, b) => a < b ? a : b),
  );
  // Construct a pixel-only image: do not carry EXIF or other metadata.
  final pixels = img.Image.fromBytes(
    width: square.width,
    height: square.height,
    bytes: square.getBytes(order: img.ChannelOrder.rgb).buffer,
    order: img.ChannelOrder.rgb,
  );
  return img.encodeJpg(pixels, quality: 85);
}
