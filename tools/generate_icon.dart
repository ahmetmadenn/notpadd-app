import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const _forest = (31, 77, 58, 255);
const _amber = (200, 135, 43, 255);
const _white = (255, 255, 255, 255);
const _clear = (0, 0, 0, 0);

typedef _Pixel = (int, int, int, int);

bool _roundedRect(
  double x,
  double y,
  double left,
  double top,
  double right,
  double bottom,
  double radius,
) {
  final dx = x - x.clamp(left + radius, right - radius);
  final dy = y - y.clamp(top + radius, bottom - radius);
  return dx * dx + dy * dy <= radius * radius;
}

_Pixel _notebook(double x, double y, {required bool splash}) {
  final paper = splash ? _forest : _white;
  if (_roundedRect(x, y, 40, -148, 54, 147, 7)) return _amber;
  if (_roundedRect(x, y, -192, -190, -161, 190, 12) ||
      _roundedRect(x, y, -146, -190, 176, 190, 28)) {
    return paper;
  }
  return _clear;
}

void _save(
  String filename,
  int size, {
  _Pixel? background,
  required double scale,
  bool splash = false,
}) {
  final scanlines = Uint8List(size * (size * 4 + 1));
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var red = 0, green = 0, blue = 0, alpha = 0;
      for (final dy in [.25, .75]) {
        for (final dx in [.25, .75]) {
          final pixel = _notebook(
            (x + dx - size / 2) / scale,
            (y + dy - size / 2) / scale,
            splash: splash,
          );
          final sample = pixel.$4 == 0 ? (background ?? _clear) : pixel;
          red += sample.$1 * sample.$4;
          green += sample.$2 * sample.$4;
          blue += sample.$3 * sample.$4;
          alpha += sample.$4;
        }
      }
      final offset = y * (size * 4 + 1) + x * 4 + 1;
      if (alpha > 0) {
        scanlines[offset] = (red / alpha).round();
        scanlines[offset + 1] = (green / alpha).round();
        scanlines[offset + 2] = (blue / alpha).round();
        scanlines[offset + 3] = (alpha / 4).round();
      }
    }
  }
  final header = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, 6);
  final png = BytesBuilder()
    ..add([137, 80, 78, 71, 13, 10, 26, 10])
    ..add(_chunk('IHDR', header.buffer.asUint8List()))
    ..add(_chunk('IDAT', ZLibEncoder(level: 9).convert(scanlines)))
    ..add(_chunk('IEND', []));
  File(filename).writeAsBytesSync(png.takeBytes());
}

List<int> _uint32(int value) =>
    (ByteData(4)..setUint32(0, value)).buffer.asUint8List();

final _crcTable = List.generate(256, (index) {
  var crc = index;
  for (var bit = 0; bit < 8; bit++) {
    crc = (crc >>> 1) ^ ((crc & 1) == 0 ? 0 : 0xedb88320);
  }
  return crc;
});

List<int> _chunk(String type, List<int> data) {
  final body = [...ascii.encode(type), ...data];
  var crc = 0xffffffff;
  for (final byte in body) {
    crc = (crc >>> 8) ^ _crcTable[(crc ^ byte) & 255];
  }
  return [..._uint32(data.length), ...body, ..._uint32(crc ^ 0xffffffff)];
}

void main() {
  Directory('assets/branding').createSync(recursive: true);
  const iconSize = 1024;
  _save('assets/branding/icon.png', iconSize, background: _forest, scale: 1.46);
  _save('assets/branding/foreground.png', iconSize, scale: 1.35);
  _save('assets/branding/splash.png', 1152, scale: 1.04, splash: true);
}
