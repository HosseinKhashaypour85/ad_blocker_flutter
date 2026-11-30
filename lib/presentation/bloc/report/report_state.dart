import 'package:equatable/equatable.dart';
import '../../../core/config/app_constants.dart';

class ReportState extends Equatable {
  final String sender;
  final ViolationCategory selectedCategory;
  final String reason;
  final bool isSubmitting;
  final bool isSuccess;
  final int? submittedReportId;
  final String? errorMessage;

  const ReportState({
    this.sender = '',
    this.selectedCategory = ViolationCategory.phishing,
    this.reason = '',
    this.isSubmitting = false,
    this.isSuccess = false,
    this.submittedReportId,
    this.errorMessage,
  });

  bool get isValidSender => sender.trim().isNotEmpty && sender.trim().length <= 64;

  ReportState copyWith({
    String? sender,
    ViolationCategory? selectedCategory,
    String? reason,
    bool? isSubmitting,
    bool? isSuccess,
    int? submittedReportId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportState(
      sender: sender ?? this.sender,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      reason: reason ?? this.reason,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSuccess: isSuccess ?? this.isSuccess,
      submittedReportId: submittedReportId ?? this.submittedReportId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        sender,
        selectedCategory,
        reason,
        isSubmitting,
        isSuccess,
        submittedReportId,
        errorMessage,
      ];
}
