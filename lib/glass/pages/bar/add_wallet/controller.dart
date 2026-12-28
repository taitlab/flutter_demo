import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class AddWalletController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.addWallet,
      primaryEnabled: true,
      onPrimary: () {
        Get.bottomSheet(const ListTile(title: Text('Primary tapped')));
      },
    );
  }
}
