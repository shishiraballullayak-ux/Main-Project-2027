import 'dart:convert';
import 'dart:typed_data';

// Must stay within the limit enforced by the backend.
const maxProfileImageBytes = 700 * 1024;

/// Returns a `data:` URL for a JPG, PNG or WebP image, or null otherwise.
String? profileImageDataUrl(Uint8List bytes) {
  bool startsWith(List<int> signature, [int offset = 0]) {
    if (bytes.length < offset + signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[offset + i] != signature[i]) return false;
    }
    return true;
  }

  final String type;
  if (startsWith(const [0xFF, 0xD8, 0xFF])) {
    type = 'jpeg';
  } else if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) {
    type = 'png';
  } else if (startsWith(ascii.encode('RIFF')) &&
      startsWith(ascii.encode('WEBP'), 8)) {
    type = 'webp';
  } else {
    return null;
  }
  return 'data:image/$type;base64,${base64Encode(bytes)}';
}
