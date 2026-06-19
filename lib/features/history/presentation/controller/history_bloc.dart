import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/loyalty/domain/entities/invoice.dart';
import '../../../../features/loyalty/domain/entities/point_transaction.dart';
import '../../../../features/loyalty/domain/repositories/loyalty_repository.dart';

// Events
abstract class HistoryEvent extends Equatable {
  const HistoryEvent();
  @override
  List<Object> get props => [];
}

class FetchHistoryData extends HistoryEvent {}

// States
abstract class HistoryState extends Equatable {
  const HistoryState();
  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}
class HistoryLoading extends HistoryState {}
class HistoryLoaded extends HistoryState {
  final List<PointTransaction> transactions;
  final List<Invoice> invoices;
  const HistoryLoaded(this.transactions, this.invoices);
  @override
  List<Object?> get props => [transactions, invoices];
}
class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final LoyaltyRepository repository;

  HistoryBloc(this.repository) : super(HistoryInitial()) {
    on<FetchHistoryData>((event, emit) async {
      emit(HistoryLoading());
      try {
        final results = await Future.wait([
          repository.getPointHistory(),
          repository.getInvoiceHistory(),
        ]);
        emit(HistoryLoaded(
          results[0] as List<PointTransaction>,
          results[1] as List<Invoice>,
        ));
      } catch (e) {
        emit(HistoryError(e.toString()));
      }
    });
  }
}
