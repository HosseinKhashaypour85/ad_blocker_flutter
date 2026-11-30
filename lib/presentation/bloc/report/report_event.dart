import 'package:equatable/equatable.dart';
import '../../../core/config/app_constants.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class UpdateReportSenderEvent extends ReportEvent {
  final String sender;

  const UpdateReportSenderEvent(this.sender);

  @override
  List<Object?> get props => [sender];
}

class UpdateReportCategoryEvent extends ReportEvent {
  final ViolationCategory category;

  const UpdateReportCategoryEvent(this.category);

  @override
  List<Object?> get props => [category];
}

class UpdateReportReasonEvent extends ReportEvent {
  final String reason;

  const UpdateReportReasonEvent(this.reason);

  @override
  List<Object?> get props => [reason];
}

class SubmitReportEvent extends ReportEvent {
  const SubmitReportEvent();
}

class ResetReportFormEvent extends ReportEvent {
  const ResetReportFormEvent();
}
