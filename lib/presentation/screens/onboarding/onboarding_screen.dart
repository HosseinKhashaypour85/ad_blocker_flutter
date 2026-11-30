import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../main_shell_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final PreferencesService prefs;

  const OnboardingScreen({super.key, required this.prefs});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _smsGranted = false;
  bool _notificationGranted = false;
  bool _batteryGranted = true;

  @override
  void initState() {
    super.initState();
    _checkInitialPermissions();
  }

  Future<void> _checkInitialPermissions() async {
    final sms = await Permission.sms.isGranted;
    final notif = await Permission.notification.isGranted;
    if (mounted) {
      setState(() {
        _smsGranted = sms;
        _notificationGranted = notif;
      });
    }
  }

  int get _completedCount {
    int count = 0;
    if (_smsGranted) count++;
    if (_notificationGranted) count++;
    if (_batteryGranted) count++;
    return count;
  }

  Future<void> _requestSmsPermission() async {
    final status = await Permission.sms.request();
    setState(() {
      _smsGranted = status.isGranted;
    });
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    setState(() {
      _notificationGranted = status.isGranted;
    });
  }

  Future<void> _finishOnboarding() async {
    await widget.prefs.setOnboardingCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MainShellScreen(prefs: widget.prefs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.marginMobile,
            vertical: AppDimensions.spaceLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Brand & Mascot Identity
              Center(
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: AppColors.onSecondary,
                            size: 36,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.sms_outlined,
                              color: AppColors.secondary,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: AppDimensions.roundedFull,
                      ),
                      child: Text(
                        'نسخه سازمانی امن ۲.۴',
                        style: AppTypography.labelSm(color: AppColors.onSecondaryContainer),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'به پیام‌بان خوش آمدید',
                      style: AppTypography.headlineLgMobile(color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'دستیار هوشمند شما در شناسایی پیامک‌های مزاحم، کلاهبرداری و فیشینگ با تکیه بر پردازش محلی امن',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // 2. Privacy Assurance Banner (Zero-Knowledge Promise)
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withValues(alpha: 0.35),
                  borderRadius: AppDimensions.roundedLg,
                  border: Border.all(color: AppColors.secondaryContainer, width: 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: AppDimensions.roundedDefault,
                      ),
                      child: const Icon(Icons.lock_outline, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: AppDimensions.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'حفظ ۱۰۰٪ حریم خصوصی شما',
                                style: AppTypography.labelLg(color: AppColors.onSecondaryFixed),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.check_circle, size: 16, color: AppColors.secondary),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'محتوای پیامک‌های شخصی و کدهای یکبارمصرف (OTP) در هیچ سروری ذخیره نمی‌شوند و پردازش متنی صرفاً روی تراشه گوشی شما انجام می‌گیرد.',
                            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // 3. Permissions Header & Meter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tune, size: 18, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'مجوزهای حیاتی سامانه',
                        style: AppTypography.headlineSm(color: AppColors.onSurface),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    child: Text(
                      '$_completedCount از ۳ تکمیل شده',
                      style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceSm),

              // 4. Permissions Interactive Cards
              _buildPermissionCard(
                icon: Icons.mark_chat_unread_outlined,
                title: 'دسترسی خواندن پیامک‌ها',
                subtitle: 'جهت بررسی الگوهای ورودی، پاکسازی بلادرنگ تبلیغات و کشف لینک‌های آلوده',
                isRequired: true,
                isGranted: _smsGranted,
                onRequest: _requestSmsPermission,
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              _buildPermissionCard(
                icon: Icons.notifications_active_outlined,
                title: 'دسترسی ارسال اعلان‌ها',
                subtitle: 'جهت ارسال هشدارهای فوری فیشینگ و اطلاع‌رسانی پیامک‌های مسدود شده',
                isRequired: true,
                isGranted: _notificationGranted,
                onRequest: _requestNotificationPermission,
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              _buildPermissionCard(
                icon: Icons.battery_saver_outlined,
                title: 'بهینه‌سازی باتری و عملکرد دائم',
                subtitle: 'برای تداوم نظارت هوش مصنوعی در پس‌زمینه بدون توقف توسط سیستم‌عامل',
                isRequired: false,
                isGranted: _batteryGranted,
                onRequest: () {
                  setState(() => _batteryGranted = true);
                },
              ),
              const SizedBox(height: AppDimensions.spaceXl),

              // 5. Start Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
                ),
                onPressed: _finishOnboarding,
                icon: const Icon(Icons.arrow_back, size: 20),
                label: const Text('شروع محافظت و ورود به برنامه'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isRequired,
    required bool isGranted,
    required VoidCallback onRequest,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isGranted ? AppColors.secondaryContainer : AppColors.surfaceContainer,
                  borderRadius: AppDimensions.roundedDefault,
                ),
                child: Icon(
                  icon,
                  color: isGranted ? AppColors.onSecondaryContainer : AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: AppTypography.labelLg(color: AppColors.onSurface),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: isRequired
                                ? AppColors.errorContainer
                                : AppColors.surfaceContainer,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            isRequired ? 'الزامی' : 'پیشنهادی',
                            style: AppTypography.labelSm(
                              color: isRequired
                                  ? AppColors.onErrorContainer
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Align(
            alignment: Alignment.centerLeft,
            child: isGranted
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.secondary, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'مجوز داده شد',
                        style: AppTypography.labelSm(color: AppColors.secondary),
                      ),
                    ],
                  )
                : TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.onSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    onPressed: onRequest,
                    icon: const Icon(Icons.lock_open, size: 16),
                    label: const Text('اعطای مجوز'),
                  ),
          ),
        ],
      ),
    );
  }
}
