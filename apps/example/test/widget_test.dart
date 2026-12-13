import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('ShowcaseApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pumpAndSettle();

    for (final name in [
      'widget_tooltip',
      'burst_icon_button',
      'draggable_float',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
  });
}
