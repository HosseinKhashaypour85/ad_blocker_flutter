import 'package:equatable/equatable.dart';
import '../../../core/config/app_constants.dart';

abstract class BlocklistEvent extends Equatable {
  const BlocklistEvent();

  @override
  List<Object?> get props => [];
}

class LoadBlocklistEvent extends BlocklistEvent {
  const LoadBlocklistEvent();
}

class SearchBlocklistEvent extends BlocklistEvent {
  final String query;

  const SearchBlocklistEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterBlocklistByTypeEvent extends BlocklistEvent {
  final SenderType type;

  const FilterBlocklistByTypeEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class AddSenderToBlocklistEvent extends BlocklistEvent {
  final String sender;
  final String? reason;

  const AddSenderToBlocklistEvent({required this.sender, this.reason});

  @override
  List<Object?> get props => [sender, reason];
}

class AddSmsSendersToBlocklistEvent extends BlocklistEvent {
  final List<String> senders;

  const AddSmsSendersToBlocklistEvent(this.senders);

  @override
  List<Object?> get props => [senders];
}

class RemoveSenderFromBlocklistEvent extends BlocklistEvent {
  final String sender;

  const RemoveSenderFromBlocklistEvent(this.sender);

  @override
  List<Object?> get props => [sender];
}

class DismissToastEvent extends BlocklistEvent {
  const DismissToastEvent();
}
