// Home page state holder: the wallet list and the dock controller bootstrap
// that used to live inline in HomePage.build.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/bar/morph_bar.dart';
import '../../widgets/dock/drag_controller.dart';

class HomeController extends GetxController {
  static const List<(String, String, Color)> wallets = [
    ('Main Wallet', '0x71C…9A2', Color(0xFF7B3FE4)),
    ('Savings', '0x3F2…B41', Color(0xFF14B37D)),
    ('Trading', '0xA9D…77E', Color(0xFFF7931A)),
  ];

  @override
  void onInit() {
    super.onInit();
    // Registered with the route; DragController rides along and is cleaned up
    // when this route pops (same lifecycle as the old inline Get.put).
    Get.put(DragController());
    // Home 的底栏形态；返回首页时由 restoreBarFor('/wallet_home') 重放。
    configureBar(to: BarMode.toolbar);
  }
}
