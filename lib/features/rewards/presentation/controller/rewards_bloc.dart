import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/loyalty/domain/entities/voucher.dart';
import '../../../../features/loyalty/domain/entities/member.dart';
import '../../../../features/loyalty/domain/entities/redeem_result.dart';
import '../../../../features/loyalty/domain/entities/member_voucher.dart';
import '../../../../features/loyalty/domain/repositories/loyalty_repository.dart';

// Events
abstract class RewardsEvent extends Equatable {
  const RewardsEvent();
  @override
  List<Object> get props => [];
}

class FetchRewardsData extends RewardsEvent {}

class RedeemVoucherRequested extends RewardsEvent {
  final int voucherId;
  const RedeemVoucherRequested(this.voucherId);
  @override
  List<Object> get props => [voucherId];
}

class FetchMyVouchers extends RewardsEvent {
  final String status;
  const FetchMyVouchers(this.status);
  @override
  List<Object> get props => [status];
}

// Enums for Unified State
enum RewardsStatus { initial, loading, loaded, error }
enum MyVouchersStatus { initial, loading, loaded, error }
enum RedeemStatus { initial, inProgress, success, failure }

// Unified State
class RewardsState extends Equatable {
  final RewardsStatus rewardsStatus;
  final List<Voucher> vouchers;
  final int currentPoints;
  final String? rewardsErrorMessage;

  final MyVouchersStatus myVouchersStatus;
  final List<MemberVoucher> myVouchers;
  final String currentVoucherFilter;
  final String? myVouchersErrorMessage;

  final RedeemStatus redeemStatus;
  final RedeemResult? redeemResult;
  final String? redeemErrorMessage;

  const RewardsState({
    this.rewardsStatus = RewardsStatus.initial,
    this.vouchers = const [],
    this.currentPoints = 0,
    this.rewardsErrorMessage,
    this.myVouchersStatus = MyVouchersStatus.initial,
    this.myVouchers = const [],
    this.currentVoucherFilter = 'AVAILABLE',
    this.myVouchersErrorMessage,
    this.redeemStatus = RedeemStatus.initial,
    this.redeemResult,
    this.redeemErrorMessage,
  });

  RewardsState copyWith({
    RewardsStatus? rewardsStatus,
    List<Voucher>? vouchers,
    int? currentPoints,
    String? rewardsErrorMessage,
    MyVouchersStatus? myVouchersStatus,
    List<MemberVoucher>? myVouchers,
    String? currentVoucherFilter,
    String? myVouchersErrorMessage,
    RedeemStatus? redeemStatus,
    RedeemResult? redeemResult,
    String? redeemErrorMessage,
  }) {
    return RewardsState(
      rewardsStatus: rewardsStatus ?? this.rewardsStatus,
      vouchers: vouchers ?? this.vouchers,
      currentPoints: currentPoints ?? this.currentPoints,
      rewardsErrorMessage: rewardsErrorMessage ?? this.rewardsErrorMessage,
      myVouchersStatus: myVouchersStatus ?? this.myVouchersStatus,
      myVouchers: myVouchers ?? this.myVouchers,
      currentVoucherFilter: currentVoucherFilter ?? this.currentVoucherFilter,
      myVouchersErrorMessage: myVouchersErrorMessage ?? this.myVouchersErrorMessage,
      redeemStatus: redeemStatus ?? this.redeemStatus,
      redeemResult: redeemResult ?? this.redeemResult,
      redeemErrorMessage: redeemErrorMessage ?? this.redeemErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
        rewardsStatus,
        vouchers,
        currentPoints,
        rewardsErrorMessage,
        myVouchersStatus,
        myVouchers,
        currentVoucherFilter,
        myVouchersErrorMessage,
        redeemStatus,
        redeemResult,
        redeemErrorMessage,
      ];
}

// Bloc
class RewardsBloc extends Bloc<RewardsEvent, RewardsState> {
  final LoyaltyRepository repository;

  RewardsBloc(this.repository) : super(const RewardsState()) {
    on<FetchRewardsData>((event, emit) async {
      emit(state.copyWith(rewardsStatus: RewardsStatus.loading));
      try {
        final vouchersFuture = repository.getRedeemableVouchers();
        final profileFuture = repository.getMemberProfile();
        
        final results = await Future.wait([vouchersFuture, profileFuture]);
        final vouchers = results[0] as List<Voucher>;
        final member = results[1] as Member;
        
        final points = member.progress?.current ?? member.currentPoints;
        emit(state.copyWith(
          rewardsStatus: RewardsStatus.loaded,
          vouchers: vouchers,
          currentPoints: points,
        ));
      } catch (e) {
        emit(state.copyWith(
          rewardsStatus: RewardsStatus.error,
          rewardsErrorMessage: e.toString(),
        ));
      }
    });

    on<RedeemVoucherRequested>((event, emit) async {
      emit(state.copyWith(
        redeemStatus: RedeemStatus.inProgress,
        redeemResult: null,
        redeemErrorMessage: null,
      ));
      try {
        final result = await repository.redeemVoucher(event.voucherId);
        emit(state.copyWith(
          redeemStatus: RedeemStatus.success,
          redeemResult: result,
        ));
      } catch (e) {
        emit(state.copyWith(
          redeemStatus: RedeemStatus.failure,
          redeemErrorMessage: e.toString(),
        ));
      }
    });

    on<FetchMyVouchers>((event, emit) async {
      emit(state.copyWith(
        myVouchersStatus: MyVouchersStatus.loading,
        currentVoucherFilter: event.status,
      ));
      try {
        final myVouchers = await repository.getMyVouchers(status: event.status);
        emit(state.copyWith(
          myVouchersStatus: MyVouchersStatus.loaded,
          myVouchers: myVouchers,
        ));
      } catch (e) {
        emit(state.copyWith(
          myVouchersStatus: MyVouchersStatus.error,
          myVouchersErrorMessage: e.toString(),
        ));
      }
    });
  }
}

