import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/persian_utils.dart';
import '../../bloc/report/report_bloc.dart';
import '../../bloc/report/report_event.dart';
import '../../bloc/report/report_state.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final TextEditingController _senderController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _senderController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportBloc, ReportState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }

        if (state.isSuccess) {
          showDialog(
            context: context,
            builder: (ctx) => Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
                title: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.secondary, size: 28),
                    const SizedBox(width: 8),
                    Text('گزارش با موفقیت ثبت شد', style: AppTypography.headlineMd()),
                  ],
                ),
                content: Text(
                  'شناسه رهگیری گزارش شما: #${PersianUtils.toPersianDigits(state.submittedReportId ?? 42)}\nگزارش پس از اعتبارسنجی با هوش مصنوعی در فهرست قواعد کلاینت‌ها اعمال خواهد شد.',
                  style: AppTypography.bodyMd(),
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _senderController.clear();
                      _reasonController.clear();
                      context.read<ReportBloc>().add(const ResetReportFormEvent());
                    },
                    child: const Text('متوجه شدم'),
                  ),
                ],
              ),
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
              // 1. Info Banner with Shield
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceMd),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedLg,
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user,
                        color: AppColors.onSecondaryContainer,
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
                                'شفاف‌سازی نظارتی پیام‌بان',
                                style: AppTypography.headlineSm(color: AppColors.onSurface),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.secondary,
                                size: 16,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'توجه: ثبت گزارش توسط شما به معنای مسدودسازی آنی عمومی نیست؛ بلکه پس از تحلیل رفتاری هوش مصنوعی و رسیدن به آستانه خطر، به فهرست سیاه مشترک افزوده می‌شود.',
                            style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 2. Sender Number Field Card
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
                            const Icon(Icons.call, size: 18, color: AppColors.secondary),
                            const SizedBox(width: 6),
                            Text(
                              'شماره یا سرشماره فرستنده',
                              style: AppTypography.labelLg(color: AppColors.onSurface),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.secondaryContainer.withValues(alpha: 0.4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                          onPressed: () {
                            const sample = '09904128841';
                            _senderController.text = sample;
                            context.read<ReportBloc>().add(const UpdateReportSenderEvent(sample));
                          },
                          icon: const Icon(Icons.content_paste, size: 14, color: AppColors.secondary),
                          label: Text(
                            'درج نمونه',
                            style: AppTypography.labelSm(color: AppColors.secondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _senderController,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.phone,
                      onChanged: (val) {
                        context.read<ReportBloc>().add(UpdateReportSenderEvent(val));
                      },
                      decoration: InputDecoration(
                        hintText: '09904128841 یا 5000...',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          child: Text(
                            'IR +98',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        suffixIcon: const Icon(Icons.phone_android, color: AppColors.outline),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, size: 14, color: AppColors.outline),
                        const SizedBox(width: 4),
                        Text(
                          'سرشماره‌های خدماتی، همراه (۰۹...) یا تجاری (۱۰۰۰، ۲۰۰۰، ۵۰۰۰).',
                          style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 3. Category Selection Radio Cards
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
                            const Icon(Icons.category_outlined, size: 18, color: AppColors.secondary),
                            const SizedBox(width: 6),
                            Text(
                              'دسته‌بندی نوع تخلف',
                              style: AppTypography.labelLg(color: AppColors.onSurface),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            'انتخاب الزامی',
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    ...ViolationCategory.values.map((cat) {
                      final isSelected = state.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
                        child: InkWell(
                          onTap: () {
                            context.read<ReportBloc>().add(UpdateReportCategoryEvent(cat));
                          },
                          borderRadius: AppDimensions.roundedDefault,
                          child: Container(
                            padding: const EdgeInsets.all(AppDimensions.spaceSm + 2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.surfaceContainer
                                  : AppColors.surfaceContainerLow,
                              borderRadius: AppDimensions.roundedDefault,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.secondary
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? AppColors.secondary
                                        : AppColors.surfaceContainerLowest,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.secondary
                                          : AppColors.outlineVariant,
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
                                      Text(
                                        cat.titleFa,
                                        style: AppTypography.labelLg(color: AppColors.onSurface),
                                      ),
                                      Text(
                                        cat.subtitleFa,
                                        style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMd),

              // 4. Reason Textarea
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
                    Text(
                      'متن نمونه پیامک یا توضیحات تکمیلی (اختیاری)',
                      style: AppTypography.labelLg(color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reasonController,
                      maxLines: 3,
                      onChanged: (val) {
                        context.read<ReportBloc>().add(UpdateReportReasonEvent(val));
                      },
                      decoration: const InputDecoration(
                        hintText: 'متن پیامک ارسالی یا لینک مشکوک دریافتی را اینجا قرار دهید...',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // 5. Submit Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
                ),
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        context.read<ReportBloc>().add(const SubmitReportEvent());
                      },
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, size: 20),
                label: Text(
                  state.isSubmitting ? 'در حال ارسال گزارش...' : 'ثبت و ارسال گزارش امنیتی',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
