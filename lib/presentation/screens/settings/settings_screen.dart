import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/persian_utils.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../bloc/shield/shield_bloc.dart';
import '../../bloc/shield/shield_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message!),
              backgroundColor: state.syncSuccess ? AppColors.secondary : AppColors.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.marginMobile,
            vertical: AppDimensions.spaceMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Overall System Status Card
              BlocBuilder<ShieldBloc, ShieldState>(
                builder: (context, shieldState) {
                  return Container(
                    padding: const EdgeInsets.all(AppDimensions.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedLg,
                      border: Border.all(color: AppColors.borderSubtle, width: 1),
                      boxShadow: AppDimensions.elevationLevel1,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.1),
                                    borderRadius: AppDimensions.roundedMd,
                                  ),
                                  child: const Icon(
                                    Icons.verified_user,
                                    color: AppColors.secondary,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.spaceSm),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shieldState.isShieldEnabled
                                          ? 'سپر محافظت زنده فعال است'
                                          : 'سپر محافظت غیرفعال است',
                                      style: AppTypography.headlineSm(color: AppColors.onSurface),
                                    ),
                                    Text(
                                      'پایش هم‌زمان درگاه ورودی پیام‌ها',
                                      style: AppTypography.labelSm(color: AppColors.secondary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryFixed,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: Text(
                                'پایدار',
                                style: AppTypography.labelSm(color: AppColors.onSecondaryFixed),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),

                        // Sub-status items
                        Container(
                          padding: const EdgeInsets.all(AppDimensions.spaceSm),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: AppDimensions.roundedDefault,
                          ),
                          child: Column(
                            children: [
                              _buildPermissionStatusRow(
                                icon: Icons.sms_outlined,
                                title: 'مجوز خواندن و تحلیل پیامک',
                                statusText: 'فعال',
                              ),
                              const Divider(height: 12),
                              _buildPermissionStatusRow(
                                icon: Icons.notifications_active_outlined,
                                title: 'اعلان‌های فوری امنیتی',
                                statusText: 'مجاز',
                              ),
                              const Divider(height: 12),
                              _buildPermissionStatusRow(
                                icon: Icons.battery_charging_full_outlined,
                                title: 'محافظت نامحدود در پس‌زمینه',
                                statusText: 'بهینه',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 2. Smart Filtering Strategy Section
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: AppDimensions.roundedLg,
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.smart_toy_outlined, size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'رفتار تشخیص و پالایش',
                              style: AppTypography.headlineSm(color: AppColors.onSurface),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            'موتور هوش مصنوعی',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    _buildStrategyRadioCard(
                      context: context,
                      value: 'auto_block',
                      groupValue: state.filterStrategy,
                      title: 'مسدودسازی خودکار فرستنده‌های محرز',
                      subtitle: 'پیامک بدون ایجاد مزاحمت مستقیماً فیلتر می‌شود.',
                      isRecommended: true,
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    _buildStrategyRadioCard(
                      context: context,
                      value: 'notify',
                      groupValue: state.filterStrategy,
                      title: 'اعلان و تأیید کاربر پیش از مسدودسازی',
                      subtitle: 'پیش از اقدام، هشدار امنیتی به کاربر نمایش داده می‌شود.',
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    _buildStrategyRadioCard(
                      context: context,
                      value: 'report_only',
                      groupValue: state.filterStrategy,
                      title: 'فقط ثبت گزارش بدون مسدودسازی',
                      subtitle: 'پیام‌ها تحویل داده شده و صرفاً برچسب می‌خورند.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 3. AI Sensitivity Slider Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: AppDimensions.roundedLg,
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'حساسیت فیلتر هوش مصنوعی',
                          style: AppTypography.labelLg(color: AppColors.onSurface),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            '${PersianUtils.toPersianDigits((state.sensitivity * 100).toInt())}٪',
                            style: AppTypography.labelSm(color: AppColors.onSecondaryContainer),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: state.sensitivity,
                      min: 0.5,
                      max: 1.0,
                      divisions: 5,
                      activeColor: AppColors.secondary,
                      onChanged: (val) {
                        context.read<SettingsBloc>().add(ChangeSensitivityEvent(val));
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('کم (۵۰٪)', style: AppTypography.labelSm(color: AppColors.outline)),
                        Text('متعادل (۷۵٪)', style: AppTypography.labelSm(color: AppColors.outline)),
                        Text('دقیق و سخت‌گیر (۱۰۰٪)', style: AppTypography.labelSm(color: AppColors.outline)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 4. Notifications & Server Config Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: AppDimensions.roundedLg,
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'ارسال اعلان هنگام مسدودسازی',
                        style: AppTypography.labelLg(color: AppColors.onSurface),
                      ),
                      subtitle: Text(
                        'نمایش نوتیفیکیشن سریع به کاربر پس از شناسایی تهدید',
                        style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                      ),
                      value: state.isNotificationsEnabled,
                      activeTrackColor: AppColors.secondary,
                      onChanged: (val) {
                        context.read<SettingsBloc>().add(ToggleNotificationsSettingEvent(val));
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'تنظیمات سرور و کلید مدیر API',
                        style: AppTypography.labelLg(color: AppColors.onSurface),
                      ),
                      subtitle: Text(
                        'آدرس سرویس: ${state.apiBaseUrl}',
                        style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                      ),
                      trailing: const Icon(Icons.tune, color: AppColors.outline),
                      onTap: () => _openServerConfigDialog(context, state),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // 5. Sync Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
                ),
                onPressed: state.isSyncing
                    ? null
                    : () {
                        context.read<SettingsBloc>().add(const SyncRulesWithServerEvent());
                      },
                icon: state.isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_sync_outlined, size: 20),
                label: Text(state.isSyncing ? 'در حال همگام‌سازی...' : 'همگام‌سازی قواعد با سرور مرکزی'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPermissionStatusRow({
    required IconData icon,
    required String title,
    required String statusText,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.secondary),
            const SizedBox(width: 8),
            Text(title, style: AppTypography.bodySm(color: AppColors.onSurface)),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.check_circle, size: 16, color: AppColors.secondary),
            const SizedBox(width: 4),
            Text(statusText, style: AppTypography.labelSm(color: AppColors.secondary)),
          ],
        ),
      ],
    );
  }

  Widget _buildStrategyRadioCard({
    required BuildContext context,
    required String value,
    required String groupValue,
    required String title,
    required String subtitle,
    bool isRecommended = false,
  }) {
    final isSelected = value == groupValue;

    return InkWell(
      onTap: () {
        context.read<SettingsBloc>().add(ChangeFilterStrategyEvent(value));
      },
      borderRadius: AppDimensions.roundedDefault,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spaceSm + 2),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceContainer : AppColors.surfaceContainerLow,
          borderRadius: AppDimensions.roundedDefault,
          border: Border.all(
            color: isSelected ? AppColors.secondary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 2),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.secondary : AppColors.surfaceContainerLowest,
                border: Border.all(
                  color: isSelected ? AppColors.secondary : AppColors.outlineVariant,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: AppTypography.labelLg(color: AppColors.onSurface)),
                      if (isRecommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryFixed,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            'پیشنهادی',
                            style: AppTypography.labelSm(color: AppColors.onSecondaryFixed),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.bodySm(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openServerConfigDialog(BuildContext context, SettingsState state) {
    final urlCtrl = TextEditingController(text: state.apiBaseUrl);
    final keyCtrl = TextEditingController(text: state.adminApiKey ?? '');

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
          title: Text('تنظیمات سرور و احراز هویت', style: AppTypography.headlineMd()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: urlCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'آدرس پایه سرور (API Base URL)',
                  hintText: 'http://10.0.2.2:8080',
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              TextField(
                controller: keyCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'کلید مدیر (ADMIN_API_KEY)',
                  hintText: 'برای مسیرهای مدیریت الزامی است',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<SettingsBloc>().add(
                      UpdateApiConfigEvent(
                        baseUrl: urlCtrl.text.trim(),
                        adminKey: keyCtrl.text.trim(),
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
  }
}
