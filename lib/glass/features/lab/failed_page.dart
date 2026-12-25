// Failed transaction page: BarMode.choice (Cancel / Confirm, no back button).

import 'package:flutter/material.dart';

import '../bar/morph_bar.dart';
import 'confirm_send_page.dart';
import '../../shared/glass_routes.dart';
import '../../shared/glass_shared.dart';

class FailedPage extends StatelessWidget {
  const FailedPage({super.key});
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(18, top + 110, 18, 170),
            children: [
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4D6D).withValues(alpha: .18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.priority_high_rounded,
                    color: Color(0xFFFF4D6D),
                    size: 46,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Transaction failed',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'The network rejected the transaction.\nNothing was sent.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const DetailCard(
                rows: [
                  ('Reason', 'Nonce too low'),
                  ('Amount', '0.5 ETH'),
                  ('To', '0x3F2C…B41D'),
                ],
              ),
            ],
          ),
          Positioned.fill(
            child: MorphBar(
              initialMode: BarMode.choice,
              secondaryLabel: 'Cancel',
              ctaLabel: 'Confirm',
              onSecondary: () => Navigator.of(context).pop(),
              onAddWallet: () {
                if (!context.mounted) return;
                context.pushDemoReplacement(const ConfirmSendPage());
              },
            ),
          ),
        ],
      ),
    );
  }
}
