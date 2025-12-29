import 'package:crypto/crypto.dart';
import 'dart:convert';

void main() {
  var bytes = utf8.encode("foobar");
  var digest = sha256.convert(bytes);
  print("Digest: $digest");
  print("Digest Type: ${digest.runtimeType}");
}
