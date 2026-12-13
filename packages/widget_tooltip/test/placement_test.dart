import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_tooltip/src/triangles/tooltip_triangle.dart';
import 'package:widget_tooltip/widget_tooltip.dart';

void main() {
  // The surface is 800 × 600. Keep the target and bubble sizes independent
  // of font metrics so we can compare their exact positions across SDKs.
  for (final (target, axis, direction, rtl, message, arrow, tip) in [
    (
      const Offset(12, 20),
      Axis.vertical,
      null,
      false,
      const Offset(16, 53),
      const Offset(17, 44),
      AxisDirection.up,
    ),
    (
      const Offset(768, 550),
      Axis.vertical,
      null,
      false,
      const Offset(664, 497),
      const Offset(773, 536),
      AxisDirection.down,
    ),
    (
      const Offset(30, 10),
      Axis.horizontal,
      null,
      false,
      const Offset(63, 16),
      const Offset(54, 15),
      AxisDirection.left,
    ),
    (
      const Offset(750, 570),
      Axis.horizontal,
      null,
      false,
      const Offset(617, 544),
      const Offset(736, 575),
      AxisDirection.right,
    ),
    (
      const Offset(300, 120),
      Axis.vertical,
      WidgetTooltipDirection.top,
      false,
      const Offset(250, 67),
      const Offset(305, 106),
      AxisDirection.down,
    ),
    (
      const Offset(310, 240),
      Axis.horizontal,
      null,
      true,
      const Offset(177, 230),
      const Offset(296, 245),
      AxisDirection.right,
    ),
  ]) {
    testWidgets('positions bubble and arrow at $target ($tip)', (tester) async {
      var builds = 0;
      const key = Key('bubble');
      const trigger = Key('trigger');
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Stack(
              children: [
                Positioned(
                  left: target.dx,
                  top: target.dy,
                  child: WidgetTooltip(
                    axis: axis,
                    direction: direction,
                    triggerMode: WidgetTooltipTriggerMode.tap,
                    animation: WidgetTooltipAnimation.none,
                    messagePadding: EdgeInsets.zero,
                    message: Builder(
                      builder: (_) {
                        builds++;
                        return const SizedBox(key: key, width: 120, height: 40);
                      },
                    ),
                    child: const ColoredBox(
                      key: trigger,
                      color: Colors.blue,
                      child: SizedBox.square(dimension: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(trigger));
      await tester.pump();
      final triangle = find.byType(TooltipTriangle);
      expect(triangle, findsOneWidget);
      expect(tester.getTopLeft(find.byKey(key)), message);
      expect(tester.getTopLeft(triangle), arrow);
      expect(tester.widget<TooltipTriangle>(triangle).direction, tip);
      await tester.pumpAndSettle();
      expect(builds, 1);
      expect(tester.getTopLeft(find.byKey(key)), message);
      expect(tester.getTopLeft(triangle), arrow);
    });
  }

  testWidgets('bubble grows away from the edge without moving the arrow', (
    tester,
  ) async {
    final width = ValueNotifier<double>(40);
    addTearDown(width.dispose);
    const bubble = Key('resizable');
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned(
              left: 50,
              top: 100,
              child: WidgetTooltip(
                triggerMode: WidgetTooltipTriggerMode.tap,
                animation: WidgetTooltipAnimation.scaleAndFade,
                messagePadding: EdgeInsets.zero,
                message: ValueListenableBuilder<double>(
                  valueListenable: width,
                  builder: (_, value, _) =>
                      SizedBox(key: bubble, width: value, height: 40),
                ),
                child: const ColoredBox(
                  color: Colors.blue,
                  child: SizedBox.square(dimension: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(WidgetTooltip));
    await tester.pumpAndSettle();
    final triangle = find.byType(TooltipTriangle);
    expect(tester.getTopLeft(find.byKey(bubble)), const Offset(40, 133));
    expect(tester.getCenter(triangle).dx, 60);
    width.value = 200;
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(bubble)), const Offset(16, 133));
    expect(tester.getCenter(triangle).dx, 60);
  });
}
