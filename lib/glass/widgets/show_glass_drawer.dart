//   showGlassDrawer  general bottom sheet: slides up from the bottom edge; inset
//                    glass when partly open, opaque and edge-anchored at full height

// ---------------------------------------------------------------------------
// Drawer: one general open method for every trigger. Slides up from the bottom
// edge with a soft spring; inset glass when partly open, opaque at full height.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'capsule_glass.dart';

Future<T?> showGlassDrawer<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierColor: Colors.black45,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 560),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (c, a, _) => _GlassSheet(open: a, builder: builder),
    ),
  );
}

class _GlassSheet extends StatefulWidget {
  const _GlassSheet({required this.open, required this.builder});
  final Animation<double> open;
  final WidgetBuilder builder;
  @override
  State<_GlassSheet> createState() => _GlassSheetState();
}

class _GlassSheetState extends State<_GlassSheet>
    with SingleTickerProviderStateMixin {
  static const _partial = .62, _full = .94;
  late final _h = AnimationController.unbounded(vsync: this, value: _partial);

  void _drag(DragUpdateDetails d, double screenH) {
    var v = _h.value - d.delta.dy / screenH;
    if (v > _full) v = _full + (v - _full) * .25; // rubber band
    _h.value = math.max(.2, v);
  }

  void _release(DragEndDetails d) {
    final vy = d.velocity.pixelsPerSecond.dy;
    if (_h.value < .45 || vy > 1400) {
      Navigator.of(context).pop();
      return;
    }
    final target = vy < -600
        ? _full
        : vy > 600
        ? _partial
        : (_h.value > .78 ? _full : _partial);
    _h.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 300, damping: 24),
        _h.value,
        target,
        0,
      ),
    );
  }

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AnimatedBuilder(
      animation: Listenable.merge([_h, widget.open]),
      builder: (context, _) {
        final full = ((_h.value - _partial) / (_full - _partial)).clamp(
          0.0,
          1.0,
        );
        final inset = 8 * (1 - full);
        final h = _h.value * size.height;
        final rest = Rect.fromLTWH(
          inset,
          size.height - inset - h,
          size.width - 2 * inset,
          h,
        );
        // Slide up from below the screen; easeOutBack gives a small settle bounce.
        final o = Curves.easeOutBack.transform(
          widget.open.value.clamp(0.0, 1.0),
        );
        final r = rest.translate(0, (1 - o) * (rest.height + inset + 12));
        return Stack(
          children: [
            Positioned.fromRect(
              rect: r,
              child: GestureDetector(
                onVerticalDragUpdate: (d) => _drag(d, size.height),
                onVerticalDragEnd: _release,
                child: capsuleGlass(
                  radius: 34,
                  child: Stack(
                    children: [
                      // Partly open: see-through glass. Full height: opaque.
                      Positioned.fill(
                        child: ColoredBox(
                          color: Color.lerp(
                            const Color(0x8C22223A),
                            const Color(0xFF101020),
                            full,
                          )!,
                        ),
                      ),
                      OverflowBox(
                        alignment: Alignment.topCenter,
                        maxHeight: size.height,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 12),
                            Container(
                              width: 40,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white38,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // 路由链上没有 Material，文字会继承 MaterialApp 的
                            // 兜底样式（monospace + 黄色双下划线），补一层透明
                            // Material 提供正常的 DefaultTextStyle。
                            Material(
                              type: MaterialType.transparency,
                              child: Builder(builder: widget.builder),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
