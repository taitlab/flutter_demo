// Wallet reveal demo: home is a curtain over Manage Wallet.
// The home tab area lives in wallet_home_view.dart; this page only wires the
// shell (curtain), the wallet list and the morph bar.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'drag/draggable_dock.dart';
import 'drag/drag_controller.dart';
import 'manage_wallets.dart';
import 'wallet_home_view.dart';

class HomePage extends GetView<DragController> {
  const HomePage({super.key});

  static const List<(String, String, Color)> _wallets = [
    ('Main Wallet', '0x71C…9A2', Color(0xFF7B3FE4)),
    ('Savings', '0x3F2…B41', Color(0xFF14B37D)),
    ('Trading', '0xA9D…77E', Color(0xFFF7931A)),
  ];

  @override
  Widget build(BuildContext context) {
    Get.put(DragController());
    
    return Scaffold(
      body: DraggableDock(
        controller: controller.dockController,
        dockHeight: 70,
        initialDocked: false,
        enableDismiss: false,
        dragAnywhere: true,
        animationDuration: const Duration(milliseconds: 280),
        dismissDuration: const Duration(milliseconds: 220),
        bScale: 0.92,
        topRadius: 24,
        onStatusChanged: (status) {},
        onDismissed: () {},
        pageA: WalletHomeView(onOpen: () => controller.dockController.dock()),
        pageB: ManageWallets(
          wallets: _wallets,
          selected: 0,
          onPick: (i) => controller.dockController.expand(),
          onDone: () => controller.dockController.expand(),
        ),
      ),
    );
  }
}
