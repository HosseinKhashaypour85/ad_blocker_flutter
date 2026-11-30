import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../bloc/blocklist/blocklist_bloc.dart';
import '../../bloc/blocklist/blocklist_state.dart';
import '../../bloc/shield/shield_bloc.dart';
import '../../bloc/shield/shield_state.dart';
import '../../widgets/sender_card.dart';
import '../../widgets/shield_hero_card.dart';
import '../../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.marginMobile,
        vertical: AppDimensions.spaceMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Top Greeting & Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'دوشنبه، ۱۵ اردیبهشت ۱۴۰۳',
                        style: AppTypography.labelMd(color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'سلام، به پیام‌بان خوش آمدید 👋',
                    style: AppTypography.headlineLgMobile(color: AppColors.onSurface),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'پایش زنده',
                      style: AppTypography.labelSm(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),

          // 2. Interactive Shield Hero Card
          const ShieldHeroCard(),
          const SizedBox(height: AppDimensions.spaceMd),

          // 3. Performance Stats Grid (3 Cards)
          BlocBuilder<ShieldBloc, ShieldState>(
            builder: (context, state) {
              return Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.sms_failed_outlined,
                      iconBgColor: AppColors.errorContainer,
                      iconColor: AppColors.onErrorContainer,
                      title: 'مسدودشده امروز',
                      value: '${state.blockedTodayCount}',
                      badgeText: '۵+ امروز',
                      badgeBgColor: AppColors.errorContainer,
                      badgeTextColor: AppColors.onErrorContainer,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSm),
                  Expanded(
                    child: StatCard(
                      icon: Icons.security,
                      iconBgColor: AppColors.secondaryContainer,
                      iconColor: AppColors.onSecondaryContainer,
                      title: 'فرستنده فعال',
                      value: '${state.activeSendersCount}',
                      badgeText: 'پایدار',
                      badgeBgColor: AppColors.secondaryContainer,
                      badgeTextColor: AppColors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSm),
                  Expanded(
                    child: StatCard(
                      icon: Icons.verified_user_outlined,
                      iconBgColor: AppColors.surfaceContainer,
                      iconColor: AppColors.primary,
                      title: 'درصد ایمنی',
                      value: '${state.accuracyPercentage}٪',
                      badgeText: '۰.۲٪ خطا',
                      badgeBgColor: AppColors.surfaceContainer,
                      badgeTextColor: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppDimensions.spaceLg),

          // 4. Quick Actions Row
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => onNavigateTab(2), // Navigate to Report tab
                  icon: const Icon(Icons.report_problem_outlined, size: 18),
                  label: const Text('گزارش شماره مشکوک'),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => onNavigateTab(1), // Navigate to Blocklist tab
                  icon: const Icon(Icons.list_alt, size: 18),
                  label: const Text('فهرست مسدودها'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceLg),

          // 5. Recent Blocked Activity Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'آخرین پیامک‌های مسدود شده',
                style: AppTypography.headlineSm(color: AppColors.onSurface),
              ),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: Text(
                  'مشاهده همه',
                  style: AppTypography.labelMd(color: AppColors.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),

          // 6. Recent Items List Preview
          BlocBuilder<BlocklistBloc, BlocklistState>(
            builder: (context, state) {
              if (state.isLoading && state.allSenders.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final previewItems = state.allSenders.take(3).toList();
              if (previewItems.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: AppDimensions.roundedLg,
                  ),
                  child: Center(
                    child: Text(
                      'هیچ پیامی مسدود نشده است.',
                      style: AppTypography.bodyMd(color: AppColors.outline),
                    ),
                  ),
                );
              }

              return Column(
                children: previewItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
                    child: SenderCard(
                      item: item,
                      onDelete: () {
                        // Handled via blocklist bloc
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
