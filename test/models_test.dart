import 'package:clirelay_companion/features/api_keys/data/key_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prefer creation time and compare numeric components', () {
    expect(
      sortModels([
        {'id': 'gpt-6.9'},
        {'id': 'gpt-6.10'},
        {'id': 'other', 'created': 2},
      ]),
      ['other', 'gpt-6.10', 'gpt-6.9'],
    );
  });
}
