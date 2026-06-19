import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/loyalty/domain/entities/voucher.dart';
import '../../../../features/loyalty/domain/repositories/loyalty_repository.dart';

// Events
abstract class RewardsEvent extends Equatable {
  const RewardsEvent();
  @override
  List<Object> get props => [];
}

class FetchRewardsData extends RewardsEvent {}

// States
abstract class RewardsState extends Equatable {
  const RewardsState();
  @override
  List<Object?> get props => [];
}

class RewardsInitial extends RewardsState {}
class RewardsLoading extends RewardsState {}
class RewardsLoaded extends RewardsState {
  final List<Voucher> vouchers;
  const RewardsLoaded(this.vouchers);
  @override
  List<Object?> get props => [vouchers];
}
class RewardsError extends RewardsState {
  final String message;
  const RewardsError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class RewardsBloc extends Bloc<RewardsEvent, RewardsState> {
  final LoyaltyRepository repository;

  RewardsBloc(this.repository) : super(RewardsInitial()) {
    on<FetchRewardsData>((event, emit) async {
      emit(RewardsLoading());
      try {
        final vouchers = await repository.getAvailableVouchers();
        emit(RewardsLoaded(vouchers));
      } catch (e) {
        emit(RewardsError(e.toString()));
      }
    });
  }
}
