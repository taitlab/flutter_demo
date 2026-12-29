import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class AddWalletController extends GetxController {
  RxString primaryLabel = 'Loading'.obs;
  RxBool primaryEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.addWallet,
      primaryLabel: primaryLabel,
      primaryEnabled: primaryEnabled,
      onPrimary: () {
        configureBar(
          to: BarMode.none,
        );
        Get.bottomSheet(
          Container(
            color: Colors.red,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('标题'),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: Text('关闭'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void hideBar(){
    configureBar(
      to: BarMode.none,
    );
  }

  void showBar(){
    configureBar(
      to: BarMode.addWallet,
    );
  }
}
