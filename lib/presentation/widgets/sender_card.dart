import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/persian_utils.dart';
import '../../data/models/sender_item.dart';

class SenderCard extends StatelessWidget {
  final SenderItem item;
  final VoidCallback onDelete;

  const SenderCard({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final senderType = PersianUtils.detectSenderType(item.address);
    final isPhishing = (item.reason ?? '').contains('فیشینگ') ||
        (item.reason ?? '').contains('کلاهبرداری');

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Icon Box
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPhishing
                      ? AppColors.errorContainer
                      : AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: Icon(
                  isPhishing ? Icons.phishing : Icons.block,
                  color: isPhishing
                      ? AppColors.onErrorContainer
                      : AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMd),

              // Sender Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          PersianUtils.formatSenderAddress(item.address),
                          textDirection: TextDirection.ltr,
                          style: AppTypography.headlineSm(color: AppColors.onSurface),
                        ),
                        const SizedBox(width: AppDimensions.spaceSm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            senderType,
                            style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.reason ?? 'فرستنده مسدود شده',
                      style: AppTypography.bodySm(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),

              // Delete / Unblock Action Button
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: AppColors.outline,
                tooltip: 'حذف از لیست مسدودها',
                onPressed: () {
                  _showConfirmDialog(context);
                },
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          const Divider(),
          const SizedBox(height: AppDimensions.spaceXs),

          // Bottom Metadata Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.security,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'مسدودسازی خودکار هوش مصنوعی',
                    style: AppTypography.labelSm(color: AppColors.secondary),
                  ),
                ],
              ),
              Text(
                'امروز',
                style: AppTypography.labelSm(color: AppColors.outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
          title: Text(
            'حذف از فهرست مسدودها',
            style: AppTypography.headlineMd(),
          ),
          content: Text(
            'آیا از رفع مسدودسازی شماره ${PersianUtils.formatSenderAddress(item.address)} اطمینان دارید؟',
            style: AppTypography.bodyMd(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.destructive,
                foregroundColor: Colors.white,
                minimumSize: const Size(100, 40),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                onDelete();
              },
              child: const Text('حذف و آزادسازی'),
            ),
          ],
        ),
      ),
    );
  }
}
