import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

/// back: back button only (forms, lists, and the Confirmation page, where
/// SlideToConfirm sits beside it). addWallet: back + one wide action
/// (primaryLabel). share: back + secondary + primary (secondaryLabel, primaryLabel).
/// choice: [ secondary ] [ primary ], half and half, no back (Transaction failed: Cancel / Confirm).
/// slider: back + an empty glass track; lay SlideToConfirm (clear track) over
/// the right shape so Send / Confirm morph into the slider instead of it
/// sliding in with the page.
enum BarMode {
  toolbar,
  addWallet,
  share,
  search,
  detail,
  menu,
  back,
  choice,
  slider,
}

const _h = 51.0; // bar height (Figma)
const _gap = 12.0; // gap between buttons at rest (Figma)
const _blend = 9.0; // merge distance, must stay below _gap
const _blue = Color(0xFF3D3DF5); // Add Wallet
const _purple = Color(0xFF5A10F5); // Share
const _duration = Duration(milliseconds: 550);

/// One layout: left width, middle width, left|middle gap, middle|right gap,
/// and the opacity of every piece of content. The right width is what's left.
class _Layout {
  const _Layout(this.wl, this.wm, this.g1, this.g2, this.o);
  final double wl, wm, g1, g2;
  final Map<String, double> o;
}

const _keys = [
  'cancel', 'icons', 'back', 'search', 'acc', 'wallet', 'share', //
  'fill', 'mid', 'purple', 'field', 'x', 'icons3', 'more', 'barv', 'menu',
];
const _continuous = {
  'fill',
  'mid',
  'purple',
  'barv',
  'menu',
}; // blend smoothly, no crossfade

_Layout _layoutFor(BarMode m, double w) {
  Map<String, double> on(Map<String, double> v) => {
    for (final k in _keys) k: v[k] ?? (k == 'barv' ? 1 : 0),
  };
  // w 可能很小（首帧未就绪时为 0），以下派生宽度统一兜底为非负。
  final wide = (w - _h - _gap).clamp(0.0, double.infinity);
  final half = ((w - _h - 2 * _gap) / 2).clamp(0.0, double.infinity);
  switch (m) {
    case BarMode.toolbar:
      return _Layout(wide, 0, _gap, 0, on({'icons': 1, 'search': 1}));
    case BarMode.addWallet:
      return _Layout(_h, 0, _gap, 0, on({'back': 1, 'wallet': 1, 'fill': 1}));
    case BarMode.slider:
      return _Layout(_h, 0, _gap, 0, on({'back': 1}));
    case BarMode.choice:
      return _Layout(
        ((w - _gap) / 2).clamp(0.0, double.infinity),
        0,
        _gap,
        0,
        on({'cancel': 1, 'wallet': 1, 'fill': 1}),
      );
    case BarMode.back: // the right shape shrinks into a drop and vanishes
      return _Layout(
        _h,
        0,
        (w - _h).clamp(0.0, double.infinity),
        0,
        on({'back': 1}),
      );
    case BarMode.share:
      return _Layout(
        _h,
        half,
        _gap,
        _gap,
        on({'back': 1, 'acc': 1, 'share': 1, 'fill': 1, 'mid': 1, 'purple': 1}),
      );
    case BarMode.search:
      return _Layout(wide, 0, _gap, 0, on({'field': 1, 'x': 1}));
    case BarMode.detail:
    case BarMode.menu:
      final menu = m == BarMode.menu;
      return _Layout(
        _h,
        (w - 2 * _h - 2 * _gap).clamp(0.0, double.infinity),
        _gap,
        _gap,
        on({
          'back': 1,
          'icons3': 1,
          'more': 1,
          'barv': menu ? 0 : 1,
          'menu': menu ? 1 : 0,
        }),
      );
  }
}

/// Layout at progress t between a and b. Gaps dip mid-way so shapes melt.
_Layout _frame(_Layout a, _Layout b, double t) {
  final e = Curves.easeInOutCubic.transform(t);
  final sn = math.sin(math.pi * e);
  final leftChanges =
      (a.wl - b.wl).abs() > 1 || (a.o['field']! - b.o['field']!).abs() > .5;
  final dip1 = leftChanges ? (_gap - 2) * sn : 0.0;
  final midChanges = (a.wm - b.wm).abs() > 1 || (a.g2 - b.g2).abs() > 1;
  final dip2 = midChanges ? (_gap - 2) * sn : 0.0;
  final out = (1 - e / .4).clamp(0.0, 1.0); // old content gone by 40%
  final inn = ((e - .5) / .5).clamp(0.0, 1.0); // new content from 50%
  final o = <String, double>{};
  for (final k in _keys) {
    final x = a.o[k]!, y = b.o[k]!;
    o[k] = _continuous.contains(k)
        ? lerpDouble(x, y, e)!
        : (x - y).abs() < .01
        ? y
        : x * out + y * inn;
  }
  return _Layout(
    lerpDouble(a.wl, b.wl, e)!,
    lerpDouble(a.wm, b.wm, e)!,
    math.max(0.0, lerpDouble(a.g1, b.g1, e)! - dip1),
    math.max(0.0, lerpDouble(a.g2, b.g2, e)! - dip2),
    o,
  );
}

class MorphBar extends StatefulWidget {
  const MorphBar({
    super.key,
    this.mini,
    this.onBack,
    this.onSearch,
    this.menuItems = const [
      'View On Explorer',
      'Add Tag',
      'Export Address Private Key',
    ],
    this.onMenuItem,
    this.onPrimary,
    this.onSecondary,
    this.primaryLabel = 'Add Wallet',
    this.secondaryLabel = 'Accelerate',
    this.primaryEnabled = true,
    this.secondaryEnabled = true,
    this.initialMode = BarMode.toolbar,
  });

  /// Bottom-bar back (there is no back button at the top of any page).
  final VoidCallback? onBack;

  /// The grey middle button in share mode (Accelerate, Copy, Cancel...).
  final VoidCallback? onSecondary;

  /// Labels change per page: Add Wallet, Send, Submit, Confirm, Swap...
  final String primaryLabel, secondaryLabel;

  /// False: the primary button is dimmed and ignores taps (form not ready).
  final bool primaryEnabled;

  /// False: the secondary button is dimmed and ignores taps (form not ready).
  final bool secondaryEnabled;

  /// Shrink state, shared with the header: pass the same notifier to
  /// TopGlass.mini so the top shrinks and grows together with the bar.
  final ValueNotifier<bool>? mini;
  final List<String> menuItems;
  final ValueChanged<String>? onMenuItem;
  final VoidCallback? onPrimary;
  final ValueChanged<String>? onSearch;
  final BarMode initialMode;

  @override
  State<MorphBar> createState() => MorphBarState();
}

class MorphBarState extends State<MorphBar>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: _duration);
  final _focus = FocusNode();
  final _text = TextEditingController();
  late BarMode _to = widget.initialMode;
  _Layout? _from; // where the running animation started
  _Layout? _now; // last drawn frame, so a new tap can start mid-animation

  // Safari-style minimize: shrink on scroll down, grow back on scroll up or tap.
  bool _mini = false;
  void minimize(bool v) {
    if (v &&
        _to != BarMode.toolbar &&
        _to != BarMode.detail &&
        _to != BarMode.back) {
      return;
    }
    if (v != _mini) setState(() => _mini = v);
    widget.mini?.value = _mini;
  }

  // Runtime-reconfigurable mirrors of the constructor params, so a
  // GlobalKey<MorphBarState> caller can update labels / callbacks / enabled
  // flags without rebuilding the parent. Initialised from the widget and kept
  // in sync by didUpdateWidget.
  late VoidCallback? _onBack = widget.onBack;
  late ValueChanged<String>? _onSearch = widget.onSearch;
  late List<String> _menuItems = widget.menuItems;
  late ValueChanged<String>? _onMenuItem = widget.onMenuItem;
  late VoidCallback? _onPrimary = widget.onPrimary;
  late VoidCallback? _onSecondary = widget.onSecondary;
  late String _primaryLabel = widget.primaryLabel;
  late String _secondaryLabel = widget.secondaryLabel;
  late bool _primaryEnabled = widget.primaryEnabled;
  late bool _secondaryEnabled = widget.secondaryEnabled;

  void configure({
    BarMode? to,
    VoidCallback? onPrimary,
    ValueChanged<String>? onSearch,
    List<String>? menuItems,
    ValueChanged<String>? onMenuItem,
    VoidCallback? onBack,
    VoidCallback? onSecondary,
    String? primaryLabel,
    String? secondaryLabel,
    bool? primaryEnabled,
    bool? secondaryEnabled,
  }) {
    // A param counts as changed only when provided (non-null) and different.
    bool differs(Object? next, Object? cur) => next != null && next != cur;
    final changed =
        differs(onBack, _onBack) ||
        differs(onSearch, _onSearch) ||
        differs(menuItems, _menuItems) ||
        differs(onMenuItem, _onMenuItem) ||
        differs(onPrimary, _onPrimary) ||
        differs(onSecondary, _onSecondary) ||
        differs(primaryLabel, _primaryLabel) ||
        differs(secondaryLabel, _secondaryLabel) ||
        differs(primaryEnabled, _primaryEnabled) ||
        differs(secondaryEnabled, _secondaryEnabled);
    if (changed) {
      setState(() {
        _onBack = onBack ?? _onBack;
        _onSearch = onSearch ?? _onSearch;
        _menuItems = menuItems ?? _menuItems;
        _onMenuItem = onMenuItem ?? _onMenuItem;
        _onPrimary = onPrimary ?? _onPrimary;
        _onSecondary = onSecondary ?? _onSecondary;
        _primaryLabel = primaryLabel ?? _primaryLabel;
        _secondaryLabel = secondaryLabel ?? _secondaryLabel;
        _primaryEnabled = primaryEnabled ?? _primaryEnabled;
        _secondaryEnabled = secondaryEnabled ?? _secondaryEnabled;
      });
    }
    if (to != null) go(to);
  }

  @override
  void didUpdateWidget(MorphBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the imperative mirrors in sync when the parent passes new values.
    if (oldWidget.onPrimary != widget.onPrimary) _onPrimary = widget.onPrimary;
    if (oldWidget.onSearch != widget.onSearch) _onSearch = widget.onSearch;
    if (oldWidget.menuItems != widget.menuItems) _menuItems = widget.menuItems;
    if (oldWidget.onMenuItem != widget.onMenuItem) {
      _onMenuItem = widget.onMenuItem;
    }
    if (oldWidget.onBack != widget.onBack) _onBack = widget.onBack;
    if (oldWidget.onSecondary != widget.onSecondary) {
      _onSecondary = widget.onSecondary;
    }
    if (oldWidget.primaryLabel != widget.primaryLabel) {
      _primaryLabel = widget.primaryLabel;
    }
    if (oldWidget.secondaryLabel != widget.secondaryLabel) {
      _secondaryLabel = widget.secondaryLabel;
    }
    if (oldWidget.primaryEnabled != widget.primaryEnabled) {
      _primaryEnabled = widget.primaryEnabled;
    }
    if (oldWidget.secondaryEnabled != widget.secondaryEnabled) {
      _secondaryEnabled = widget.secondaryEnabled;
    }
  }

  void go(BarMode m) {
    if (m == _to && !_ctrl.isAnimating) return;
    setState(() {
      _from = _now;
      _to = m;
      _mini = false;
    });
    widget.mini?.value = false;
    _ctrl.forward(from: 0);
    if (m == BarMode.search) {
      _focus.requestFocus(); // opens the keyboard while the bar morphs
    } else {
      _focus.unfocus();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  // Place MorphBar with Positioned.fill over your screen. It only takes taps
  // on the bar itself (and on the scrim while the menu is open).
  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.viewInsetsOf(context).bottom; // keyboard height
    return LayoutBuilder(
      builder: (context, box) {
        // 首帧或窗口尺寸未就绪时 box.maxWidth 可能是 0（Android 上曾出现
        // "Width is zero. 0,0"），这里先兜底，避免下游算出负宽度。
        final w = (box.maxWidth - 32).clamp(0.0, double.infinity);
        return AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final target = _layoutFor(_to, w);
            final l = _frame(_from ?? target, target, _ctrl.value);
            _now = l;
            final barv = l.o['barv']!, menu = l.o['menu']!;
            final barBottom = kb > 0 ? kb + 10 : 26.0;
            return Stack(
              children: [
                if (menu > .05)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => go(BarMode.detail),
                    ),
                  ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: barBottom,
                  height: _h,
                  child: IgnorePointer(
                    ignoring: barv < .95,
                    child: Listener(
                      onPointerDown: (_) => minimize(false),
                      // Shrink (scroll minimize): every shape shrinks toward its own
                      // side, so the left shape stays pinned left and search /
                      // more / actions stay pinned right (see _shape).
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _mini ? 1 : 0),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutBack,
                        builder: (context, m, _) => Transform.translate(
                          offset: Offset(0, 10 * m),
                          child: Transform.scale(
                            scale: .94 + .06 * barv,
                            // Fades refraction, light and blur, not just opacity.
                            child: LiquidGlassVisibility(
                              visibility: barv,
                              child: _bar(w, l, 1 - .16 * m),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (menu > .01) _menu(menu, barBottom, box.maxWidth - 32),
              ],
            );
          },
        );
      },
    );
  }

  static const _menuW = 250.0, _itemH = 46.0;

  // Safari-style: the ... button itself grows into the menu. Its dots turn
  // violet on tap, it swells as a round blob with a little overshoot, and the items come
  // into focus as it lands. Closing runs the same path backwards.
  Widget _menu(double m, double barBottom, double maxW) {
    final mw = math.min(_menuW, maxW).clamp(0.0, double.infinity);
    final mh = _menuItems.length * _itemH + 16;
    final g = (1 + 2.2 * math.pow(m - 1, 3) + 1.2 * math.pow(m - 1, 2))
        .toDouble(); // overshoot
    final w = lerpDouble(_h, mw, g)!, h = lerpDouble(_h, mh, g)!;
    final radius = math.max(
      26.0,
      math.min(w, h) / 2 * (1 - g.clamp(0.0, 1.0)) + 26 * g.clamp(0.0, 1.0),
    );
    final sharp = ((m - .3) / .55).clamp(0.0, 1.0);
    return Positioned(
      right: 16,
      bottom: barBottom,
      width: w,
      height: h,
      child: IgnorePointer(
        ignoring: m < .95,
        child: LiquidGlass.withOwnLayer(
          shape: LiquidRoundedSuperellipse(borderRadius: radius),
          settings: const LiquidGlassSettings(),
          appearance: const LiquidGlassAppearance.ios27RegularDark(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: Colors.black.withValues(alpha: .25)),
              // The ... dots stay pinned where the button was, fading out fast.
              Positioned(
                right: 0,
                bottom: 0,
                width: _h,
                height: _h,
                child: Opacity(
                  opacity: (1 - m * 3).clamp(0.0, 1.0),
                  child: const Icon(Icons.more_horiz, color: Colors.white),
                ),
              ),
              // Items are laid out at full size and revealed as the glass grows.
              OverflowBox(
                alignment: Alignment.bottomRight,
                minWidth: mw,
                maxWidth: mw,
                minHeight: mh,
                maxHeight: mh,
                child: Opacity(
                  opacity: ((m - .25) / .45).clamp(0.0, 1.0),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: (1 - sharp) * 7,
                      sigmaY: (1 - sharp) * 7,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final item in _menuItems)
                              SizedBox(
                                height: _itemH,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  // Item highlight shows briefly, then the menu
                                  // shrinks back into the ... button.
                                  onTap: () async {
                                    await Future<void>.delayed(
                                      const Duration(milliseconds: 160),
                                    );
                                    _onMenuItem?.call(item);
                                    go(BarMode.detail);
                                  },
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Text(
                                        item,
                                        maxLines: 1,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(double w, _Layout l, [double s = 1]) {
    final o = l.o;
    final wide = (w - _h - _gap).clamp(0.0, double.infinity);
    final wr = (w - l.wl - l.g1 - l.wm - l.g2).clamp(0.0, double.infinity);
    final fill = Color.lerp(
      _blue,
      _purple,
      o['purple']!,
    )!.withValues(alpha: o['fill']! * (_primaryEnabled ? 1 : .35));

    return LiquidGlassLayer(
      defaultAppearance: const LiquidGlassAppearance.ios27RegularDark(),
      child: LiquidGlassBlendGroup(
        blend: _blend,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // LEFT: toolbar icons / back / search field
            _shape(
              x: 0,
              w: l.wl,
              s: s,
              single: o['back']! > .5 || o['cancel']! > .5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _fade(
                    o['cancel']! * (_secondaryEnabled ? 1 : .45),
                    _label(
                      _secondaryLabel,
                      _secondaryEnabled ? _onSecondary : null,
                    ),
                  ),
                  _fade(
                    o['icons']!,
                    OverflowBox(
                      minWidth: wide,
                      maxWidth: wide,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Demo mapping, point these at your own flows.
                          _icon(Icons.arrow_upward, () => go(BarMode.share)),
                          _icon(Icons.arrow_downward, () => go(BarMode.share)),
                          _icon(Icons.show_chart, () => go(BarMode.addWallet)),
                          _icon(
                            Icons.qr_code_scanner,
                            () => go(BarMode.addWallet),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _fade(
                    o['back']!,
                    _icon(
                      Icons.arrow_back_ios_new,
                      _onBack ?? () => go(BarMode.toolbar),
                    ),
                  ),
                  _fade(
                    o['field']!,
                    OverflowBox(
                      minWidth: wide,
                      maxWidth: wide,
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _text,
                                focusNode: _focus,
                                onChanged: _onSearch,
                                cursorColor: const Color(0xFF7D7DFF),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                                decoration: const InputDecoration.collapsed(
                                  hintText: 'Search tokens',
                                  hintStyle: TextStyle(color: Colors.white54),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // MIDDLE: Accelerate / 3 actions (grows out of the gap as a drop)
            if (l.wm > .5)
              _shape(
                x: l.wl + l.g1,
                w: l.wm,
                s: s,
                // The 3-icon pill (back + icons + more) stays centred;
                // Accelerate and other actions shrink toward the right.
                ax: lerpDouble(w, w / 2, o['icons3']!)!,
                single: o['acc']! > .5,
                color: Colors.white.withValues(alpha: .2 * o['mid']!),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _fade(
                      o['acc']! * (_secondaryEnabled ? 1 : .45),
                      _label(
                        _secondaryLabel,
                        _secondaryEnabled
                            ? (_onSecondary ?? () => go(BarMode.addWallet))
                            : null,
                      ),
                    ),
                    _fade(
                      o['icons3']!,
                      OverflowBox(
                        minWidth: (w - 2 * _h - 2 * _gap).clamp(
                          0.0,
                          double.infinity,
                        ),
                        maxWidth: (w - 2 * _h - 2 * _gap).clamp(
                          0.0,
                          double.infinity,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _icon(Icons.arrow_upward, () {}),
                            _icon(Icons.arrow_downward, () {}),
                            _icon(Icons.show_chart, () {}),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // RIGHT: search / X / more / Add Wallet / Share
            if (wr > .5)
              _shape(
                x: w - wr,
                w: wr,
                s: s,
                ax: w,
                single: true,
                color: fill,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _fade(
                      o['search']!,
                      _icon(Icons.search, () => go(BarMode.search)),
                    ),
                    _fade(
                      o['x']!,
                      _icon(Icons.close, () {
                        _text.clear();
                        _onSearch?.call('');
                        go(BarMode.toolbar);
                      }),
                    ),
                    _fade(
                      o['more']!,
                      _icon(Icons.more_horiz, () => go(BarMode.menu)),
                    ),
                    _fade(
                      o['wallet']! * (_primaryEnabled ? 1 : .45),
                      _label(
                        _primaryLabel,
                        _primaryEnabled ? _onPrimary : null,
                      ),
                    ),
                    _fade(o['share']!, _label(_primaryLabel, _onPrimary)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Small shapes become circles of diameter w, like a drop.
  Widget _shape({
    required double x,
    required double w,
    Color? color,
    bool single = false,
    double s = 1, // shrink factor (1 = full size)
    double ax = 0, // the edge it shrinks toward: 0 = left, bar width = right
    required Widget child,
  }) {
    final h0 = math.min(_h, w);
    final h = h0 * s;
    final inner = child;
    child = s == 1
        ? inner
        : OverflowBox(
            minWidth: w,
            maxWidth: w,
            minHeight: h0,
            maxHeight: h0,
            child: Transform.scale(scale: s, child: inner),
          );
    return Positioned(
      left: ax + (x - ax) * s,
      top: _h - _h * s / 2 - h / 2, // shrinks toward the bar's bottom line
      width: w * s,
      height: h,
      // Press: a single button swells ~9px, brightens and springs back with a
      // bounce (like the iOS Clock + button). Multi-icon pills swell slightly.
      child: LiquidStretch(
        interactionScale: single ? (h > 0 ? 1 + 9 / h : 1.03) : 1.03,
        child: LiquidGlass.grouped(
          shape: LiquidRoundedSuperellipse(borderRadius: h / 2),
          child: ColoredBox(
            color: color ?? Colors.transparent,
            child: _PressGlow(child: child),
          ),
        ),
      ),
    );
  }

  Widget _fade(double v, Widget child) => IgnorePointer(
    ignoring: v < .95,
    child: Opacity(opacity: v, child: child),
  );

  Widget _icon(IconData icon, VoidCallback onTap) => Center(
    child: _PressIcon(icon: icon, onTap: onTap),
  );

  Widget _label(String text, VoidCallback? onTap) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Center(
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// Icon button whose icon brightens and glows while pressed, then eases back.
/// No colour change, background flash or ripple.
class _PressIcon extends StatefulWidget {
  const _PressIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  State<_PressIcon> createState() => _PressIconState();
}

class _PressIconState extends State<_PressIcon> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => _set(true),
    onTapUp: (_) => _set(false),
    onTapCancel: () => _set(false),
    onTap: widget.onTap,
    child: SizedBox(
      width: 44,
      height: 44,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _down ? 1 : 0),
        // Instant on press, eases back on release.
        duration: Duration(milliseconds: _down ? 0 : 300),
        builder: (_, t, __) => Icon(
          widget.icon,
          size: 24,
          color: Color.lerp(
            Colors.white.withValues(alpha: .86),
            Colors.white,
            t,
          ),
          shadows: [
            Shadow(
              color: Colors.white.withValues(alpha: .75 * t),
              blurRadius: 12 * t,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Brightens the glass while a finger is down on it. Uses a Listener, so it
/// never blocks the button's own tap.
class _PressGlow extends StatefulWidget {
  const _PressGlow({required this.child});
  final Widget child;
  @override
  State<_PressGlow> createState() => _PressGlowState();
}

class _PressGlowState extends State<_PressGlow> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: _down ? 1 : 0),
      duration: Duration(milliseconds: _down ? 80 : 300),
      builder: (_, t, child) => ColoredBox(
        color: Colors.white.withValues(alpha: .14 * t),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

// ---------------------------------------------------------------------------
// Global handle (merged from the old pages/bar/morph_bar.dart)
//
// The app.dart global MorphBar (built in GetMaterialApp.builder, outside the
// Navigator) is reached through this key. Bar pages configure it from their
// controller's onInit via [configureBar]; entering a page morphs the bar to
// that page's mode.

/// The app.dart global MorphBar must be created with this key, otherwise
/// [configureBar] silently does nothing.
final barKey = GlobalKey<MorphBarState>();

/// Configure the global bar after the current build frame. It wraps
/// [MorphBarState.configure] in a post-frame callback, so it is safe to call
/// from build() and from frequent UI updates (e.g. toggling primaryEnabled /
/// secondaryEnabled as a form's validity changes). Repeated identical calls
/// are no-ops because configure() only rebuilds when a value actually differs.
void configureBar({
  BarMode? to,
  VoidCallback? onPrimary,
  ValueChanged<String>? onSearch,
  List<String>? menuItems,
  ValueChanged<String>? onMenuItem,
  VoidCallback? onBack,
  VoidCallback? onSecondary,
  String? primaryLabel,
  String? secondaryLabel,
  bool? primaryEnabled,
  bool? secondaryEnabled,
}) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    barKey.currentState?.configure(
      to: to,
      onPrimary: onPrimary,
      onSearch: onSearch,
      menuItems: menuItems,
      onMenuItem: onMenuItem,
      onBack: onBack,
      onSecondary: onSecondary,
      primaryLabel: primaryLabel,
      secondaryLabel: secondaryLabel,
      primaryEnabled: primaryEnabled,
      secondaryEnabled: secondaryEnabled,
    );
  });
}
