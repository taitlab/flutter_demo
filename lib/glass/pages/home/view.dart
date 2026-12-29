// Wallet reveal demo: wallet_home is a curtain over Manage Wallet.
// The wallet_home tab area lives in widgets/wallet_home/view.dart; this page
// only wires the shell (curtain), the wallet list and the morph morph.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/dock/drag_controller.dart';
import '../../widgets/dock/draggable_dock.dart';
import 'wallet_home/view.dart';
import 'manage_wallets/view.dart';
import 'controller.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final drag = Get.find<DragController>();

    return DraggableDock(
      controller: drag.dockController,
      dockHeight: 70,
      initialDocked: false,
      enableDismiss: false,
      dragAnywhere: true,
      animationDuration: const Duration(milliseconds: 280),
      dismissDuration: const Duration(milliseconds: 220),
      bScale: 0.92,
      topRadius: 24,
      onStatusChanged: (status) {
        debugPrint('status=============================$status');
        controller.dockStatus = status;
      },
      onDismissed: () {},
      pageA: WalletHomeView(onOpen: () => drag.dockController.dock()),
      pageB: ManageWalletsPage(
        wallets: controller.wallets,
        selected: 0,
        onPick: (i) => drag.dockController.expand(),
        onDone: () => drag.dockController.expand(),
      ),
    );
  }
}
