// Smoke test of the application shell: without a backend (HTTP fails in
// widget tests) the app shows its own fallback name in the app bar and the
// browser tab title.
import 'package:cyrodracs_frontend/cyrodracs_frontend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyrodracs_demo_frontend/main.dart';

void main() {
  testWidgets('fallback name cyrodracs demo without a backend', (tester) async {
    expect(fallbackName, 'cyrodracs demo');
    await tester.pumpWidget(const CyrodracsApp(fallbackName: fallbackName));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('cyrodracs demo')),
        findsOneWidget);
    expect(tester.widget<Title>(find.byType(Title).last).title, 'cyrodracs demo');
  });

  test('the demo registers its status dot, the other kinds stay built-in', () {
    expect(demoWidgets.elementBuilder('statusDot'), isNotNull);
    expect(demoWidgets.elementBuilder('badge'), same(WidgetRegistry.standard.elementBuilder('badge')));
    expect(activeText(true), 'active');
    expect(activeText(false), 'inactive');
    expect(activeText(null), '');
    expect(activeText('x'), 'x');
  });
}
