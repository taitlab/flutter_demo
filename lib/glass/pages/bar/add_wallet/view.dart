import 'package:flutter/material.dart';

import '../../../widgets/morph/bar_shared.dart';

import 'package:get/get.dart';

import '../../../widgets/morph/morph_bar.dart';
import 'controller.dart';

class AddWalletPage extends GetView<AddWalletController> {
  const AddWalletPage({super.key});
  @override
  Widget build(BuildContext context) {
    return BarPageShell(
      title: 'addWallet',
      subtitle: '添加钱包形态',
      children: [
        const BarCard(
          title: 'BarMode.addWallet',
          text: '进入页面时全局底部栏 go(BarMode.addWallet)。',
        ),

        ElevatedButton(
          onPressed: () {
            controller.primaryEnabled.value = !controller.primaryEnabled.value;
          },
          child: const Text('Toggle button state'),
        ),

        ElevatedButton(
          onPressed: () {
            controller.primaryLabel.value = controller.primaryEnabled.isTrue
                ? 'Add Wallet'
                : 'Loading';
          },
          child: const Text('Set button text'),
        ),

        ElevatedButton(
          onPressed: () {
            controller.immediate.value = !controller.immediate.value;
          },
          child: const Text('change immediate'),
        ),

        ElevatedButton(
          onPressed: () {
            controller.hideBar();
          },
          child: const Text('hide morph'),
        ),

        ElevatedButton(
          onPressed: () {
            controller.showBar();
          },
          child: const Text('show morph'),
        ),
      ],
    );
  }
}
