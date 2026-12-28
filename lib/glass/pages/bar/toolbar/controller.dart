import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class ToolbarController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(to: BarMode.toolbar);
  }
}
