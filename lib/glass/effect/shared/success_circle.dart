// Success page circle: the other end of the Hero. It does not go straight to
// Success: while `processing` is true (the transaction is being sent) it shows
// a spinner, and the page shows "Processing" with no confetti and no timer
// button. When it turns false the check pops in; show "Success", the confetti
// and the TimerButton then. Confetti bursts out and fades away within ~1.2s;
// none stays on screen.

import 'package:flutter/material.dart';

import 'capsule_glass.dart';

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
            child: blueStadium(),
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
                  builder: (_, t, _) => Transform.scale(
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

/// Keeps the circle hidden while the route flies in, so only the morphing blue
/// shape is visible until it lands (the demo toggles okc visibility at the end).
class ShowWhenSettled extends StatelessWidget {
  const ShowWhenSettled({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final a = ModalRoute.of(context)?.animation;
    if (a == null) return child;
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: a.status == AnimationStatus.forward ? 0 : 1,
        child: child,
      ),
      child: child,
    );
  }
}
