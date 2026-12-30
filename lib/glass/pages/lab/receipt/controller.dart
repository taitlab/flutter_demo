import 'package:flutter_demo/glass/effect/morph/bar_model.dart';
import 'package:get/get.dart';

import '../../../effect/morph/bar_controller.dart';

class ReceiptController extends GetxController implements IBarController {
  @override
  void onInit() {
    // todo
    super.onInit();
  }

  @override
  BarConfig buildBar() {
    return BarConfig(initialMode: BarMode.back, onBack: () => Get.back());
  }
}
