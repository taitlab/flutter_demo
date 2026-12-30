import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../effect/morph/bar_model.dart';
import '../../../effect/morph/bar_controller.dart';

class ShareController extends GetxController implements IBarController {
  @override
  BarConfig buildBar() => BarConfig(
    initialMode: BarMode.share,
    onPrimary: () {
      Get.bottomSheet(const ListTile(title: Text('Primary tapped')));
    },
  );
}
