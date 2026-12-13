import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'enums.dart';
import 'tooltip_animation_builder.dart';
import 'tooltip_barrier.dart';
import 'tooltip_close_button.dart';
import 'tooltip_controller.dart';
import 'triangles/tooltip_triangle.dart';

export 'enums.dart';
export 'tooltip_barrier.dart' show TooltipBarrier, ClipAreaShape;
export 'tooltip_close_button.dart' show TooltipCloseButton, CloseButtonPosition;
export 'tooltip_controller.dart';

part 'bubble_decoration.dart';

/// A highly customizable tooltip widget that displays a message when triggered.
///
/// The bubble and arrow are positioned during layout, before the first paint.
class WidgetTooltip extends StatefulWidget {
  const WidgetTooltip({
    super.key,
    required this.message,
    required this.child,
    this.triangleColor = Colors.black,
    this.triangleSize = const Size(10, 10),
    this.targetPadding = 4,
    this.triangleRadius = 2,
    this.onShow,
    this.onDismiss,
    this.controller,
    this.messagePadding = const EdgeInsets.symmetric(
      vertical: 8,
      horizontal: 16,
    ),
    this.messageDecoration = const BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    this.padding = const EdgeInsets.all(16),
    this.axis = Axis.vertical,
    this.triggerMode,
    this.dismissMode,
    this.offsetIgnore = false,
    this.direction,
    this.animation = WidgetTooltipAnimation.fade,
    this.autoDismissDuration,
    this.animationDuration = const Duration(milliseconds: 300),
    this.autoFlip = true,
    this.dismissOnScroll = true,
    this.semanticLabel,
    this.showDelay,
    this.hideDelay,
    this.messageMaxWidth,
    this.barrier,
    this.closeButton,
    @Deprecated('Use TooltipBarrier.touchThroughArea instead')
    this.touchThroughArea,
    @Deprecated('Use TooltipBarrier.touchThroughAreaShape instead')
    this.touchThroughAreaShape = ClipAreaShape.rectangle,
    @Deprecated('Use TooltipBarrier.touchThroughAreaCornerRadius instead')
    this.touchThroughAreaCornerRadius = 0,
    this.decorationBuilder,
    this.showAnimationDuration,
    this.hideAnimationDuration,
    this.mouseCursor,
    this.onLongPress,
    this.shadows,
  }) : assert(messageMaxWidth == null || messageMaxWidth > 0);

  final Widget message;
  final Widget child;
  final Color triangleColor;
  final Size triangleSize;
  final double targetPadding;
  final double triangleRadius;
  final VoidCallback? onShow;
  final VoidCallback? onDismiss;
  final TooltipController? controller;
  final EdgeInsetsGeometry messagePadding;
  final BoxDecoration messageDecoration;
  final EdgeInsetsGeometry padding;
  final Axis axis;
  final WidgetTooltipTriggerMode? triggerMode;
  final WidgetTooltipDismissMode? dismissMode;
  final bool offsetIgnore;
  final WidgetTooltipDirection? direction;
  final WidgetTooltipAnimation animation;
  final Duration? autoDismissDuration;
  final Duration animationDuration;
  final bool autoFlip;

  /// Whether to automatically dismiss the tooltip when the nearest
  /// [Scrollable] ancestor scrolls.
  ///
  /// Defaults to `true`.
  final bool dismissOnScroll;

  /// An optional semantic label for the tooltip content.
  ///
  /// When provided, the tooltip overlay is wrapped in a [Semantics] widget
  /// and [SemanticsService.announce] is called when the tooltip appears,
  /// making the tooltip accessible to screen readers.
  final String? semanticLabel;

  /// The delay before showing the tooltip after a trigger event.
  ///
  /// When set, the tooltip will wait for this duration before appearing.
  /// If the tooltip is dismissed before the delay completes, the pending
  /// show is cancelled. Defaults to null (no delay).
  final Duration? showDelay;

  /// The delay before hiding the tooltip after a dismiss event.
  ///
  /// When set, the tooltip will wait for this duration before disappearing.
  /// If the tooltip is shown again before the delay completes, the pending
  /// hide is cancelled. Defaults to null (no delay).
  final Duration? hideDelay;

  /// The maximum width of the tooltip message box.
  ///
  /// When set, the tooltip message will be constrained to this width.
  /// If this value exceeds the available screen width (minus padding),
  /// the screen width constraint takes precedence. Defaults to null
  /// (uses screen width minus padding).
  final double? messageMaxWidth;

  /// Configuration for the background barrier overlay.
  ///
  /// When provided, a full-screen overlay is rendered behind the tooltip.
  /// Supports color tint and optional gaussian blur effect.
  /// Useful for guided tours and onboarding flows.
  final TooltipBarrier? barrier;

  /// Configuration for a close button on the tooltip.
  ///
  /// When provided, renders a close button that dismisses the tooltip.
  /// Can be positioned inside or outside the tooltip bubble.
  final TooltipCloseButton? closeButton;

  /// An area that allows touch events to pass through the barrier.
  ///
  /// Deprecated: Use [TooltipBarrier.touchThroughArea] instead.
  @Deprecated('Use TooltipBarrier.touchThroughArea instead')
  final Rect? touchThroughArea;

  /// The shape of the [touchThroughArea].
  ///
  /// Deprecated: Use [TooltipBarrier.touchThroughAreaShape] instead.
  @Deprecated('Use TooltipBarrier.touchThroughAreaShape instead')
  final ClipAreaShape touchThroughAreaShape;

  /// The corner radius of the [touchThroughArea].
  ///
  /// Deprecated: Use [TooltipBarrier.touchThroughAreaCornerRadius] instead.
  @Deprecated('Use TooltipBarrier.touchThroughAreaCornerRadius instead')
  final double touchThroughAreaCornerRadius;

  /// A builder that wraps the tooltip content with a custom decoration.
  ///
  /// When provided, this builder is used instead of the default [Container]
  /// with [messageDecoration] and [messagePadding]. The builder receives
  /// the [message] widget and should return the decorated version.
  final Widget Function(Widget child)? decorationBuilder;

  /// The duration for the show animation.
  ///
  /// When set, overrides [animationDuration] for the show direction only.
  /// The hide animation uses [hideAnimationDuration] or [animationDuration].
  final Duration? showAnimationDuration;

  /// The duration for the hide animation.
  ///
  /// When set, overrides [animationDuration] for the hide direction only.
  /// The show animation uses [showAnimationDuration] or [animationDuration].
  final Duration? hideAnimationDuration;

  /// The mouse cursor to use when hovering over the child widget.
  ///
  /// Only effective on platforms that support mouse input.
  final MouseCursor? mouseCursor;

  /// Called when the tooltip content is long-pressed.
  final VoidCallback? onLongPress;

  /// Box shadows cast by the combined outline of the message and arrow.
  ///
  /// When provided, these shadows are added to the tooltip decoration.
  /// This is a convenience alternative to setting boxShadow in
  /// [messageDecoration] directly.
  ///
  /// Has no effect when [decorationBuilder] is used, since the builder
  /// is responsible for its own decoration.
  final List<BoxShadow>? shadows;

  @override
  State<WidgetTooltip> createState() => _WidgetTooltipState();
}

class _WidgetTooltipState extends State<WidgetTooltip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _animation;
  late TooltipController _controller;
  WidgetTooltipTriggerMode? _triggerMode;
  WidgetTooltipDismissMode? _dismissMode;
  Timer? _autoDismissTimer;
  Timer? _showDelayTimer;
  Timer? _hideDelayTimer;

  final _targetKey = GlobalKey();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  ScrollPosition? _scrollPosition;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
    _syncAnimationDurations();
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _controller = widget.controller ?? TooltipController();
    _controller.addListener(_listener);

    _initProperties();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _removeScrollListener();
    if (widget.dismissOnScroll) {
      _scrollPosition = Scrollable.maybeOf(context)?.position;
      _scrollPosition?.addListener(_onScroll);
    }
  }

  @override
  void didUpdateWidget(covariant WidgetTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _detachController(oldWidget.controller);
      _animationController.reset();
      _controller = widget.controller ?? TooltipController();
      _controller.addListener(_listener);
      if (_controller.isShow) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _controller.isShow) _listener();
        });
      }
    }
    _initProperties();
    if (oldWidget.animationDuration != widget.animationDuration ||
        oldWidget.showAnimationDuration != widget.showAnimationDuration ||
        oldWidget.hideAnimationDuration != widget.hideAnimationDuration) {
      _syncAnimationDurations();
    }
    if (oldWidget.dismissOnScroll != widget.dismissOnScroll) {
      _removeScrollListener();
      if (widget.dismissOnScroll) {
        _scrollPosition = Scrollable.maybeOf(context)?.position;
        _scrollPosition?.addListener(_onScroll);
      }
    }
  }

  void _detachController(TooltipController? external) {
    _cancelAutoDismissTimer();
    _showDelayTimer?.cancel();
    _hideDelayTimer?.cancel();
    _removeOverlay();
    _controller.removeListener(_listener);
    if (external == null) _controller.dispose();
  }

  @override
  void dispose() {
    _detachController(widget.controller);
    _removeScrollListener();
    _animationController.dispose();
    super.dispose();
  }

  void _removeScrollListener() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = null;
  }

  void _onScroll() {
    if (_overlayEntry != null) {
      _controller.dismiss();
    }
  }

  void _listener() {
    if (_controller.isShow) {
      _hideDelayTimer?.cancel();
      _hideDelayTimer = null;
      final showDelay = widget.showDelay;
      if (showDelay != null) {
        _showDelayTimer?.cancel();
        _showDelayTimer = Timer(showDelay, () {
          _showDelayTimer = null;
          _show();
        });
      } else {
        _show();
      }
    } else {
      _showDelayTimer?.cancel();
      _showDelayTimer = null;
      final hideDelay = widget.hideDelay;
      if (hideDelay != null) {
        _hideDelayTimer?.cancel();
        _hideDelayTimer = Timer(hideDelay, () {
          _hideDelayTimer = null;
          _dismiss();
        });
      } else {
        _dismiss();
      }
    }
  }

  void _syncAnimationDurations() {
    _animationController.duration =
        widget.showAnimationDuration ?? widget.animationDuration;
    _animationController.reverseDuration =
        widget.hideAnimationDuration ?? widget.animationDuration;
  }

  void _initProperties() {
    _triggerMode = widget.controller == null
        ? widget.triggerMode ?? WidgetTooltipTriggerMode.longPress
        : widget.triggerMode;

    _dismissMode = widget.controller == null
        ? widget.dismissMode ?? WidgetTooltipDismissMode.tapAnywhere
        : widget.dismissMode;
  }

  void _startAutoDismissTimer() {
    if (widget.autoDismissDuration != null) {
      _autoDismissTimer?.cancel();
      _autoDismissTimer = Timer(widget.autoDismissDuration!, () {
        _controller.dismiss();
      });
    }
  }

  void _cancelAutoDismissTimer() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    Widget child = SizedBox(key: _targetKey, child: widget.child);

    if (_triggerMode == WidgetTooltipTriggerMode.hover) {
      child = MouseRegion(
        cursor: widget.mouseCursor ?? MouseCursor.defer,
        onEnter: (_) => _controller.show(),
        onExit: (_) => _controller.dismiss(),
        child: child,
      );
    } else if (widget.mouseCursor != null) {
      child = MouseRegion(cursor: widget.mouseCursor!, child: child);
    }

    // Wrap child with Semantics hints based on trigger mode
    if (widget.semanticLabel != null) {
      child = Semantics(
        label: widget.semanticLabel,
        hint: _triggerMode == WidgetTooltipTriggerMode.longPress
            ? 'Long press to show tooltip'
            : _triggerMode == WidgetTooltipTriggerMode.tap
            ? 'Tap to show tooltip'
            : _triggerMode == WidgetTooltipTriggerMode.doubleTap
            ? 'Double tap to show tooltip'
            : null,
        child: child,
      );
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _triggerMode == WidgetTooltipTriggerMode.tap
            ? _controller.toggle
            : null,
        onLongPress: _triggerMode == WidgetTooltipTriggerMode.longPress
            ? _controller.toggle
            : null,
        onDoubleTap: _triggerMode == WidgetTooltipTriggerMode.doubleTap
            ? _controller.toggle
            : null,
        child: child,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Show / Dismiss
  // ---------------------------------------------------------------------------

  void _show() {
    if (_animationController.isAnimating) return;
    if (_overlayEntry != null) return;

    final target = _targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (target == null || !target.hasSize) return;
    final textDirection = Directionality.of(context);
    final resolvedPadding = widget.padding.resolve(textDirection);
    final layout = _calculateLayout(target, textDirection);
    final horizontalPadding = resolvedPadding.left + resolvedPadding.right;

    final screenMaxWidth =
        MediaQuery.of(context).size.width - horizontalPadding;
    final effectiveMaxWidth = widget.messageMaxWidth != null
        ? min(widget.messageMaxWidth!, screenMaxWidth)
        : screenMaxWidth;

    // Build effective decoration with shadows merged in
    final effectiveDecoration = widget.shadows != null
        ? widget.messageDecoration.copyWith(
            boxShadow: [
              ...?widget.messageDecoration.boxShadow,
              ...widget.shadows!,
            ],
          )
        : widget.messageDecoration;

    final useBubble =
        widget.decorationBuilder == null &&
        (effectiveDecoration.boxShadow?.isNotEmpty ?? false);
    final Widget messageContent = widget.decorationBuilder != null
        ? widget.decorationBuilder!(widget.message)
        : Container(
            padding: useBubble
                ? widget.messagePadding.add(effectiveDecoration.padding)
                : widget.messagePadding,
            decoration: useBubble ? null : effectiveDecoration,
            child: widget.message,
          );

    final Widget messageBox = Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: messageContent,
      ),
    );

    _insertOverlay(messageBox, layout, useBubble ? effectiveDecoration : null);
    if (widget.animation != WidgetTooltipAnimation.none) {
      _animationController.forward();
    } else {
      _animationController.value = 1.0;
    }
    if (widget.semanticLabel != null) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.semanticLabel!,
        textDirection,
      );
    }
    _startAutoDismissTimer();
    widget.onShow?.call();
  }

  void _insertOverlay(
    Widget messageBox,
    _TooltipLayout layout,
    BoxDecoration? shadowedBody,
  ) {
    final animationBuilder = TooltipAnimationBuilder(
      animation: widget.animation,
      animationValue: _animation,
    );

    // Overlap the triangle by one logical pixel to avoid a seam.
    final gap = switch (layout.targetAnchor) {
      Alignment.bottomCenter => EdgeInsets.only(
        top: widget.triangleSize.height - 1,
      ),
      Alignment.topCenter => EdgeInsets.only(
        bottom: widget.triangleSize.height - 1,
      ),
      Alignment.centerRight => EdgeInsets.only(
        left: widget.triangleSize.width - 1,
      ),
      _ => EdgeInsets.only(right: widget.triangleSize.width - 1),
    };
    final Widget combined;
    if (shadowedBody != null) {
      combined = Container(
        padding: gap,
        decoration: _BubbleDecoration(
          body: shadowedBody,
          layout: layout,
          gap: gap,
          arrowSize: widget.triangleSize,
          arrowRadius: widget.triangleRadius,
          arrowColor: widget.triangleColor,
        ),
        child: messageBox,
      );
    } else {
      final triangleDirection = switch (layout.targetAnchor) {
        Alignment.bottomCenter => AxisDirection.up,
        Alignment.topCenter => AxisDirection.down,
        Alignment.centerLeft => AxisDirection.right,
        Alignment.centerRight => AxisDirection.left,
        _ => AxisDirection.down,
      };

      final Widget triangle = SizedBox.fromSize(
        size: widget.triangleSize,
        child: TooltipTriangle(
          direction: triangleDirection,
          color: widget.triangleColor,
          radius: widget.triangleRadius,
        ),
      );

      combined = Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(padding: gap, child: messageBox),
          Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _ArrowDelegate(layout),
              child: triangle,
            ),
          ),
        ],
      );
    }

    _overlayEntry = OverlayEntry(
      builder: (_) {
        Widget tooltipContent = combined;

        // Wrap with close button if configured
        if (widget.closeButton != null) {
          tooltipContent = _buildWithCloseButton(
            child: tooltipContent,
            config: widget.closeButton!,
          );
        }

        // Wrap with onLongPress if configured
        if (widget.onLongPress != null) {
          tooltipContent = GestureDetector(
            onLongPress: widget.onLongPress,
            child: tooltipContent,
          );
        }

        tooltipContent = animationBuilder.build(
          scaleAlignment: layout.followerAnchor,
          child: widget.semanticLabel != null
              ? Semantics(
                  liveRegion: true,
                  label: widget.semanticLabel,
                  child: tooltipContent,
                )
              : tooltipContent,
        );

        return TapRegion(
          onTapInside: _shouldDismissOnTapInside() ? _controller.dismiss : null,
          onTapOutside: widget.barrier == null && _shouldDismissOnTapOutside()
              ? _controller.dismiss
              : null,
          child: Stack(
            children: [
              // Barrier
              if (widget.barrier != null)
                Positioned.fill(
                  child: FadeTransition(
                    opacity: _animation,
                    child: TooltipBarrierWidget(
                      config: _effectiveBarrier(),
                      onTap: _shouldDismissOnTapOutside()
                          ? () => _controller.dismiss()
                          : null,
                    ),
                  ),
                )
              else
                const SizedBox.expand(),
              _TooltipFollower(
                link: _layerLink,
                layout: layout,
                child: tooltipContent,
              ),
            ],
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildWithCloseButton({
    required Widget child,
    required TooltipCloseButton config,
  }) {
    final isOutside = config.position == CloseButtonPosition.outside;
    final halfSize = config.size / 2;

    final closeIcon = Semantics(
      button: true,
      label: 'Close tooltip',
      child: GestureDetector(
        onTap: () => _controller.dismiss(),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(Icons.close, size: config.size, color: config.color),
        ),
      ),
    );

    return Stack(
      clipBehavior: isOutside ? Clip.none : Clip.hardEdge,
      children: [
        child,
        Positioned(
          top: isOutside ? -halfSize : 4,
          right: isOutside ? -halfSize : 4,
          child: closeIcon,
        ),
      ],
    );
  }

  Future<void> _dismiss() async {
    _cancelAutoDismissTimer();
    if (_overlayEntry == null) return;

    try {
      if (widget.animation != WidgetTooltipAnimation.none) {
        await _animationController.reverse();
      }
    } catch (_) {
      // May fail if disposed during animation
    } finally {
      _removeOverlay();
      widget.onDismiss?.call();
    }
  }

  /// Removes the overlay entry without animation. Safe to call multiple times.
  void _removeOverlay() {
    try {
      _overlayEntry?.remove();
    } catch (_) {
      // Overlay may already be removed
    }
    _overlayEntry = null;
  }

  // ---------------------------------------------------------------------------
  // Layout calculation
  // ---------------------------------------------------------------------------

  _TooltipLayout _calculateLayout(
    RenderBox renderBox,
    TextDirection textDirection,
  ) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final safePadding = mediaQuery.padding;

    final center =
        renderBox.localToGlobal(Offset.zero) +
        renderBox.size.center(Offset.zero);
    final inLeftHalf = center.dx <= screenSize.width / 2;
    final showRight = switch (widget.direction) {
      WidgetTooltipDirection.left => false,
      WidgetTooltipDirection.right => true,
      _ =>
        !widget.autoFlip ||
            (textDirection == TextDirection.rtl ? !inLeftHalf : inLeftHalf),
    };
    final showBelow = switch (widget.direction) {
      WidgetTooltipDirection.top => false,
      WidgetTooltipDirection.bottom => true,
      _ => !widget.autoFlip || center.dy <= screenSize.height / 2,
    };

    final vertical = widget.axis == Axis.vertical;
    final targetAnchor = vertical
        ? (showBelow ? Alignment.bottomCenter : Alignment.topCenter)
        : (showRight ? Alignment.centerRight : Alignment.centerLeft);
    // Overflow is physical, independent of the preferred direction or RTL.
    final inTopHalf = center.dy <= screenSize.height / 2;
    final edgeDistance = vertical
        ? min(center.dx, screenSize.width - center.dx)
        : min(center.dy, screenSize.height - center.dy);
    final padding = vertical
        ? widget.padding.horizontal
        : widget.padding.vertical;
    return _TooltipLayout(
      targetAnchor: targetAnchor,
      targetPadding: widget.targetPadding,
      availableHalfExtent: widget.offsetIgnore
          ? double.infinity
          : edgeDistance - padding / 2,
      shiftTowardsEnd: vertical ? inLeftHalf : inTopHalf,
      safeOffset: vertical
          ? (inLeftHalf ? safePadding.left : -safePadding.right)
          : (inTopHalf ? safePadding.top : -safePadding.bottom),
    );
  }

  /// Resolves the effective barrier config, merging deprecated top-level
  /// touchThrough params into the barrier config if needed.
  TooltipBarrier _effectiveBarrier() {
    final barrier = widget.barrier!;
    // If barrier already has touchThrough config, use it directly
    if (barrier.touchThroughArea != null) return barrier;
    // Fall back to deprecated top-level params
    // ignore: deprecated_member_use_from_same_package
    final legacyArea = widget.touchThroughArea;
    if (legacyArea == null) return barrier;
    return TooltipBarrier(
      color: barrier.color,
      showBlur: barrier.showBlur,
      sigmaX: barrier.sigmaX,
      sigmaY: barrier.sigmaY,
      touchThroughArea: legacyArea,
      // ignore: deprecated_member_use_from_same_package
      touchThroughAreaShape: widget.touchThroughAreaShape,
      // ignore: deprecated_member_use_from_same_package
      touchThroughAreaCornerRadius: widget.touchThroughAreaCornerRadius,
    );
  }

  bool _shouldDismissOnTapInside() =>
      _matchesDismissMode(WidgetTooltipDismissMode.tapInside);

  bool _shouldDismissOnTapOutside() =>
      _matchesDismissMode(WidgetTooltipDismissMode.tapOutside);

  bool _matchesDismissMode(WidgetTooltipDismissMode mode) {
    return _dismissMode == mode ||
        _dismissMode == WidgetTooltipDismissMode.tapAnywhere ||
        // ignore: deprecated_member_use_from_same_package
        _dismissMode == WidgetTooltipDismissMode.tapAnyWhere;
  }
}

// The direction is known from the target alone. Only the cross-axis shift
// depends on the message size. Both render objects use the same bubble size.
class _TooltipLayout {
  const _TooltipLayout({
    required this.targetAnchor,
    required this.targetPadding,
    required this.availableHalfExtent,
    required this.shiftTowardsEnd,
    required this.safeOffset,
  });

  final Alignment targetAnchor;
  Alignment get followerAnchor => -targetAnchor;
  final double targetPadding;
  final double availableHalfExtent;
  final bool shiftTowardsEnd;
  final double safeOffset;

  Offset shift(Size bubble) {
    final vertical = targetAnchor.x == 0;
    final halfSize = (vertical ? bubble.width : bubble.height) / 2;
    final overflow = halfSize - availableHalfExtent;
    if (overflow <= 0) return Offset.zero;
    final delta = safeOffset + (shiftTowardsEnd ? overflow : -overflow);
    return vertical ? Offset(delta, 0) : Offset(0, delta);
  }
}

class _ArrowDelegate extends SingleChildLayoutDelegate {
  const _ArrowDelegate(this.layout);
  final _TooltipLayout layout;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final anchor = layout.followerAnchor;
    // Counteract the bubble shift so the tip keeps pointing at the target.
    return anchor.alongSize(size) -
        anchor.alongSize(childSize) -
        layout.shift(size);
  }

  @override
  bool shouldRelayout(_ArrowDelegate oldDelegate) =>
      layout != oldDelegate.layout;
}

class _TooltipFollower extends SingleChildRenderObjectWidget {
  const _TooltipFollower({
    required this.link,
    required this.layout,
    required super.child,
  });

  final LayerLink link;
  final _TooltipLayout layout;

  @override
  _RenderTooltipFollower createRenderObject(BuildContext context) =>
      _RenderTooltipFollower(link, layout);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTooltipFollower renderObject,
  ) {
    renderObject
      ..link = link
      ..placement = layout;
  }
}

// Retain Flutter's layer tracking, transforms and hit testing. The child has
// its final size here, so no measuring overlay or post-frame rebuild is needed.
class _RenderTooltipFollower extends RenderFollowerLayer {
  _RenderTooltipFollower(LayerLink link, this._layout) : super(link: link);

  _TooltipLayout _layout;

  set placement(_TooltipLayout value) {
    if (_layout == value) return;
    _layout = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    leaderAnchor = _layout.targetAnchor;
    followerAnchor = _layout.followerAnchor;
    offset =
        _layout.shift(size) +
        Offset(leaderAnchor.x, leaderAnchor.y) * _layout.targetPadding;
  }
}
