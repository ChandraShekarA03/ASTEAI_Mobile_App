import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asteai_mobile_app/app.dart';

void main() {
  testWidgets('Asteai app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AsteaiApp()));

    expect(find.text('Sign in to ASTEAI'), findsOneWidget);
  });
}
