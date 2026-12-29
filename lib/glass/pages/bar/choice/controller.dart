import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class ChoiceController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.choice,
      primaryEnabled: true.obs,
      secondaryEnabled: true.obs,
      onPrimary: () {
        Get.bottomSheet(const ListTile(title: Text('Confirm tapped')));
      },
      onSecondary: () {
        Get.bottomSheet(const ListTile(title: Text('Cancel tapped')));
      },
    );
  }
}
