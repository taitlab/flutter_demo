import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../effect/morph/bar_model.dart';
import '../../../effect/morph/bar_controller.dart';

class ChoiceController extends GetxController implements IBarController {
  @override
  BarConfig buildBar() => BarConfig(
    initialMode: BarMode.choice,
    onPrimary: () {
      Get.bottomSheet(const ListTile(title: Text('Confirm tapped')));
    },
    onSecondary: () {
      Get.bottomSheet(const ListTile(title: Text('Cancel tapped')));
    },
  );
}
