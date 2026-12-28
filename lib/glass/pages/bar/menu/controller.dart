import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class BarMenuController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.menu,
      menuItems: const [
        'View On Explorer',
        'Add Tag',
        'Export Address Private Key',
      ],
      onMenuItem: (item) {
        Get.bottomSheet(ListTile(title: Text(item)));
      },
    );
  }
}
