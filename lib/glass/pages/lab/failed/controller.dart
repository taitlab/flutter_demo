import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class FailedController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    configureBar(
      to: BarMode.choice,
      secondaryLabel: 'Cancel'.obs,
      primaryLabel: 'Confirm'.obs,
      onSecondary: () => Get.back(),
      onPrimary: () {
        Get.offNamed('/lab/confirm-send');
      },
    );
  }

}
