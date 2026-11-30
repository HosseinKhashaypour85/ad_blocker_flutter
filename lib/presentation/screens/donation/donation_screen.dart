import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const _wallets = [
    _DonationWallet(
      name: 'TON',
      asset: 'Toncoin',
      address: 'UQDbJtbAYjfuf9v4_SM9KP0nvJIytu83O4tgR9ON8Iqj4obC',
      icon: Icons.currency_bitcoin,
      color: Color(0xFF0098EA),
    ),
    _DonationWallet(
      name: 'TRON',
      asset: 'TRX',
      address: 'TSJ5Bf4aBLLFqiyY7mzZYe8wikRYdjCdED',
      icon: Icons.bolt,
      color: Color(0xFFEF0027),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.marginMobile),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF17243A), Color(0xFF075E58)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: AppDimensions.roundedXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.volunteer_activism, color: Colors.white, size: 32),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(
                  'حمایت از پیام‌بان',
                  style: AppTypography.headlineLgMobile(color: Colors.white),
                ),
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  'اگر پیام‌بان برایتان مفید بوده، می‌توانید با ارز دیجیتال از ادامهٔ توسعهٔ آن حمایت کنید.',
                  style: AppTypography.bodyMd(color: Colors.white.withValues(alpha: 0.88)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLg),
          Text(
            'انتخاب شبکه',
            style: AppTypography.headlineSm(color: AppColors.onSurface),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          ..._wallets.map((wallet) => Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
                child: _WalletCard(wallet: wallet),
              )),
          const SizedBox(height: AppDimensions.spaceSm),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: AppDimensions.roundedLg,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              'پیش از ارسال، شبکهٔ انتخابی را با شبکهٔ کیف پول خود تطبیق دهید. '
              'انتقال روی شبکهٔ اشتباه ممکن است قابل بازگشت نباشد.',
              style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonationWallet {
  final String name;
  final String asset;
  final String address;
  final IconData icon;
  final Color color;

  const _DonationWallet({
    required this.name,
    required this.asset,
    required this.address,
    required this.icon,
    required this.color,
  });
}

class _WalletCard extends StatelessWidget {
  final _DonationWallet wallet;

  const _WalletCard({required this.wallet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppDimensions.elevationLevel1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: wallet.color.withValues(alpha: 0.12),
                child: Icon(wallet.icon, color: wallet.color),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(wallet.name, style: AppTypography.headlineSm(color: AppColors.onSurface)),
                  Text(wallet.asset, style: AppTypography.labelSm(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          SelectableText(
            wallet.address,
            textDirection: TextDirection.ltr,
            style: AppTypography.bodySm(color: AppColors.onSurface).copyWith(
              fontFamily: 'monospace',
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: wallet.address));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('آدرس ${wallet.name} کپی شد.')),
              );
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('کپی آدرس'),
          ),
        ],
      ),
    );
  }
}
