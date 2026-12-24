// Bar-animation tab of the wallet reveal entry page: a list that jumps to the
// pages/bar pages (registered in app.dart getPages) via Get.toNamed.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'lab/lab_shared.dart';

class TabEffectBarView extends StatelessWidget {
  const TabEffectBarView({super.key});
  static const _items = [
    ('/bar/toolbar', 'toolbar', Icons.dashboard_outlined),
    ('/bar/add-wallet', 'addWallet', Icons.account_balance_wallet_outlined),
    ('/bar/share', 'share', Icons.ios_share),
    ('/bar/search', 'search', Icons.search),
    ('/bar/detail', 'detail', Icons.details_outlined),
    ('/bar/menu', 'menu', Icons.menu_open),
    ('/bar/back', 'back', Icons.arrow_back_outlined),
    ('/bar/choice', 'choice', Icons.touch_app_outlined),
    ('/bar/slider', 'slider', Icons.swipe_outlined),
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 140),
        children: [
          for (final (route, title, icon) in _items)
            LabCard(
              icon: icon,
              title: title,
              sub: "Get.toNamed('$route')",
              onTap: () => Get.toNamed(route),
            ),
        ],
      );
}
