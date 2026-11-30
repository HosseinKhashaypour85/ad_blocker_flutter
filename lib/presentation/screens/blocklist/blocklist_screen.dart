import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/services/sms_promotion_scanner.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/persian_utils.dart';
import '../../bloc/blocklist/blocklist_bloc.dart';
import '../../bloc/blocklist/blocklist_event.dart';
import '../../bloc/blocklist/blocklist_state.dart';
import '../../widgets/sender_card.dart';

class BlocklistScreen extends StatefulWidget {
  const BlocklistScreen({super.key});

  @override
  State<BlocklistScreen> createState() => _BlocklistScreenState();
}

class _BlocklistScreenState extends State<BlocklistScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SmsPromotionScanner _smsScanner = SmsPromotionScanner();
  bool _isScanningSms = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BlocklistBloc, BlocklistState>(
      listener: (context, state) {
        if (state.toastMessage != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.secondary,
              shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.secondaryFixed, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.toastMessage!,
                      style: AppTypography.bodyMd(color: Colors.white),
                    ),
                  ),
                ],
              ),
              action: SnackBarAction(
                label: 'بستن',
                textColor: Colors.white,
                onPressed: () {
                  context.read<BlocklistBloc>().add(const DismissToastEvent());
                },
              ),
            ),
          );
          context.read<BlocklistBloc>().add(const DismissToastEvent());
        }
      },
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () async {
            context.read<BlocklistBloc>().add(const LoadBlocklistEvent());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.marginMobile,
              vertical: AppDimensions.spaceMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    context.read<BlocklistBloc>().add(SearchBlocklistEvent(val));
                  },
                  decoration: InputDecoration(
                    hintText: 'جستجو بر اساس شماره، سرشماره یا عنوان تخلف...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.outline),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<BlocklistBloc>().add(const SearchBlocklistEvent(''));
                            },
                          )
                        : const Icon(Icons.tune, color: AppColors.onSurfaceVariant),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceSm),

                // 2. Horizontal Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        context: context,
                        type: SenderType.all,
                        label: 'همه (${PersianUtils.toPersianDigits(state.countAll)})',
                        isSelected: state.selectedType == SenderType.all,
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      _buildFilterChip(
                        context: context,
                        type: SenderType.personal,
                        label: 'سیم‌کارت شخصی (${PersianUtils.toPersianDigits(state.countPersonal)})',
                        isSelected: state.selectedType == SenderType.personal,
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      _buildFilterChip(
                        context: context,
                        type: SenderType.commercial,
                        label: 'سرشماره‌های تجاری (${PersianUtils.toPersianDigits(state.countCommercial)})',
                        isSelected: state.selectedType == SenderType.commercial,
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      _buildFilterChip(
                        context: context,
                        type: SenderType.text,
                        label: 'متنی و بدون شماره (${PersianUtils.toPersianDigits(state.countText)})',
                        isSelected: state.selectedType == SenderType.text,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMd),

                // 3. Quick Stats Ribbon (Bento Micro Card)
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: AppDimensions.roundedLg,
                    border: Border.all(color: AppColors.borderSubtle, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: AppDimensions.roundedDefault,
                        ),
                        child: const Icon(
                          Icons.security,
                          color: AppColors.onSecondaryContainer,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${PersianUtils.toPersianDigits(state.allSenders.length)} فرستنده مسدود',
                              style: AppTypography.headlineSm(color: AppColors.onSurface),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'محافظت هوشمند هوش‌مصنوعی در دستگاه',
                              style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: AppDimensions.roundedFull,
                        ),
                        child: Text(
                          'سپر ۱۰۰٪ فعال',
                          style: AppTypography.labelSm(color: AppColors.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMd),

                // 4. Primary Floating Action Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.roundedMd,
                    ),
                  ),
                  onPressed: () => _openAddSenderDialog(context),
                  icon: const Icon(Icons.add_circle_outline, size: 22),
                  label: const Text('افزودن شماره به لیست مسدودها'),
                ),
                const SizedBox(height: AppDimensions.spaceSm),
                OutlinedButton.icon(
                  onPressed: _isScanningSms ? null : () => _scanSmsAds(context),
                  icon: _isScanningSms
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.mark_email_unread_outlined),
                  label: Text(_isScanningSms
                      ? 'در حال بررسی پیامک‌ها...'
                      : 'پیدا کردن فرستنده‌های تبلیغاتی در پیامک‌ها'),
                ),
                const SizedBox(height: AppDimensions.spaceMd),

                // 5. Blocklist Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'آخرین موارد مسدود شده',
                      style: AppTypography.labelLg(color: AppColors.onSurfaceVariant),
                    ),
                    Text(
                      'مرتب‌سازی: جدیدترین',
                      style: AppTypography.labelSm(color: AppColors.outline),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceSm),

                // 6. Blocklist Items
                if (state.isLoading && state.filteredSenders.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (state.filteredSenders.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.spaceXl),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedLg,
                    ),
                    child: Center(
                      child: Text(
                        'موردی مطابق با جستجو یا فیلتر پیدا نشد.',
                        style: AppTypography.bodyMd(color: AppColors.outline),
                      ),
                    ),
                  )
                else
                  Column(
                    children: state.filteredSenders.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
                        child: SenderCard(
                          item: item,
                          onDelete: () {
                            context.read<BlocklistBloc>().add(
                                  RemoveSenderFromBlocklistEvent(item.address),
                                );
                          },
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required SenderType type,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<BlocklistBloc>().add(FilterBlocklistByTypeEvent(type));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: AppDimensions.roundedFull,
          boxShadow: isSelected ? AppDimensions.elevationLevel1 : null,
        ),
        child: Text(
          label,
          style: AppTypography.labelMd(
            color: isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _scanSmsAds(BuildContext context) async {
    final consent = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('اجازه بررسی پیامک‌ها'),
        content: const Text(
          'برای پیدا کردن فرستنده‌های تبلیغاتی، متن پیامک‌ها روی همین گوشی بررسی می‌شود و به سرور نمی‌رود. '
          'اگر نتیجه را تأیید کنید، فقط سرشماره و دلیل گزارش برای بررسی به API ارسال می‌شود؛ '
          'بعد از تأیید مدیر به فهرست سراسری کاربران اضافه خواهد شد.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('فعلاً نه'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ادامه و درخواست مجوز'),
          ),
        ],
      ),
    );
    if (consent != true || !context.mounted) return;

    final permission = await Permission.sms.request();
    if (!permission.isGranted) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برای بررسی پیامک‌ها باید مجوز پیامک را فعال کنید.')),
      );
      if (permission.isPermanentlyDenied) {
        await openAppSettings();
      }
      return;
    }

    setState(() => _isScanningSms = true);
    try {
      final senders = await _smsScanner.scanPromotionalSenders();
      if (!context.mounted) return;
      setState(() => _isScanningSms = false);

      if (senders.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فرستنده تبلیغاتی در پیامک‌های اخیر پیدا نشد.')),
        );
        return;
      }

      final addSenders = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('${senders.length} فرستنده تبلیغاتی پیدا شد'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: senders
                  .map((sender) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.sms_outlined),
                        title: Text(sender, textDirection: TextDirection.ltr),
                      ))
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('لغو'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('افزودن به فهرست'),
            ),
          ],
        ),
      );
      if (addSenders == true && context.mounted) {
        context.read<BlocklistBloc>().add(AddSmsSendersToBlocklistEvent(senders));
      }
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      setState(() => _isScanningSms = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'خواندن پیامک‌ها ناموفق بود.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      setState(() => _isScanningSms = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خواندن پیامک‌ها ناموفق بود.')),
      );
    }
  }

  void _openAddSenderDialog(BuildContext context) {
    final senderCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusLg)),
      ),
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            top: AppDimensions.spaceLg,
            left: AppDimensions.spaceLg,
            right: AppDimensions.spaceLg,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppDimensions.spaceLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'افزودن دستی به لیست مسدودها',
                style: AppTypography.headlineMd(),
              ),
              const SizedBox(height: 8),
              Text(
                'شماره یا سرشماره مورد نظر بلافاصله در پردازش محلی گوشی شما مسدود خواهد شد.',
                style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              TextField(
                controller: senderCtrl,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'شماره یا سرشماره',
                  hintText: '0912... یا 5000...',
                  prefixIcon: Icon(Icons.phone_android),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'علت مسدودسازی (اختیاری)',
                  hintText: 'مثلاً: تبلیغات مزاحم، فیشینگ و ...',
                  prefixIcon: Icon(Icons.edit_note),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),
              ElevatedButton(
                onPressed: () {
                  final s = senderCtrl.text.trim();
                  if (s.isEmpty) return;
                  context.read<BlocklistBloc>().add(
                        AddSenderToBlocklistEvent(
                          sender: s,
                          reason: reasonCtrl.text.trim(),
                        ),
                      );
                  Navigator.pop(sheetContext);
                },
                child: const Text('ثبت و مسدودسازی'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
