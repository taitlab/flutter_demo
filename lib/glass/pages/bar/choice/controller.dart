import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/morph/bar_model.dart';
import '../../../widgets/morph/bar_controller.dart';

class ChoiceController extends GetxController implements IBarController {
  @override
  BarConfig buildConfig() => BarConfig(
    initialMode: BarMode.choice,
    onPrimary: () {
      Get.bottomSheet(const ListTile(title: Text('Confirm tapped')));
    },
    onSecondary: () {
      Get.bottomSheet(const ListTile(title: Text('Cancel tapped')));
    },
  );
}
