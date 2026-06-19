import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/booking_data.dart';
import '../widgets/step_time_selection.dart';
import '../widgets/step_seat_selection.dart';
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
      branch: mockBranches.first,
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
    if (_currentStep < 3) {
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

  Widget _buildStepBody() {
    switch (_currentStep) {
      case 0:
        return StepTimeSelection(
          bookingData: _bookingData,
          onDataChanged: _onDataChanged,
          onNext: _nextStep,
        );
      case 1:
        return StepSeatSelection(
          bookingData: _bookingData,
          onDataChanged: _onDataChanged,
          onNext: _nextStep,
        );
      case 2:
        return StepConfirmation(
          bookingData: _bookingData,
          onDataChanged: _onDataChanged,
          onConfirm: _nextStep,
        );
      case 3:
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
        return 'Chọn vị trí';
      case 2:
        return 'Xác nhận đặt bàn';
      case 3:
        return 'Epicurean Reserve';
      default:
        return 'Đặt bàn';
    }
  }

  Widget _buildStepIndicator() {
    if (_currentStep == 3) return const SizedBox.shrink(); // Hide stepper on success screen
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Bước ${_currentStep + 1} / 3',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final isActive = index <= _currentStep;
            return Container(
              width: 14,
              height: 3,
              margin: const EdgeInsets.only(left: 3),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF000000) : const Color(0xFFC4C7C7),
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
    final showCustomAppBar = _currentStep == 3;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF9F8),
        elevation: 0,
        leading: _currentStep == 3
            ? const SizedBox.shrink() // No leading button on success screen
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
                onPressed: _currentStep == 0 ? _goHome : _prevStep,
              ),
        title: Text(
          _getStepTitle(),
          style: TextStyle(
            color: const Color(0xFF000000),
            fontWeight: FontWeight.bold,
            fontSize: showCustomAppBar ? 18 : 20,
            letterSpacing: showCustomAppBar ? 1.0 : 0.0,
          ),
        ),
        centerTitle: !showCustomAppBar,
        actions: [
          if (_currentStep == 3)
            IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF000000)),
              onPressed: _goHome,
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: _buildStepIndicator(),
            ),
        ],
      ),
      body: _buildStepBody(),
    );
  }
}

