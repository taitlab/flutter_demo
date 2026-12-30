// Bar-animation tab of the wallet reveal entry page: a list that jumps to the
// pages/morph/* views (registered in routes/app_pages.dart getPages) via Get.toNamed.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../effect/shared/glass_shared.dart';
import '../../../routes/page_name.dart';

class EffectBarTabView extends StatelessWidget {
  const EffectBarTabView({super.key});
  static const _items = [
    (PageName.barToolbar, 'toolbar', Icons.dashboard_outlined),
    (PageName.barAddWallet, 'addWallet', Icons.account_balance_wallet_outlined),
    (PageName.barShare, 'share', Icons.ios_share),
    (PageName.barSearch, 'search', Icons.search),
    (PageName.barDetail, 'detail', Icons.details_outlined),
    (PageName.barMenu, 'menu', Icons.menu_open),
    (PageName.barBack, 'back', Icons.arrow_back_outlined),
    (PageName.barChoice, 'choice', Icons.touch_app_outlined),
    (PageName.barSlider, 'slider', Icons.swipe_outlined),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 140),
    children: [
      for (final (route, title, icon) in _items)
        GlassCard(
          icon: icon,
          title: title,
          sub: "Get.toNamed('$route')",
          onTap: () => Get.toNamed(route),
        ),
    ],
  );
}
