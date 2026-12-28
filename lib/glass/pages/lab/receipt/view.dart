// Receipt page, grown out of the TimerButton via GrowRoute.

import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../shared/glass_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';

class ReceiptPage extends GetView<ReceiptController> {
  const ReceiptPage({super.key});
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(18, top + 84, 18, 170),
            children: const [
              Text(
                'Sent',
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),
              SizedBox(height: 6),
              Text(
                '0.5 ETH',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 22),
              DetailCard(
                rows: [
                  ('To', '0x3F2C…B41D'),
                  ('Network', 'Ethereum · Mainnet'),
                  ('Network fee', '\$1.24'),
                  ('Status', 'Completed'),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'This page grew out of the timer button (GrowRoute).',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ),
          Positioned.fill(
            child: MorphBar(
              initialMode: BarMode.back,
              onBack: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
