import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/loyalty/domain/entities/member.dart';
import '../../../../features/loyalty/domain/repositories/loyalty_repository.dart';
import 'package:loyalty_app/core/error/api_error_handler.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object> get props => [];
}

class FetchProfileData extends ProfileEvent {}

class UpdateProfileData extends ProfileEvent {
  final String fullName;
  final String email;
  final String dob;
  final String gender;

  const UpdateProfileData({
    required this.fullName,
    required this.email,
    required this.dob,
    required this.gender,
  });

  @override
  List<Object> get props => [fullName, email, dob, gender];
}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileUpdating extends ProfileState {}
class ProfileUpdateSuccess extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Member member;
  const ProfileLoaded(this.member);
  @override
  List<Object?> get props => [member];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final LoyaltyRepository repository;

  ProfileBloc(this.repository) : super(ProfileInitial()) {
    on<FetchProfileData>((event, emit) async {
      emit(ProfileLoading());
      try {
        final member = await repository.getMemberProfile();
        emit(ProfileLoaded(member));
      } catch (e) {
        emit(ProfileError(ApiErrorHandler.getErrorMessage(e)));
      }
    });

    on<UpdateProfileData>((event, emit) async {
      emit(ProfileUpdating());
      try {
        await repository.updateProfile(
          fullName: event.fullName,
          email: event.email,
          dob: event.dob,
          gender: event.gender,
        );
        emit(ProfileUpdateSuccess());
      } catch (e) {
        emit(ProfileError(ApiErrorHandler.getErrorMessage(e)));
      }
    });
  }
}

