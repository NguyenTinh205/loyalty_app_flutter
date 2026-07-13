import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/api_error_handler.dart';
import '../../domain/repositories/booking_repository.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepository bookingRepository;

  BookingCubit({required this.bookingRepository}) : super(BookingInitial());

  Future<void> createReservation({
    required int branchId,
    required String reservationTime,
    required int guestCount,
    String? note,
  }) async {
    emit(BookingLoading());
    try {
      final data = await bookingRepository.createReservation(
        branchId: branchId,
        reservationTime: reservationTime,
        guestCount: guestCount,
        note: note,
      );
      emit(BookingSuccess(reservationData: data));
    } catch (e) {
      emit(BookingFailure(errorMessage: ApiErrorHandler.getErrorMessage(e)));
    }
  }

  void reset() {
    emit(BookingInitial());
  }
}
