import 'package:flutter_test/flutter_test.dart';
import 'package:clirelay_companion/app/router/routes.dart';

void main() {
  test('desktop destinations have unique paths', () {
    expect(Destination.values.map((d) => d.path).toSet(), hasLength(5));
  });
}
