import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class DetailController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(to: BarMode.detail);
  }
}
