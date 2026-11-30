import 'package:equatable/equatable.dart';
import '../../../core/config/app_constants.dart';
import '../../../data/models/sender_item.dart';

class BlocklistState extends Equatable {
  final List<SenderItem> allSenders;
  final List<SenderItem> filteredSenders;
  final SenderType selectedType;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;
  final String? toastMessage;

  const BlocklistState({
    this.allSenders = const [],
    this.filteredSenders = const [],
    this.selectedType = SenderType.all,
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage,
    this.toastMessage,
  });

  // Computed counts for filter chips
  int get countAll => allSenders.length;

  int get countPersonal => allSenders
      .where((s) =>
          s.address.startsWith('09') ||
          s.address.startsWith('+989') ||
          s.address.startsWith('9'))
      .length;

  int get countCommercial => allSenders
      .where((s) => RegExp(r'^(1000|2000|3000|5000|021|9000)').hasMatch(s.address))
      .length;

  int get countText => allSenders
      .where((s) => !RegExp(r'^\d+$').hasMatch(s.address.replaceAll(' ', '')))
      .length;

  BlocklistState copyWith({
    List<SenderItem>? allSenders,
    List<SenderItem>? filteredSenders,
    SenderType? selectedType,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
    String? toastMessage,
    bool clearToast = false,
  }) {
    return BlocklistState(
      allSenders: allSenders ?? this.allSenders,
      filteredSenders: filteredSenders ?? this.filteredSenders,
      selectedType: selectedType ?? this.selectedType,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
    );
  }

  @override
  List<Object?> get props => [
        allSenders,
        filteredSenders,
        selectedType,
        searchQuery,
        isLoading,
        errorMessage,
        toastMessage,
      ];
}
