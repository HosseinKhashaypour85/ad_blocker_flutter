import 'package:equatable/equatable.dart';

abstract class ShieldEvent extends Equatable {
  const ShieldEvent();

  @override
  List<Object?> get props => [];
}

class LoadShieldStatusEvent extends ShieldEvent {
  const LoadShieldStatusEvent();
}

class ToggleShieldEvent extends ShieldEvent {
  final bool? explicitValue;

  const ToggleShieldEvent([this.explicitValue]);

  @override
  List<Object?> get props => [explicitValue];
}

class CheckServerHealthEvent extends ShieldEvent {
  const CheckServerHealthEvent();
}
