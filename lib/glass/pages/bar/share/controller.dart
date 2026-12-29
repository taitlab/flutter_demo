import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/bar_model.dart';
import '../../../widgets/bar/bar_controller.dart';

class ShareController extends GetxController implements IBarController {
  @override
  BarConfig buildConfig() => BarConfig(
    initialMode: BarMode.share,
    onPrimary: () {
      Get.bottomSheet(const ListTile(title: Text('Primary tapped')));
    },
  );
}
