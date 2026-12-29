import 'package:flutter_demo/glass/widgets/morph/bar_model.dart';
import 'package:get/get.dart';

import '../../../widgets/morph/bar_controller.dart';

class ReceiptController extends GetxController implements IBarController {
  @override
  void onInit() {
    // todo
    super.onInit();
  }

  @override
  BarConfig buildConfig() {
    return BarConfig(initialMode: BarMode.back, onBack: () => Get.back());
  }
}
