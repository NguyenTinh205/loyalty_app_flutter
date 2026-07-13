import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:loyalty_app/core/di/injection.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/features/loyalty/domain/entities/member.dart';
import '../controller/booking_cubit.dart';
import '../controller/booking_state.dart';
import 'package:loyalty_app/features/profile/presentation/controller/profile_bloc.dart';
import '../widgets/booking_data.dart';
import '../widgets/step_time_selection.dart';
import '../widgets/step_confirmation.dart';
import '../widgets/step_success.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _currentStep = 0;
  late BookingData _bookingData;

  @override
  void initState() {
    super.initState();
    // Initialize booking data with default values
    _bookingData = BookingData(
      branch: null,
      date: DateTime.now(),
      timeSlot: '11:30',
      isEvening: false,
      adultCount: 4,
      childCount: 0,
      selectedArea: null,
      specialRequests: '',
      contactName: 'Nguyễn Văn A',
      contactPhone: '0901234567',
      contactEmail: 'a.nguyen@example.com',
    );
  }

  void _onDataChanged(BookingData newData) {
    setState(() {
      _bookingData = newData;
    });
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void _goHome() {
    context.go('/home');
  }

  Widget _buildStepBody(BuildContext context) {
    switch (_currentStep) {
      case 0:
        return StepTimeSelection(
          bookingData: _bookingData,
          onDataChanged: _onDataChanged,
          onNext: _nextStep,
        );
      case 1:
        return StepConfirmation(
          bookingData: _bookingData,
          onDataChanged: _onDataChanged,
          onConfirm: () {
            if (_bookingData.branch == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vui lòng chọn chi nhánh trước')),
              );
              return;
            }
            final dateStr = DateFormat('yyyy-MM-dd').format(_bookingData.date);
            final reservationTime = '${dateStr}T${_bookingData.timeSlot}:00.000Z';
            
            final noteParts = <String>[];
            noteParts.add('Người lớn: ${_bookingData.adultCount}, Trẻ em: ${_bookingData.childCount}');
            if (_bookingData.specialRequests.trim().isNotEmpty) {
              noteParts.add('Yêu cầu đặc biệt: ${_bookingData.specialRequests.trim()}');
            }

            context.read<BookingCubit>().createReservation(
              branchId: _bookingData.branch!.id,
              reservationTime: reservationTime,
              guestCount: _bookingData.adultCount + _bookingData.childCount,
              note: noteParts.join(' | '),
            );
          },
        );
      case 2:
        return StepSuccess(
          bookingData: _bookingData,
          onGoHome: _goHome,
        );
      default:
        return const SizedBox();
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Đặt bàn';
      case 1:
        return 'Xác nhận đặt bàn';
      case 2:
        return 'Epicurean Reserve';
      default:
        return 'Đặt bàn';
    }
  }

  Widget _buildStepIndicator() {
    if (_currentStep == 2) return const SizedBox.shrink(); // Hide stepper on success screen
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Bước ${_currentStep + 1} / 2',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(2, (index) {
            final isActive = index <= _currentStep;
            return Container(
              width: 14,
              height: 3,
              margin: const EdgeInsets.only(left: 3),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF1A1A1A) : const Color(0xFFC4C7C7),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final showCustomAppBar = _currentStep == 2;

    return MultiBlocProvider(
      providers: [
        BlocProvider<BookingCubit>(
          create: (context) => sl<BookingCubit>(),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) => sl<ProfileBloc>()..add(FetchProfileData()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<BookingCubit, BookingState>(
            listener: (context, state) {
              if (state is BookingSuccess) {
                _nextStep();
              } else if (state is BookingFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          BlocListener<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is ProfileLoaded) {
                final member = state.member;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _bookingData = _bookingData.copyWith(
                        contactName: member.fullName ?? '',
                        contactPhone: member.phoneNumber,
                        contactEmail: member.email ?? '',
                      );
                    });
                  }
                });
              }
            },
          ),
        ],
        child: BlocBuilder<BookingCubit, BookingState>(
          builder: (context, state) {
            final isLoading = state is BookingLoading;
            return Stack(
              children: [
                Scaffold(
                  backgroundColor: AppColors.background,
                  appBar: AppBar(
                    backgroundColor: AppColors.background,
                    elevation: 0,
                    leading: _currentStep == 2
                        ? const SizedBox.shrink() // No leading button on success screen
                        : IconButton(
                            icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
                            onPressed: _currentStep == 0 ? _goHome : _prevStep,
                          ),
                    title: Text(
                      _getStepTitle(),
                      style: TextStyle(
                        color: const Color(0xFF1A1A1A),
                        fontWeight: FontWeight.bold,
                        fontSize: showCustomAppBar ? 18 : 20,
                        letterSpacing: showCustomAppBar ? 1.0 : 0.0,
                      ),
                    ),
                    centerTitle: !showCustomAppBar,
                    actions: [
                      if (_currentStep == 2)
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF1A1A1A)),
                          onPressed: _goHome,
                        )
                      else ...[
                        IconButton(
                          icon: const Icon(Icons.history_rounded, color: Color(0xFF1A1A1A)),
                          tooltip: 'Lịch sử đặt bàn',
                          onPressed: () => context.push('/booking-history'),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: _buildStepIndicator(),
                        ),
                      ],
                    ],
                  ),
                  body: _buildStepBody(context),
                ),
                if (isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

