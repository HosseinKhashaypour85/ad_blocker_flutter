import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../bloc/shield/shield_bloc.dart';
import '../bloc/shield/shield_state.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final VoidCallback? onNotificationTap;

  const AppHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.onNotificationTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height + MediaQuery.of(context).padding.top,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        left: AppDimensions.spaceMd,
        right: AppDimensions.spaceMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        border: const Border(
          bottom: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Right Anchor (in RTL): Icon + Title + Shield Indicator
          if (leading != null)
            leading!
          else
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: AppDimensions.roundedMd,
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: AppColors.onSecondaryContainer,
                size: 22,
              ),
            ),
          const SizedBox(width: AppDimensions.spaceSm),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.headlineSm(color: AppColors.onSurface),
              ),
              const SizedBox(height: 2),
              BlocBuilder<ShieldBloc, ShieldState>(
                builder: (context, state) {
                  return Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: state.isShieldEnabled
                              ? AppColors.secondary
                              : AppColors.outline,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.isShieldEnabled ? 'سپر فعال پیام‌بان' : 'سپر غیرفعال',
                        style: AppTypography.labelSm(
                          color: state.isShieldEnabled
                              ? AppColors.secondary
                              : AppColors.outline,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          const Spacer(),

          // Left Actions: Notifications + Profile
          if (actions != null)
            ...actions!
          else ...[
            IconButton(
              icon: const Icon(Icons.notifications_none, size: 22),
              color: AppColors.onSurfaceVariant,
              tooltip: 'اعلان‌ها',
              onPressed: onNotificationTap ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('هیچ اعلان جدیدی وجود ندارد.')),
                    );
                  },
            ),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: AppColors.onPrimary,
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
