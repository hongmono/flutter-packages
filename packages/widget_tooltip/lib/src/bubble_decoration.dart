part of 'widget_tooltip.dart';

/// Paints the entire shadowed bubble inside the follower's layout bounds.
/// The message still receives the original box's padding and constraints.
class _BubbleDecoration extends BoxDecoration {
  _BubbleDecoration({
    required this.body,
    required this.layout,
    required this.gap,
    required this.arrowSize,
    required this.arrowRadius,
    required this.arrowColor,
  }) : super(boxShadow: body.boxShadow);

  final BoxDecoration body;
  final _TooltipLayout layout;
  final EdgeInsets gap;
  final Size arrowSize;
  final double arrowRadius;
  final Color arrowColor;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _BubblePainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is _BubbleDecoration &&
      body == other.body &&
      layout == other.layout &&
      gap == other.gap &&
      arrowSize == other.arrowSize &&
      arrowRadius == other.arrowRadius &&
      arrowColor == other.arrowColor;

  @override
  int get hashCode =>
      Object.hash(body, layout, gap, arrowSize, arrowRadius, arrowColor);

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) {
    final rect = gap.deflateRect(Offset.zero & size);
    final path = body.getClipPath(rect, textDirection ?? TextDirection.ltr);
    return path.contains(position) ||
        arrow(rect, layout.shift(size), 0, path).contains(position);
  }

  // Work along the outward normal and its perpendicular so horizontal arrows
  // use their actual width for depth, even with non-square triangle sizes.
  Path arrow(Rect rect, Offset shift, double spread, Path bodyPath) {
    final anchor = layout.followerAnchor;
    final normal = Offset(anchor.x, anchor.y);
    final tangent = Offset(-normal.dy, normal.dx);
    final vertical = normal.dx == 0;
    final extent = (vertical ? rect.width : rect.height) / 2;
    final depth = vertical ? arrowSize.height : arrowSize.width;
    final halfBase = min(
      extent,
      (vertical ? arrowSize.width : arrowSize.height) / 2 + spread,
    );
    if (halfBase <= 0 || depth <= 0) return Path();

    final edge = rect.topLeft + anchor.alongSize(rect.size);
    final tip = edge - shift + normal * (depth - 1);
    // Keep the base attached near rounded corners without moving the tip.
    final limit = extent - halfBase;
    final delta = -(shift.dx * tangent.dx + shift.dy * tangent.dy);
    final base = edge + tangent * delta.clamp(-limit, limit) - normal;
    // On a curved edge an endpoint on the bounding box can be outside
    // the fill. Pull it inside before taking the union to avoid a notch.
    Offset attach(Offset point) {
      if (bodyPath.contains(point)) return point;
      var inside = rect.center;
      var outside = point;
      for (var i = 0; i < 10; i++) {
        final mid = (inside + outside) / 2;
        if (bodyPath.contains(mid)) {
          inside = mid;
        } else {
          outside = mid;
        }
      }
      return inside;
    }

    final start = attach(base - tangent * halfBase);
    final end = attach(base + tangent * halfBase);
    final path = Path()..moveTo(start.dx, start.dy);
    if (arrowRadius > 0) {
      final length = sqrt(depth * depth + halfBase * halfBase);
      final t = min(1.0, arrowRadius * depth / (halfBase * length));
      final a = Offset.lerp(tip, start, t)!;
      final b = Offset.lerp(tip, end, t)!;
      path
        ..lineTo(a.dx, a.dy)
        ..arcToPoint(b, radius: Radius.circular(arrowRadius));
    } else {
      path.lineTo(tip.dx, tip.dy);
    }
    return path
      ..lineTo(end.dx, end.dy)
      ..close();
  }
}

class _BubblePainter extends BoxPainter {
  _BubblePainter(this.bubble, super.onChanged);

  final _BubbleDecoration bubble;
  BoxPainter? _background;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final rect = bubble.gap.deflateRect(offset & size);
    final box = bubble.body;
    final direction = configuration.textDirection ?? TextDirection.ltr;
    final shift = bubble.layout.shift(size);

    Path outline(double spread) {
      final bounds = rect.inflate(spread);
      if (bounds.isEmpty) return Path();
      final bodyPath = box.getClipPath(bounds, direction);
      return Path.combine(
        PathOperation.union,
        bodyPath,
        bubble.arrow(bounds, shift, spread, bodyPath),
      );
    }

    final path = outline(0);
    for (final shadow in bubble.boxShadow!) {
      final shape = shadow.spreadRadius == 0
          ? path
          : outline(shadow.spreadRadius);
      canvas.drawPath(shape.shift(shadow.offset), shadow.toPaint());
    }

    final border = box.border;
    final uniform = border == null || border.isUniform;
    if (box.image != null ||
        box.gradient != null ||
        box.backgroundBlendMode != null ||
        !uniform ||
        box.color != bubble.arrowColor) {
      // Preserve custom fills and directional borders on the message itself.
      _background ??= box
          .copyWith(
            boxShadow: const [],
            border: uniform ? const Border() : border,
          )
          .createBoxPainter(onChanged);
      _background!.paint(
        canvas,
        rect.topLeft,
        configuration.copyWith(size: rect.size),
      );
      final arrow = Path.combine(
        PathOperation.difference,
        path,
        box.getClipPath(rect, direction),
      );
      canvas.drawPath(arrow, Paint()..color = bubble.arrowColor);
    } else {
      canvas.drawPath(path, Paint()..color = bubble.arrowColor);
    }

    final side = uniform ? border?.top : null;
    if (side != null && side.style == BorderStyle.solid) {
      canvas.drawPath(
        outline(side.strokeAlign * side.width / 2),
        side.toPaint()..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  void dispose() {
    _background?.dispose();
    super.dispose();
  }
}
