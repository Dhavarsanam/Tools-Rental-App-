import 'package:flutter_test/flutter_test.dart';
import 'package:project9/models/models.dart';

void main() {
  test('Tool map round-trip', () {
    const t = Tool(name: 'Drill', category: 'Power Tools', brand: 'X', description: 'd', icon: 'drill', specs: 'A:1;B:2', location: 'L', price: 5, deposit: 10);
    final back = Tool.fromMap(t.toMap());
    expect(back.name, 'Drill');
    expect(back.specList.length, 2);
  });
}
