// Home curtain of the wallet reveal demo, extracted from the entry page:
// TopGlass header + two tabs (glass effects lab / bar routes list). The tab
// body runs inside EasyRefresh.nested, so both lists join the same
// NestedScrollView host (their ListViews rely on the primary scroll
// controller and must not set their own).

import 'dart:ui' show lerpDouble;

import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/capsule_glass.dart';
import '../../../shared/top_glass.dart';
import '../../../widgets/dock/dock_nested_scroll_registration.dart';
import '../../../widgets/dock/drag_controller.dart';
import '../../../shared/glass_shared.dart';
import 'effect_bar_tab_view.dart';
import 'effect_lab_tab_view.dart';

class WalletHomeView extends StatefulWidget {
  const WalletHomeView({super.key, required this.onOpen});

  /// Curtain entry: the TopGlass back slot and the Manage Wallet pill.
  /// Pull-down inside the tab lists is picked up by WalletRevealShell's
  /// scroll notification listener.
  final VoidCallback onOpen;

  @override
  State<WalletHomeView> createState() => _WalletHomeViewState();
}

class _WalletHomeViewState extends State<WalletHomeView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() => _g = 0)); // 切 tab 时头部回平
  double _g = 0; // tab1 滚动进度，驱动 TopGlass 变玻璃/标题缩进胶囊

  final dragCtr = Get.find<DragController>();

  void _onLabScroll(double g) {
    if (g != _g) setState(() => _g = g);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final fs = lerpDouble(26, 15, _g)!;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) {
          _onLabScroll((n.metrics.pixels / 40).clamp(0.0, 1.0));
        }
        return false; // keep it flowing to WalletRevealShell's curtain listener
      },
      child: Scaffold(
        body: EasyRefresh.nested(
          scrollController: dragCtr.nestedScrollController,
          onRefresh: null,
          header: null,
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // 背景渐变直接挂在 TopGlass 上，不再需要额外 Positioned +
            // IgnorePointer 覆盖层（pinned sliver 本就不与 body 争夺点击）。
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedSliver(
                top + 59, // TopGlass: top + 8 + 51
                TopGlass(
                  layout: TopLayout(
                    key: 'wallets',
                    left: HeaderIcon(
                      icon: Icons.arrow_back_ios_new,
                      // 返回位即幕布入口：下拉打开 Manage Wallet。
                      onTap: widget.onOpen,
                    ),
                    right: GestureDetector(
                      onTap: widget.onOpen,
                      child: const _Pill(text: 'Manage Wallet'),
                    ),
                    rightWidth: 118,
                  ),
                  glass: _g,
                  title: Text(
                    'Wallets',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: fs,
                    ),
                  ),
                  titleGlass: _g,
                  background: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [glassBg, glassBg.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: false,
              delegate: _PinnedSliver(
                46, // TabBar 无 icon 时的默认高度
                TabBar(
                  controller: _tabs,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  indicatorColor: kBlue,
                  tabs: const [
                    Tab(text: 'glass动画'),
                    Tab(text: 'bar动画'),
                  ],
                ),
              ),
            ),
          ],
          body: DockNestedScrollRegistration(
            dockController: dragCtr.dockController,
            child: TabBarView(
              controller: _tabs,
              children: [EffectLabTabView(), const EffectBarTabView()],
            ),
          ),
        ),
      ),
    );
  }
}

/// 固定高度的 pinned header sliver：TopGlass 和 TabBar 都不参与滚动，
/// 所以 min == max extent。
class _PinnedSliver extends SliverPersistentHeaderDelegate {
  const _PinnedSliver(this.height, this.child);
  final double height;
  final Widget child;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => SizedBox(height: height, child: child);

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant _PinnedSliver oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: kBlue.withValues(alpha: .3),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
