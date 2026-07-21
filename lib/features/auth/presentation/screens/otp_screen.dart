import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:alt_sms_autofill/alt_sms_autofill.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../controller/auth_bloc.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with CodeAutoFill {
  final _otpController = TextEditingController();
  Timer? _timer;
  int _secondsRemaining = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    listenForCode(); // sms_autofill
    _initAltSmsListener(); // alt_sms_autofill
  }

  Future<void> _initAltSmsListener() async {
    String? comingSms;
    try {
      comingSms = await AltSmsAutofill().listenForSms;
      if (comingSms != null && mounted) {
        final regExp = RegExp(r'\d{6}');
        final match = regExp.firstMatch(comingSms);
        if (match != null) {
          final otpCode = match.group(0);
          if (otpCode != null) {
            setState(() {
              _otpController.text = otpCode;
            });
            context.read<AuthBloc>().add(
                  VerifyOtpRequested(widget.phone, otpCode),
                );
          }
        }
      }
    } on PlatformException {
      // Handle exception if needed
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        _timer?.cancel();
      }
    });
  }

  @override
  void codeUpdated() {
    if (code != null) {
      setState(() {
        _otpController.text = code!;
      });
      if (code!.length == 6) {
        context.read<AuthBloc>().add(
              VerifyOtpRequested(widget.phone, code!),
            );
      }
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    cancel(); // sms_autofill cancel
    AltSmsAutofill().unregisterListener(); // alt_sms_autofill unregister
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<AuthBloc>(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.isAuthenticated) {
            context.go('/home');
          } else if (state.needsRegistration) {
            context.push('/register', extra: state.registrationToken);
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: AppTextStyles.bodyM.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                duration: const Duration(seconds: 4),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
              onPressed: () {
                context.read<AuthBloc>().add(ClearOtpState());
                context.pop();
              },
            ),
            centerTitle: true,
          ),
          body: PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                context.read<AuthBloc>().add(ClearOtpState());
              }
            },
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      'Nhập mã xác thực',
                      style: AppTextStyles.h1.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mã OTP đã được gửi đến số ${widget.phone}',
                      style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 12,
                      ),
                      decoration: InputDecoration(
                        hintText: '000000',
                        hintStyle: AppTextStyles.h1.copyWith(
                          color: AppColors.grey300,
                          letterSpacing: 12,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.grey200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.grey200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
                        ),
                      ),
                      maxLength: 6,
                    ),
                    const SizedBox(height: 32),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    if (_otpController.text.length == 6) {
                                      context.read<AuthBloc>().add(
                                            VerifyOtpRequested(widget.phone, _otpController.text),
                                          );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold.withOpacity(0.08),
                              foregroundColor: AppColors.gold,
                              elevation: 0,
                              side: const BorderSide(color: AppColors.gold, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: state.isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(
                                        AppColors.gold,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'XÁC NHẬN',
                                    style: AppTextStyles.button.copyWith(
                                      fontSize: 16,
                                      color: AppColors.gold,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: TextButton(
                        onPressed: _canResend
                            ? () {
                                context.read<AuthBloc>().add(SendOtpRequested(widget.phone));
                                setState(() {
                                  _secondsRemaining = 60;
                                  _canResend = false;
                                });
                                _startTimer();
                              }
                            : null,
                        child: Text(
                          _canResend ? 'Gửi lại mã' : 'Gửi lại mã (${_secondsRemaining}s)',
                          style: AppTextStyles.bodyM.copyWith(
                            color: _canResend ? AppColors.gold : AppColors.grey400,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
