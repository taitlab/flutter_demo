// ---------------------------------------------------------------------------
// Confirmation page: slider bar + SlideToConfirm over the empty glass track.

import 'package:flutter/material.dart';

import '../../../widgets/bar/morph_bar.dart';
import '../../../widgets/lab/slide_to_confirm.dart';
import '../../../shared/glass_routes.dart';
import '../../../shared/glass_shared.dart';

import 'package:get/get.dart';

import 'controller.dart';
import '../success/view.dart';

class ConfirmSendPage extends GetView<ConfirmSendController> {
  const ConfirmSendPage({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(18, top + 84, 18, 170),
            children: const [
              Text(
                'Confirmation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 22),
              _TokenSummary(),
              SizedBox(height: 18),
              DetailCard(
                rows: [
                  ('From', 'Main Wallet · 0x71C…9A2'),
                  ('To', '0x3F2C…B41D'),
                  ('Network', 'Ethereum · Mainnet'),
                  ('Network fee', '\$1.24'),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'Slide the knob to send 0.5 ETH.',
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
          Positioned(
            left: 16 + 51 + 12,
            right: 16,
            bottom: 26,
            child: SlideToConfirm(
              height: 51,
              onConfirmed: () {
                if (!context.mounted) return;
                Navigator.of(context)
                    .pushReplacement(morphRoute(const SuccessPage()));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TokenSummary extends StatelessWidget {
  const _TokenSummary();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(
        colors: [Color(0xFF627EEA), Color(0xFF3D3DF5)],
      ),
    ),
    child: const Column(
      children: [
        Text('You send', style: TextStyle(color: Colors.white70, fontSize: 14)),
        SizedBox(height: 8),
        Text(
          '0.5 ETH',
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 6),
        Text(
          '≈ \$1,842.50',
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
      ],
    ),
  );
}
