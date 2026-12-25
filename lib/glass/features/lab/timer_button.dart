//   TimerButton      glass capsule that fills with liquid, tap to pause, then
//                    grows into the next screen (GrowRoute)
// ---------------------------------------------------------------------------
// Self-filling timer button

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/capsule_glass.dart';

class TimerButton extends StatefulWidget {
  const TimerButton({
    super.key,
    required this.label,
    required this.onComplete,
    this.duration = const Duration(seconds: 4),
    this.height = 56,
  });
  final String label;
  final Duration duration;
  final double height;

  /// Called with the button's global rect, so the next page can grow out of it.
  final void Function(Rect from) onComplete;
  @override
  State<TimerButton> createState() => _TimerButtonState();
}

class _TimerButtonState extends State<TimerButton>
    with TickerProviderStateMixin {
  late final _fill = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  late final _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _fill.forward();
    _fill.addStatusListener((s) async {
      if (s != AnimationStatus.completed) return;
      HapticFeedback.lightImpact();
      await _bump.forward(from: 0); // brighten + bounce
      if (!mounted) return;
      final box = context.findRenderObject()! as RenderBox;
      widget.onComplete(box.localToGlobal(Offset.zero) & box.size);
    });
  }

  void _toggle() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _fill.animateBack(
        0,
        duration: const Duration(milliseconds: 600),
      ); // drains back
    } else {
      _fill.forward();
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _wave.dispose();
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: Listenable.merge([_fill, _wave, _bump]),
        builder: (context, _) {
          final b = math.sin(math.pi * _bump.value);
          final secs =
              ((1 - _fill.value) * widget.duration.inMilliseconds / 1000)
                  .ceil();
          return Transform.scale(
            scale: 1 + .06 * b,
            child: SizedBox(
              height: h,
              child: capsuleGlass(
                radius: h / 2,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomPaint(painter: _WaveFill(_fill.value, _wave.value)),
                    ColoredBox(color: Colors.white.withValues(alpha: .25 * b)),
                    Center(
                      child: Text(
                        _paused
                            ? 'Paused · tap to continue'
                            : '${widget.label} · ${secs}s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WaveFill extends CustomPainter {
  _WaveFill(this.p, this.phase);
  final double p, phase;
  @override
  void paint(Canvas canvas, Size s) {
    if (p <= 0) return;
    final x = s.width * p, amp = 5 * math.min(1, p * 8);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(x, 0);
    for (double y = 0; y <= s.height; y += 2) {
      path.lineTo(
        x + amp * math.sin(y / s.height * math.pi * 2 + phase * math.pi * 2),
        y,
      );
    }
    path
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(path, Paint()..color = kBlue);
  }

  @override
  bool shouldRepaint(_WaveFill o) => o.p != p || o.phase != phase;
}

/// Route that grows out of [from] (a button's global rect) to full screen.
class GrowRoute<T> extends PageRouteBuilder<T> {
  GrowRoute({required Rect from, required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (c, _, __) => builder(c),
        transitionsBuilder: (c, a, _, child) {
          final t = Curves.easeInOutCubic.transform(a.value);
          final full = Offset.zero & MediaQuery.sizeOf(c);
          final r = Rect.lerp(from, full, t)!;
          return ClipRRect(
            clipper: _RectClip(r, lerpDouble(from.height / 2, 0, t)!),
            child: child,
          );
        },
      );
}

class _RectClip extends CustomClipper<RRect> {
  _RectClip(this.r, this.radius);
  final Rect r;
  final double radius;
  @override
  RRect getClip(Size size) =>
      RRect.fromRectAndRadius(r, Radius.circular(radius));
  @override
  bool shouldReclip(_RectClip o) => o.r != r || o.radius != radius;
}
