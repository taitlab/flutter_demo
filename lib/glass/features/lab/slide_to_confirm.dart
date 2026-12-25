//   SlideToConfirm   knob turns to glass while held, springs back, or morphs into
//                    the Success circle (Hero, tag kConfirmHero)

// ---------------------------------------------------------------------------
// Slide to confirm

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import '../../shared/capsule_glass.dart';

// Both the track and the success circle are stadiums, so the Hero flight only
// has to animate the rect: a capsule becomes a circle on its own.
Widget _blueStadium() => const DecoratedBox(
  decoration: ShapeDecoration(color: kBlue, shape: StadiumBorder()),
);

Widget confirmHeroFlight(
  BuildContext _,
  Animation<double> _,
  HeroFlightDirection _,
  BuildContext _,
  BuildContext _,
) => _blueStadium();

class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.onConfirmed,
    this.label = 'Slide to confirm',
    this.height = 58,
  });
  final VoidCallback onConfirmed;
  final String label;
  final double height;
  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm>
    with SingleTickerProviderStateMixin {
  late final _x = AnimationController.unbounded(vsync: this);
  bool _held = false, _done = false;
  double _max = 1, _lastDx = 0;

  void _start() {
    if (_done) return;
    _x.stop();
    setState(() => _held = true);
  }

  void _move(DragUpdateDetails d) {
    if (_done) return;
    _lastDx = d.delta.dx;
    _x.value = (_x.value + d.delta.dx).clamp(0.0, _max);
  }

  void _end() {
    if (_done) return;
    setState(() => _held = false);
    if (_x.value >= _max * .9) {
      setState(() => _done = true);
      HapticFeedback.mediumImpact();
      _x.animateTo(_max, duration: const Duration(milliseconds: 150));
      Future.delayed(const Duration(milliseconds: 240), widget.onConfirmed);
    } else {
      // Spring, not a curve: it overshoots past the start a little (bounce).
      _x.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 420, damping: 18),
          _x.value,
          0,
          -600,
        ),
      );
    }
  }

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height, k = h - 8;
    return SizedBox(
      height: h,
      child: LayoutBuilder(
        builder: (context, box) {
          _max = box.maxWidth - k - 8;
          return AnimatedBuilder(
            animation: _x,
            builder: (context, _) {
              final p = (_x.value / _max).clamp(0.0, 1.0);
              final stretch = _held ? math.min(.12, _lastDx.abs() * .01) : 0.0;
              return Stack(
                children: [
                  Positioned.fill(
                    child: capsuleGlass(
                      radius: h / 2,
                      child: const SizedBox.expand(),
                    ),
                  ),
                  // Blue fill that flies to the Success circle.
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: _done ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Hero(
                        tag: kConfirmHero,
                        flightShuttleBuilder: confirmHeroFlight,
                        child: _blueStadium(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.only(left: k),
                      child: Center(
                        child: Opacity(
                          opacity: _done ? 0 : (1 - p * 1.7).clamp(0.0, 1.0),
                          child: Text(
                            widget.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4 + _x.value,
                    top: 4,
                    width: k,
                    height: k,
                    child: Semantics(
                      slider: true,
                      value: '${(p * 100).round()}%',
                      label: widget.label,
                      child: GestureDetector(
                        onHorizontalDragDown: (_) => _start(),
                        onHorizontalDragUpdate: _move,
                        onHorizontalDragEnd: (_) => _end(),
                        onHorizontalDragCancel: _end,
                        child: AnimatedScale(
                          scale: _held ? 1.08 : 1,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.diagonal3Values(
                              1 + stretch,
                              1 - stretch / 2,
                              1,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Flat at rest, clear glass while held.
                                LiquidGlassVisibility(
                                  visibility: _held ? 1 : 0,
                                  child: capsuleGlass(
                                    radius: k / 2,
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                                AnimatedOpacity(
                                  opacity: _held || _done ? 0 : 1,
                                  duration: const Duration(milliseconds: 180),
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xFF55556C),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

// Success page circle: the other end of the Hero. It does not go straight to
// Success: while `processing` is true (the transaction is being sent) it shows
// a spinner, and the page shows "Processing" with no confetti and no timer
// button. When it turns false the check pops in; show "Success", the confetti
// and the TimerButton then. Confetti bursts out and fades away within ~1.2s;
// none stays on screen.

class SuccessCircle extends StatelessWidget {
  const SuccessCircle({
    super.key,
    this.size = 150,
    this.processing = false,
    this.coin,
  });

  /// Shown inside the circle while processing (Figma: the coin's logo in the
  /// CoinWallet rings). Page text then: "Processing" / "Your transaction is on its way".
  final Widget? coin;
  final double size;
  final bool processing;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Hero(
            tag: kConfirmHero,
            flightShuttleBuilder: confirmHeroFlight,
            child: _blueStadium(),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: processing
              ? Stack(
                  key: const ValueKey('processing'),
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // White arc spinning around the rim, just outside the circle.
                    SizedBox.square(
                      dimension: size + 20,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    SizedBox.square(
                      dimension: size * .6,
                      child:
                          coin ??
                          const Icon(
                            Icons.currency_bitcoin,
                            color: Colors.white,
                          ),
                    ),
                  ],
                )
              : TweenAnimationBuilder<double>(
                  key: const ValueKey('check'),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: const Interval(.45, 1, curve: Curves.elasticOut),
                  builder: (_, t, __) => Transform.scale(
                    scale: t,
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: size * .5,
                    ),
                  ),
                ),
        ),
      ],
    ),
  );
}
