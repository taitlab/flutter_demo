import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class ShareController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(to: BarMode.share);
  }
}
