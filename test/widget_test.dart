import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pastil_pos/app.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PastilPosApp()),
    );

    // Verify the login screen renders
    expect(find.text('Pastil POS'), findsOneWidget);
    expect(find.text('Enter your PIN to continue'), findsOneWidget);
  });
}
