import 'package:flutter_test/flutter_test.dart';
import 'package:codebase_app/core/network/network_impl.dart';

void main() {
  group('Network', () {
    test('instance returns a true singleton', () {
      final a = Network.instance();
      final b = Network.instance();
      expect(identical(a, b), isTrue);
    });
  });
}
