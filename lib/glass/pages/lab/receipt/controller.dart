import 'package:flutter_demo/glass/widgets/bar/bar_model.dart';
import 'package:get/get.dart';

import '../../../widgets/bar/bar_controller.dart';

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
