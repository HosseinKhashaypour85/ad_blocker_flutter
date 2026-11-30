import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_result.dart';
import '../../../data/repositories/adblocker_repository.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final AdBlockerRepository _repository;

  ReportBloc(this._repository) : super(const ReportState()) {
    on<UpdateReportSenderEvent>(_onUpdateSender);
    on<UpdateReportCategoryEvent>(_onUpdateCategory);
    on<UpdateReportReasonEvent>(_onUpdateReason);
    on<SubmitReportEvent>(_onSubmitReport);
    on<ResetReportFormEvent>(_onResetForm);
  }

  void _onUpdateSender(
    UpdateReportSenderEvent event,
    Emitter<ReportState> emit,
  ) {
    emit(state.copyWith(sender: event.sender, clearError: true));
  }

  void _onUpdateCategory(
    UpdateReportCategoryEvent event,
    Emitter<ReportState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  void _onUpdateReason(
    UpdateReportReasonEvent event,
    Emitter<ReportState> emit,
  ) {
    emit(state.copyWith(reason: event.reason));
  }

  Future<void> _onSubmitReport(
    SubmitReportEvent event,
    Emitter<ReportState> emit,
  ) async {
    if (!state.isValidSender) {
      emit(state.copyWith(
        errorMessage: 'لطفاً شماره یا شناسه فرستنده معتبر (حداکثر ۶۴ نویسه) وارد کنید.',
      ));
      return;
    }

    emit(state.copyWith(isSubmitting: true, clearError: true));

    final fullReason = state.reason.trim().isNotEmpty
        ? '[${state.selectedCategory.titleFa}] ${state.reason.trim()}'
        : state.selectedCategory.titleFa;

    final result = await _repository.reportSender(
      sender: state.sender.trim(),
      reason: fullReason,
    );

    switch (result) {
      case ApiSuccess(:final data):
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
          submittedReportId: data.id,
        ));
      case ApiError(:final message):
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: message,
        ));
    }
  }

  void _onResetForm(
    ResetReportFormEvent event,
    Emitter<ReportState> emit,
  ) {
    emit(const ReportState());
  }
}
