import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

const kBlue = Color(0xFF3D3DF5);
const kConfirmHero = 'confirm-morph';
const _glassLook = LiquidGlassAppearance.ios27RegularDark();

Widget capsuleGlass({required double radius, required Widget child}) =>
    LiquidGlass.withOwnLayer(
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      settings: const LiquidGlassSettings(),
      appearance: _glassLook,
      child: child,
    );

Widget blueStadium() => const DecoratedBox(
  decoration: ShapeDecoration(color: kBlue, shape: StadiumBorder()),
);

Widget confirmHeroFlight(
    BuildContext _,
    Animation<double> _,
    HeroFlightDirection _,
    BuildContext _,
    BuildContext _,
    ) => blueStadium();
