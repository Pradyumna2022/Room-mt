import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/business_type.dart';
import '../../data/repositories/business_repository.dart';

// Events
abstract class BusinessEvent extends Equatable {
  const BusinessEvent();

  @override
  List<Object?> get props => [];
}

class LoadBusinessTypeEvent extends BusinessEvent {}

class SelectBusinessTypeEvent extends BusinessEvent {
  final BusinessType type;

  const SelectBusinessTypeEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class OpenBusinessSwitcherEvent extends BusinessEvent {}

class CancelBusinessSwitchEvent extends BusinessEvent {
  final BusinessType previousType;

  const CancelBusinessSwitchEvent(this.previousType);

  @override
  List<Object?> get props => [previousType];
}

// States
abstract class BusinessState extends Equatable {
  const BusinessState();

  @override
  List<Object?> get props => [];
}

class BusinessInitial extends BusinessState {}

class BusinessLoading extends BusinessState {}

class BusinessNotSelected extends BusinessState {
  final BusinessType? previousType;

  const BusinessNotSelected({this.previousType});

  @override
  List<Object?> get props => [previousType];
}

class BusinessSelected extends BusinessState {
  final BusinessType type;

  const BusinessSelected(this.type);

  @override
  List<Object?> get props => [type];
}

// Bloc
class BusinessBloc extends Bloc<BusinessEvent, BusinessState> {
  final BusinessRepository _repository;

  BusinessBloc({required BusinessRepository repository})
      : _repository = repository,
        super(BusinessInitial()) {
    on<LoadBusinessTypeEvent>(_onLoad);
    on<SelectBusinessTypeEvent>(_onSelect);
    on<OpenBusinessSwitcherEvent>(_onOpenSwitcher);
    on<CancelBusinessSwitchEvent>(
      (event, emit) => emit(BusinessSelected(event.previousType)),
    );
  }

  Future<void> _onLoad(
    LoadBusinessTypeEvent event,
    Emitter<BusinessState> emit,
  ) async {
    emit(BusinessLoading());
    final saved = await _repository.loadBusinessType();
    if (saved != null) {
      emit(BusinessSelected(saved));
    } else {
      emit(const BusinessNotSelected());
    }
  }

  Future<void> _onSelect(
    SelectBusinessTypeEvent event,
    Emitter<BusinessState> emit,
  ) async {
    emit(BusinessLoading());
    await _repository.saveBusinessType(event.type);
    emit(BusinessSelected(event.type));
  }

  void _onOpenSwitcher(
    OpenBusinessSwitcherEvent event,
    Emitter<BusinessState> emit,
  ) {
    final current = state;
    final previous = current is BusinessSelected ? current.type : null;
    emit(BusinessNotSelected(previousType: previous));
  }
}
