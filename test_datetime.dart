void main() {
  var now = DateTime.now();
  var isoStr = now.toIso8601String();
  var parsed = DateTime.parse(isoStr);
  print('Now: $now (isUtc: ${now.isUtc})');
  print('Iso: $isoStr');
  print('Parsed: $parsed (isUtc: ${parsed.isUtc})');
}
