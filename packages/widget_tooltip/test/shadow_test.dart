import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_tooltip/widget_tooltip.dart';

void main() {
  testWidgets('bubble shadows follow the arrow during scale and fade', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const frame = Key('frame');
    final controllers = <TooltipController>[];
    Widget sample(
      double x,
      double y, {
      Axis axis = Axis.vertical,
      WidgetTooltipDirection? direction,
      bool rtl = false,
      bool outlined = false,
      bool wide = false,
      bool translucent = false,
    }) {
      final controller = TooltipController();
      controllers.add(controller);
      addTearDown(controller.dispose);
      final color = translucent ? const Color(0xAC6C56CF) : Colors.white;
      const shadow = BoxShadow(
        color: Color(0x990E214A),
        offset: Offset(3, 5),
        blurRadius: 10,
        spreadRadius: 2,
      );
      return Positioned(
        left: x - 8,
        top: y - 8,
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: WidgetTooltip(
            controller: controller,
            axis: axis,
            direction: direction,
            animation: WidgetTooltipAnimation.scaleAndFade,
            triangleSize: wide ? const Size(14, 30) : const Size.square(22),
            triangleColor: color,
            padding: const EdgeInsets.all(20),
            messagePadding: const EdgeInsets.all(16),
            messageDecoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: outlined
                  ? Border.all(color: const Color(0xFF35569C), width: 2)
                  : null,
              boxShadow: outlined ? const [shadow] : null,
            ),
            shadows: outlined ? null : const [shadow],
            message: const SizedBox(
              width: 96,
              height: 28,
              child: Center(
                child: SizedBox(
                  width: 52,
                  height: 6,
                  child: ColoredBox(color: Color(0xFF7588AB)),
                ),
              ),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF3859A5),
              ),
              child: SizedBox.square(dimension: 16),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: frame,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ColoredBox(
            color: const Color(0xFFEDF1F9),
            child: Stack(
              children: [
                sample(108, 42),
                sample(
                  310,
                  145,
                  direction: WidgetTooltipDirection.top,
                  outlined: true,
                ),
                sample(
                  419,
                  96,
                  axis: Axis.horizontal,
                  direction: WidgetTooltipDirection.right,
                  outlined: true,
                ),
                sample(774, 96, axis: Axis.horizontal),
                sample(26, 242, outlined: true),
                sample(364, 300, axis: Axis.horizontal, rtl: true, wide: true),
                sample(500, 348, translucent: true),
                sample(
                  772,
                  363,
                  axis: Axis.horizontal,
                  wide: true,
                  outlined: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // Restore this before older test bindings verify their paint invariants.
    final disabled = debugDisableShadows;
    debugDisableShadows = false;
    try {
      for (final controller in controllers) {
        controller.show();
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await expectLater(
        find.byKey(frame),
        matchesGoldenFile('goldens/halfway.png'),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(frame),
        matchesGoldenFile('goldens/shadows.png'),
      );
    } finally {
      debugDisableShadows = disabled;
    }
  });
  testWidgets(
    'RTL resizing keeps the tip on target and transparent space outside the bubble tappable',
    (tester) async {
      final width = ValueNotifier<double>(40);
      addTearDown(width.dispose);
      final controller = TooltipController();
      addTearDown(controller.dispose);
      const key = Key('message');
      var outside = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => outside++,
              child: Stack(
                children: [
                  Positioned(
                    left: 50,
                    top: 100,
                    child: WidgetTooltip(
                      controller: controller,
                      dismissMode: WidgetTooltipDismissMode.tapInside,
                      animation: WidgetTooltipAnimation.none,
                      triangleSize: const Size(20, 16),
                      triangleColor: Colors.indigo,
                      messagePadding: EdgeInsets.zero,
                      messageDecoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(width: 2),
                        boxShadow: const [BoxShadow(blurRadius: 6)],
                      ),
                      shadows: const [BoxShadow(offset: Offset(2, 4))],
                      message: ValueListenableBuilder<double>(
                        valueListenable: width,
                        builder: (_, value, _) =>
                            SizedBox(key: key, width: value, height: 36),
                      ),
                      child: const SizedBox.square(dimension: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      controller.show();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(key)), const Offset(40, 141));
      width.value = 200;
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(key)), const Offset(18, 141));
      final decoration = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((box) => box.boxShadow?.length == 2);
      expect(decoration.boxShadow!.last.offset, const Offset(2, 4));
      await tester.tapAt(const Offset(160, 132));
      await tester.pump();
      expect(outside, 1);
      expect(controller.isShow, isTrue);
      await tester.tapAt(const Offset(60, 132));
      await tester.pump();
      expect(controller.isShow, isFalse);
    },
  );
}
