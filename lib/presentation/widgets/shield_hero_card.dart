import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/services/sms_promotion_scanner.dart';
import '../../core/services/sms_notification_access.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../bloc/blocklist/blocklist_bloc.dart';
import '../bloc/blocklist/blocklist_event.dart';
import '../bloc/shield/shield_bloc.dart';
import '../bloc/shield/shield_event.dart';
import '../bloc/shield/shield_state.dart';

class ShieldHeroCard extends StatelessWidget {
  const ShieldHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShieldBloc, ShieldState>(
      builder: (context, state) {
        final isShieldOn = state.isShieldEnabled;

        return ClipRRect(
          borderRadius: AppDimensions.roundedXl,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isShieldOn
                    ? const [
                        Color(0xFF131B2E),
                        Color(0xFF1E293B),
                        Color(0xFF003833),
                      ]
                    : const [
                        Color(0xFF1E293B),
                        Color(0xFF334155),
                        Color(0xFF475569),
                      ],
              ),
              boxShadow: AppDimensions.elevationLevel2,
            ),
            child: Stack(
              children: [
                // Background Radar Ripples
                Positioned(
                  left: -20,
                  bottom: -20,
                  child: CustomPaint(
                    size: const Size(180, 180),
                    painter: _RadarRipplePainter(
                      color: isShieldOn
                          ? AppColors.secondary.withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                ),

                // Foreground Content
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Row: Shield Icon + Text + Switch
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Shield Icon Box
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isShieldOn
                                  ? AppColors.secondary
                                  : AppColors.outline,
                              borderRadius: AppDimensions.roundedMd,
                              boxShadow: isShieldOn
                                  ? [
                                      BoxShadow(
                                        color: AppColors.secondary.withValues(alpha: 0.4),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              isShieldOn ? Icons.security : Icons.shield_outlined,
                              color: AppColors.onSecondary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceMd),

                          // Status Text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سپر محافظت زنده پیام‌بان',
                                  style: AppTypography.headlineSm(
                                    color: AppColors.surfaceContainerLowest,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: isShieldOn
                                            ? AppColors.secondaryFixed
                                            : AppColors.outlineVariant,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isShieldOn
                                          ? 'سپر فعال و در حال محافظت'
                                          : 'سپر موقتاً غیرفعال است',
                                      style: AppTypography.labelMd(
                                        color: isShieldOn
                                            ? AppColors.secondaryFixed
                                            : AppColors.outlineVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Custom Toggle Switch
                          GestureDetector(
                            onTap: () {
                              if (isShieldOn) {
                                context.read<ShieldBloc>().add(const ToggleShieldEvent(false));
                              } else {
                                _activateShield(context);
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 56,
                              height: 32,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: isShieldOn
                                    ? AppColors.secondary
                                    : AppColors.surfaceTint,
                                borderRadius: AppDimensions.roundedFull,
                              ),
                              child: AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                alignment: isShieldOn
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // AI Telemetry Badge
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.spaceSm + 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: AppDimensions.roundedDefault,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.psychology_outlined,
                              color: AppColors.secondaryFixed,
                              size: 20,
                            ),
                            const SizedBox(width: AppDimensions.spaceSm),
                            Expanded(
                              child: Text(
                                'هنگام فعال‌سازی، پیامک‌های تازه روی گوشی بررسی می‌شوند؛ OTP و اطلاعیه‌ها از تبلیغات جدا می‌مانند.',
                                style: AppTypography.bodySm(
                                  color: AppColors.surfaceContainerHigh,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _activateShield(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final consent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('اجازه بررسی پیامک‌ها'),
        content: const Text(
          'برای حذف پیامک‌های مسدود از اعلان، پیام‌بان باید برنامهٔ پیش‌فرض SMS شود. پیامک‌ها روی گوشی ذخیره می‌شوند؛ '
          'پیامک‌های مسدودشده بی‌صدا می‌مانند و برای بقیه اعلان عادی نمایش داده می‌شود. '
          'متن پیام‌ها به سرور نمی‌رود؛ فقط سرشماره و دلیل گزارش برای بررسی مدیر ارسال می‌شود. '
          'پس از تأیید مدیر، سرشماره در فهرست سراسری کاربران قرار می‌گیرد. '
          'این نسخه پیامک متنی را پشتیبانی می‌کند؛ دریافت و نمایش MMS هنوز کامل نیست.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تأیید و ادامه'),
          ),
        ],
      ),
    );
    if (consent != true || !context.mounted) return;

    try {
      var isDefaultSmsApp = await SmsNotificationAccess.isDefaultSmsApp();
      if (!isDefaultSmsApp) {
        isDefaultSmsApp = await SmsNotificationAccess.requestDefaultSmsAppRole();
        if (!isDefaultSmsApp) {
          if (context.mounted) {
            messenger.showSnackBar(
              const SnackBar(content: Text('برای فیلتر بی‌صدای پیامک‌ها، پیام‌بان باید برنامهٔ پیش‌فرض SMS باشد.')),
            );
          }
          return;
        }
      }

      var permission = await Permission.sms.status;
      if (!context.mounted) return;
      if (permission.isPermanentlyDenied || permission.isRestricted) {
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('مجوز پیامک خاموش است'),
            content: const Text(
              'برای اسکن پیامک‌ها، دسترسی پیامک را از تنظیمات برنامه فعال کنید.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('بعداً'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('رفتن به تنظیمات'),
              ),
            ],
          ),
        );
        if (openSettings == true) await openAppSettings();
        return;
      }

      if (!permission.isGranted) {
        final shouldExplain = await Permission.sms.shouldShowRequestRationale;
        if (!context.mounted) return;
        if (shouldExplain) {
          final continueRequest = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('چرا مجوز پیامک لازم است؟'),
              content: const Text(
                'این مجوز فقط برای بررسی محلی پیامک‌های جدید و پیدا کردن تبلیغات لازم است. '
                'OTPها و اطلاعیه‌ها حذف می‌شوند و محتوای پیامک ارسال نمی‌شود.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('درخواست مجوز'),
                ),
              ],
            ),
          );
          if (continueRequest != true || !context.mounted) return;
        }
        permission = await Permission.sms.request();
      }
      if (!permission.isGranted) {
        final shouldExplainAgain = await Permission.sms.shouldShowRequestRationale;
        if (!context.mounted) return;
        if (permission.isPermanentlyDenied || !shouldExplainAgain) {
          final goToSettings = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('مجوز پیامک داده نشد'),
              content: const Text(
                'برای اسکن هنگام فعال‌سازی سپر، مجوز پیامک را از تنظیمات برنامه روشن کنید.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('بعداً'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('تنظیمات'),
                ),
              ],
            ),
          );
          if (goToSettings == true) await openAppSettings();
        } else {
          messenger.showSnackBar(
            const SnackBar(content: Text('بدون مجوز پیامک، سپر فعال نشد.')),
          );
        }
        return;
      }

      // This app posts notifications itself for allowed SMS and skips blocked ones.
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
      if (!context.mounted) return;

      final senders = await SmsPromotionScanner().scanPromotionalSenders();
      if (!context.mounted) return;

      final blocklistBloc = context.read<BlocklistBloc>();
      final shieldBloc = context.read<ShieldBloc>();
      final blockedSenders = <String>{
        ...blocklistBloc.state.allSenders.map((item) => item.address),
        ...senders,
      };
      await SmsNotificationAccess.syncBlockedSenders(blockedSenders);
      await SmsNotificationAccess.setShieldEnabled(true);
      blocklistBloc.add(AddSmsSendersToBlocklistEvent(senders));
      shieldBloc.add(const ToggleShieldEvent(true));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            senders.isEmpty
                ? 'پیامک‌های تازه بررسی شدند؛ سپر فعال شد.'
                : '${senders.length} سرشماره پیدا شد؛ سپر فعال شد و گزارش‌ها برای بررسی ارسال می‌شوند.',
          ),
        ),
      );
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'بررسی پیامک‌ها ناموفق بود؛ سپر فعال نشد.'),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('بررسی پیامک‌ها ناموفق بود؛ سپر فعال نشد.')),
      );
    }
  }
}

class _RadarRipplePainter extends CustomPainter {
  final Color color;

  _RadarRipplePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(center, 30, paint);
    canvas.drawCircle(center, 60, paint);
    canvas.drawCircle(center, 90, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
