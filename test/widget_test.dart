import 'package:flutter_test/flutter_test.dart';
import 'package:topperhubv1/core/offline/conflict_resolver.dart';

// The full app needs Firebase.initializeApp(), which can't run in a plain
// widget test, so this covers pure logic instead of pumping TopperHubApp.
void main() {
  test('server catalog wins when it is newer or equal', () {
    const resolver = ConflictResolver();
    final t = DateTime.utc(2026, 1, 1);
    expect(
      resolver.shouldApplyServerCatalog(
        serverUpdatedAt: t,
        localUpdatedAt: t.subtract(const Duration(days: 1)),
      ),
      isTrue,
    );
    expect(
      resolver.shouldApplyServerCatalog(
        serverUpdatedAt: t.subtract(const Duration(days: 1)),
        localUpdatedAt: t,
      ),
      isFalse,
    );
  });
}
