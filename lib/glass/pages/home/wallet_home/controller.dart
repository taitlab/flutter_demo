import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/morph/bar_controller.dart';
import '../../../widgets/morph/bar_model.dart';
import '../../../widgets/dock/drag_controller.dart';

class WalletHomeController extends GetxController
    with GetSingleTickerProviderStateMixin
    implements IBarController {
  late final TabController tabs;

  /// tab1 滚动进度，驱动 TopGlass 变玻璃/标题缩进胶囊。
  final g = 0.0.obs;

  DragController get dragCtr => Get.find<DragController>();

  @override
  void onInit() {
    super.onInit();
    tabs = TabController(length: 2, vsync: this)
      ..addListener(() => g.value = 0); // 切 tab 时头部回平
  }

  void onLabScroll(double v) {
    if (v != g.value) g.value = v;
  }

  @override
  void onClose() {
    tabs.dispose();
    super.onClose();
  }

  @override
  BarConfig buildConfig() {
    return BarConfig(initialMode: BarMode.addWallet, onBack: () => Get.back());
  }
}
