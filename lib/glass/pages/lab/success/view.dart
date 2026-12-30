// ---------------------------------------------------------------------------
// Success page: processing spinner -> check pops in, confetti, timer button.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../effect/shared/capsule_glass.dart';
import '../../../effect/shared/success_circle.dart';
import '../../../effect/shared/timer_button.dart';
import '../receipt/view.dart';
import 'controller.dart';

class SuccessPage extends GetView<SuccessController> {
  const SuccessPage({super.key});

  @override
  Widget build(BuildContext context) => const _SuccessBody();
}

// Processing/confetti state is effect-local animation plumbing, so it stays in
// a private StatefulWidget below the GetView shell.
class _SuccessBody extends StatefulWidget {
  const _SuccessBody();
  @override
  State<_SuccessBody> createState() => _SuccessBodyState();
}

class _SuccessBodyState extends State<_SuccessBody> {
  bool _processing = true;
  bool _confetti = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _confetti = true;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    // Demo layout: circle sits at 35% height, no bottom morph while processing /
    // on success (BARF.ok = 'none'), timer button anchored near the bottom.
    final circleY = top + 180 + 75;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: top + 180),
              Center(
                child: ShowWhenSettled(
                  child: SuccessCircle(processing: _processing, size: 150),
                ),
              ),
              const SizedBox(height: 26),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _processing ? 'Processing' : 'Success',
                  key: ValueKey(_processing),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    _processing ? 'Your transaction is on its way' : 'Your transaction has been submitted and it might take a few minutes to confirm on the network.',
                    key: ValueKey(_processing),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_confetti)
            Positioned.fill(
              child: IgnorePointer(
                child: _ConfettiBurst(
                  originY: circleY,
                  onDone: () {
                    if (mounted) setState(() => _confetti = false);
                  },
                ),
              ),
            ),
          if (!_processing)
            Positioned(
              left: 22,
              right: 22,
              bottom: 34,
              child: TimerButton(
                label: 'View details',
                duration: const Duration(seconds: 4),
                onComplete: (Rect from) {
                  if (!mounted) return;
                  Navigator.of(context).pushReplacement(
                    GrowRoute<void>(
                      from: from,
                      builder: (_) => const ReceiptPage(),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst({required this.onDone, required this.originY});
  final VoidCallback onDone;
  final double originY;
  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _c =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1200),
        )
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ConfettiPainter(_c, widget.originY),
    child: const SizedBox.expand(),
  );
}

class _Particle {
  const _Particle(
    this.angle,
    this.speed,
    this.color,
    this.spin,
    this.w,
    this.h,
    this.delay,
  );
  final double angle, speed, spin, w, h, delay;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.originY) : super(repaint: t);
  final Animation<double> t;
  final double originY;

  static final List<_Particle> _ps = () {
    final r = math.Random(11);
    const colors = [
      kBlue,
      Color(0xFF5A10F5),
      Color(0xFF7D7DFF),
      Colors.white,
      Color(0xFFFFD166),
      Color(0xFF3D3DF5),
      Color(0xFFFF6B9A),
    ];
    return List.generate(
      52,
      (i) => _Particle(
        -math.pi / 2 + (r.nextDouble() - .5) * math.pi * 1.7,
        240 + r.nextDouble() * 460,
        colors[i % colors.length],
        (r.nextDouble() - .5) * 12,
        5 + r.nextDouble() * 5,
        8 + r.nextDouble() * 8,
        r.nextDouble() * .12,
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final raw = t.value;
    if (raw <= 0 || raw >= 1) return;
    final origin = Offset(size.width / 2, originY);
    for (final p in _ps) {
      final tt = ((raw - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (tt <= 0) continue;
      final dir = Offset(math.cos(p.angle), math.sin(p.angle));
      final pos = origin + dir * (p.speed * tt) + Offset(0, 440 * tt * tt);
      final opacity = (1 - tt * tt).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: opacity);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * tt);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
