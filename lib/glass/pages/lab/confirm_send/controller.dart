import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class ConfirmSendController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.back,
      onBack: () => Get.back(),
    );
  }

}
