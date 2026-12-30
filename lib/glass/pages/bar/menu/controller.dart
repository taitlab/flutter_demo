import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../effect/morph/bar_model.dart';
import '../../../effect/morph/bar_controller.dart';

class BarMenuController extends GetxController implements IBarController {
  @override
  BarConfig buildBar() => BarConfig(
    initialMode: BarMode.menu,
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
