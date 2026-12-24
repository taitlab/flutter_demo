// Shared route transitions for the glass demo pages.

import 'package:flutter/material.dart';

/// iOS-style push from the demo (550ms, easeInOutCubic): the new page slides in
/// from the right with a left shadow while the page underneath drifts 30% left
/// and dims to 45%. Popping runs the same motion backwards.
Route<void> demoPushRoute(Widget page) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 550),
      reverseTransitionDuration: const Duration(milliseconds: 550),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final w = MediaQuery.sizeOf(context).width;
        final e = Curves.easeInOutCubic.transform(animation.value);
        final under =
            Curves.easeInOutCubic.transform(secondaryAnimation.value);
        return Transform.translate(
          offset: Offset((1 - e) * w - .3 * under * w, 0),
          child: Stack(fit: StackFit.expand, children: [
            DecoratedBox(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .5 * e * (1 - under)),
                  offset: const Offset(-24, 0),
                  blurRadius: 40,
                ),
              ]),
              child: child,
            ),
            if (under > 0)
              IgnorePointer(
                child: ColoredBox(
                    color: Colors.black.withValues(alpha: .45 * under)),
              ),
          ]),
        );
      },
    );

/// Track -> Success circle from the demo (720ms): the confirmation page stays
/// put underneath and the success page fades in on top (opacity p*1.6) while
/// the blue Hero capsule grows from the track into the circle, overshooting a
/// touch (SuccessCircle's Hero carries the demo's spring curve).
Route<void> morphRoute(Widget page) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 720),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) =>
          Opacity(opacity: (a.value * 1.6).clamp(0.0, 1.0), child: child),
    );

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

/// Global entry point for [demoPushRoute]: context.pushDemo(Page()).
/// GetMaterialApp only supports built-in transitions (defaultTransition is
/// an enum), so the custom push lives here instead of an app-level setting.
extension DemoNavigator on BuildContext {
  Future<void> pushDemo(Widget page) => Navigator.of(this).push(demoPushRoute(page));
  Future<void> pushDemoReplacement(Widget page) =>
      Navigator.of(this).pushReplacement(demoPushRoute(page));
}
