import 'package:flutter/material.dart';
import 'package:flutter_demo/glass/widgets/morph/bar_model.dart';
import 'package:get/get.dart';

import '../../../widgets/morph/bar_handle.dart';
import '../../../widgets/morph/bar_controller.dart';
import '../../../widgets/morph/morph_bar.dart';

class AddWalletController extends GetxController implements IBarController {
  RxString primaryLabel = 'Loading'.obs;
  RxBool primaryEnabled = false.obs;
  RxBool immediate = false.obs;
  Rx<BarMode> initialMode = BarMode.addWallet.obs;

  @override
  void onInit() {
    super.onInit();
  }



  @override
  BarConfig buildConfig() {
    return BarConfig(
      initialMode: BarMode.addWallet,
      primaryLabel: primaryLabel.value,
      primaryEnabled: primaryEnabled.value,
      onPrimary: () {
        BarHandle.hide(true);
        Get.bottomSheet(
          Container(
            color: Colors.red,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('标题 $immediate'),
                ElevatedButton(onPressed: () => Get.back(), child: Text('关闭')),
              ],
            ),
          ),
        );
      },
    );
  }

  void hideBar() {
    BarHandle.hide(immediate.isTrue);
  }

  void showBar() {
    BarHandle.show();
  }
}
