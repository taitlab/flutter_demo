// Manage Wallet layer of the wallet reveal demo: the page hidden behind the
// wallet_home curtain, listed here separately so the entry page stays about tabs.

import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../shared/capsule_glass.dart';
import 'controller.dart';

class ManageWalletsPage extends GetView<ManageWalletsController> {
  const ManageWalletsPage({
    super.key,
    required this.wallets,
    required this.selected,
    required this.onPick,
    required this.onDone,
  });
  final List<(String, String, Color)> wallets;
  final int selected;
  final ValueChanged<int> onPick;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: const Color(0xFF12122A),
      child: ListView(
        padding: EdgeInsets.fromLTRB(18, top + 72, 18, 60),
        children: [
          const Text(
            'Manage Wallet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose the wallet CoinWallet should use.',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 20),
          for (final (i, w) in wallets.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _WalletTile(
                wallet: w,
                trailing: Icon(
                  i == selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: i == selected ? kBlue : Colors.white38,
                ),
                onTap: () => onPick(i),
              ),
            ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onDone,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(27),
                border: Border.all(color: Colors.white.withValues(alpha: .14)),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Done',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTile extends StatelessWidget {
  const _WalletTile({required this.wallet, this.trailing, this.onTap});
  final (String, String, Color) wallet;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (name, addr, color) = wallet;
    return Material(
      color: Colors.white.withValues(alpha: .06),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [color, kBlue]),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      addr,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
