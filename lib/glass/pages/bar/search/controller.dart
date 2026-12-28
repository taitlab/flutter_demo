import 'package:get/get.dart';

import '../../../widgets/bar/morph_bar.dart';

class BarSearchController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    configureBar(to: BarMode.search);
  }
}
