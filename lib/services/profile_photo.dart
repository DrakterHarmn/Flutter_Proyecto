import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';

/// Small portable JPEG, kept inside the encrypted and owner-scoped profile.
class ProfilePhoto {
  static const prefix = 'data:image/jpeg;base64,';
  static const maxEncodedLength = 100000;
  static Future<String> prepare(Uint8List input) => compute(_prepare, input);
  static String _prepare(Uint8List input) {
    if (input.length > 8 * 1024 * 1024) {
      throw const FormatException('Elige una imagen de menos de 8 MB.');
    }
    final decoder = img.findDecoderForData(input);
    final info = decoder?.startDecode(input);
    if (info == null || info.width * info.height > 32000000) {
      throw const FormatException(
        'La imagen no es compatible o es demasiado grande.',
      );
    }
    final decoded = img.decodeImage(input);
    if (decoded == null) {
      throw const FormatException('No se pudo leer la imagen.');
    }
    final thumbnail = img.copyResizeCropSquare(
      img.bakeOrientation(decoded),
      size: 256,
    );
    final result = prefix + base64Encode(img.encodeJpg(thumbnail, quality: 78));
    if (result.length > maxEncodedLength) {
      throw const FormatException('La foto es demasiado grande.');
    }
    return result;
  }

  static Uint8List? bytes(String? value) {
    if (value == null ||
        !value.startsWith(prefix) ||
        value.length > maxEncodedLength) {
      return null;
    }
    try {
      final bytes = base64Decode(value.substring(prefix.length));
      return bytes.length > 3 && bytes[0] == 255 && bytes[1] == 216
          ? bytes
          : null;
    } catch (_) {
      return null;
    }
  }
}
