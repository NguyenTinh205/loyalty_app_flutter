import 'package:equatable/equatable.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingSuccess extends BookingState {
  final Map<String, dynamic> reservationData;

  const BookingSuccess({required this.reservationData});

  @override
  List<Object?> get props => [reservationData];
}

class BookingFailure extends BookingState {
  final String errorMessage;

  const BookingFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
