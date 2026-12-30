// TopGlass         persistent header glass that morphs between pages
// ---------------------------------------------------------------------------
// Persistent top glass, same 51px height as MorphBar so top and bottom match. Put it above your Navigator (MaterialApp.builder), like
// MorphBar, so it never slides away with a page. Give each page a TopLayout;
// on a page change the two slots stretch, shrink (to a vanishing drop when a
// slot is empty) and crossfade their content. `glass` is 0 at the top of the
// page (flat) and 1 once content scrolls under it: feed it from the page's
// ScrollController, e.g. (offset / 40).clamp(0, 1).
//
// Standard for every page:
//   glass = (offset / 40).clamp(0, 1)   buttons turn to glass as content runs under
// Titles: on most pages the large title is page content and just scrolls away;
// pass no `title` (Manage Wallet). A title that must stay (BTC, Search) sits on
// the header line, flat at rest; on scroll it shrinks and a 51px glass pill
// forms around it (`titleGlass` 0 to 1). It is left-aligned: 12px after the
// left button, or at the left edge when there is none.
// One action = 51px circle; two or more = one shared pill. Add a scroll-edge
// fade behind the header (gradient + blur) that follows `glass`.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'capsule_glass.dart';

class TopLayout {
  const TopLayout({
    this.left,
    this.leftWidth = 51,
    this.leftGlassWidth,
    this.right,
    this.rightWidth = 51,
    this.leftTop = 0,
    this.key,
  });
  final Widget? left, right;
  final double leftWidth, rightWidth;

  /// Width of the glass inside the left slot, from its left edge. Null = the
  /// whole slot. Home: 51, so only the avatar turns into a glass circle while
  /// the name beside it stays flat and fades out (no empty glass on the right).
  final double? leftGlassWidth;

  /// Vertical offset of the left slot. BTC page: the star starts beside the
  /// coin row and docks in the header as you scroll:
  /// leftTop = max(0, coinRowY - scrollOffset); glass = docked ? 1 : 0.
  ///
  /// The star belongs to the BTC page, not to the persistent header: it must
  /// slide in and out WITH the page, never morph out of the avatar or the back
  /// button. So put a second TopGlass (left: star) inside the BTC page's own
  /// Stack, and give the persistent TopGlass `left: null` while BTC is shown
  /// (the old left control then shrinks into a drop).
  final double leftTop;
  final Object? key; // identifies the page, for the crossfade
}

class TopGlass extends StatelessWidget {
  const TopGlass({
    super.key,
    required this.layout,
    required this.glass,
    this.title,
    this.titleOpacity = 1,
    this.titleGlass = 0,
    this.titleOffset = Offset.zero,
    this.mini,
    this.onExpand,
    this.background,
  });

  /// Painted behind everything else in the header, filling the same box (top
  /// padding + 51px row). Use it for a scroll-edge fade so the caller doesn't
  /// need a second Positioned + IgnorePointer layer in its own Stack.
  final Widget? background;

  /// The morph's shrink state (MorphBar.mini). When the morph shrinks on scroll the
  /// header shrinks with it: same scale (.84), same spring, anchored at the top.
  final ValueListenable<bool>? mini;

  /// Called on any touch of the header, so a shrunk header (and morph) grows back.
  /// The touched button still runs its action in the same motion.
  final VoidCallback? onExpand;
  final TopLayout layout;
  final double glass;

  /// A title that stays while the page scrolls (BTC, Search). Sticks to the
  /// left: 12px after the left button, or at the left edge. Animate its font
  /// size yourself (Search: 30 -> 18, BTC: 26 -> 15) with the same value you
  /// pass as [titleGlass].
  final Widget? title;
  final double titleOpacity;

  /// 0 = flat text (page at the top), 1 = text inside a 51px glass pill.
  /// Search: (offset / 40).clamp(0, 1). BTC: the dock progress `d` below.
  final double titleGlass;

  /// Moves the title away from its docked spot. BTC page: the header title IS
  /// the coin row's title (hide the one in the page). It rides up with the
  /// row, then docks smoothly:
  ///   titleGlass   = d
  ///   d            = smoothstep(((scroll - max(0, rowY - 48)) / 48).clamp(0, 1))
  ///   titleOffset  = Offset(rowX * (1 - d), max(0, rowY - scroll))
  /// and the title's font size goes 26 -> 15 with d.
  final Offset titleOffset;

  Widget _slot(
    Widget? child,
    double width,
    Alignment align, [
    double? glassWidth,
  ]) => TweenAnimationBuilder<double>(
    tween: Tween(end: child == null ? 0 : width),
    duration: const Duration(milliseconds: 550),
    curve: Curves.easeInOutCubic,
    builder: (_, w, _) {
      final h = math.min(51.0, w);
      if (w < 1) return const SizedBox.shrink();
      return SizedBox(
        width: w,
        height: 51,
        child: Center(
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: math.min(glassWidth ?? w, w),
                    height: h,
                    child: LiquidGlassVisibility(
                      visibility: glass,
                      child: capsuleGlass(
                        radius: h / 2,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(h / 2),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: KeyedSubtree(
                      key: ValueKey(layout.key),
                      child: Align(
                        alignment: align,
                        child: child ?? const SizedBox(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    if (mini == null) return _header(context, false);
    return Listener(
      onPointerDown: (_) => onExpand?.call(),
      child: ValueListenableBuilder<bool>(
        valueListenable: mini!,
        builder: (context, m, _) => _header(context, m),
      ),
    );
  }

  /// Shrinks with the morph, toward [edge]. Left parts shrink toward the left
  /// edge and right parts toward the right, so the buttons stay pinned to the
  /// sides instead of drifting to the middle.
  Widget _shrink(bool m, Alignment edge, Widget child) => AnimatedSlide(
    offset: Offset(0, m ? -6 / 51 : 0), // nudged up, like the demo
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOutBack,
    child: AnimatedScale(
      scale: m ? .84 : 1,
      alignment: edge,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      child: child,
    ),
  );

  Widget _header(BuildContext context, bool m) => Padding(
    padding: EdgeInsets.fromLTRB(
      14,
      MediaQuery.paddingOf(context).top + 8,
      14,
      0,
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (background != null) Positioned.fill(child: background!),
        if (title != null)
          Positioned.fill(
            child: _shrink(
              m,
              Alignment.centerLeft,
              AnimatedPadding(
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeInOutCubic,
                padding: EdgeInsets.only(
                  left: layout.left == null ? 0 : layout.leftWidth + 12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                    // The pill has 18px side padding. With no left button and no
                    // glass, pull the text back 14px so it lines up with the
                    // page's 18px content margin (14 header inset + 18 - 14).
                    offset:
                        titleOffset +
                        Offset(
                          layout.left == null ? -14 * (1 - titleGlass) : 0,
                          0,
                        ),
                    child: Opacity(
                      opacity: titleOpacity,
                      child: SizedBox(
                        height: 51,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: LiquidGlassVisibility(
                                visibility: titleGlass,
                                child: capsuleGlass(
                                  radius: 25.5,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child: Center(
                                widthFactor: 1,
                                child: DefaultTextStyle(
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  child: title!,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Row(
          children: [
            Transform.translate(
              offset: Offset(0, layout.leftTop),
              child: _shrink(
                m,
                Alignment.centerLeft,
                _slot(
                  layout.left,
                  layout.leftWidth,
                  Alignment.centerLeft,
                  layout.leftGlassWidth,
                ),
              ),
            ),
            const Spacer(),
            _shrink(
              m,
              Alignment.centerRight,
              _slot(layout.right, layout.rightWidth, Alignment.centerRight),
            ),
          ],
        ),
      ],
    ),
  );
}
