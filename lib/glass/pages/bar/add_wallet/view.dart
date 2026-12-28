import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/bar/bar_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class AddWalletPage extends GetView<AddWalletController> {
  const AddWalletPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const BarPageShell(
      mode: BarMode.addWallet,
      title: 'addWallet',
      subtitle: '添加钱包形态',
      children: [
        BarCard(
          title: 'BarMode.addWallet',
          text: '进入页面时全局底部栏 go(BarMode.addWallet)。',
        ),
      ],
    );
  }
}
