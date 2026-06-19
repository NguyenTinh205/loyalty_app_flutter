import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/loyalty/domain/entities/member.dart';
import '../../../../features/loyalty/domain/repositories/loyalty_repository.dart';
import '../../../../core/error/api_error_handler.dart';

// Events
abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object> get props => [];
}

class FetchHomeData extends HomeEvent {}

// States
abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final Member member;
  const HomeLoaded(this.member);
  @override
  List<Object?> get props => [member];
}
class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final LoyaltyRepository repository;

  HomeBloc(this.repository) : super(HomeInitial()) {
    on<FetchHomeData>((event, emit) async {
      emit(HomeLoading());
      try {
        final member = await repository.getMemberProfile();
        emit(HomeLoaded(member));
      } catch (e) {
        emit(HomeError(ApiErrorHandler.getErrorMessage(e)));
      }
    });
  }
}
