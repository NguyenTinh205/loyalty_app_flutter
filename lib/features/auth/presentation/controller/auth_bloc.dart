import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/biometric_helper.dart';
import '../../../../core/utils/shared_prefs_helper.dart';
import '../../../../core/storage/token_storage.dart';

import '../../domain/repositories/auth_repository.dart';
import 'package:loyalty_app/core/error/api_error_handler.dart';
// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class CheckBiometricStatus extends AuthEvent {}

class ToggleBiometric extends AuthEvent {
  final bool enabled;
  const ToggleBiometric(this.enabled);
  @override
  List<Object?> get props => [enabled];
}


class SendOtpRequested extends AuthEvent {
  final String phone;
  const SendOtpRequested(this.phone);
  @override
  List<Object?> get props => [phone];
}

class VerifyOtpRequested extends AuthEvent {
  final String phone;
  final String code;
  const VerifyOtpRequested(this.phone, this.code);
  @override
  List<Object?> get props => [phone, code];
}

class CompleteRegistrationRequested extends AuthEvent {
  final String fullName;
  final String email;
  final String dob;
  final String registrationToken;
  const CompleteRegistrationRequested({
    required this.fullName,
    required this.email,
    required this.dob,
    required this.registrationToken,
  });
  @override
  List<Object?> get props => [fullName, email, dob, registrationToken];
}

class BiometricLoginRequested extends AuthEvent {}

class GoogleLoginRequested extends AuthEvent {}

class LogoutRequested extends AuthEvent {}

class SessionExpired extends AuthEvent {}

class ClearOtpState extends AuthEvent {}

// States
class AuthState extends Equatable {
  final bool isLoading;
  final bool isAuthenticated;
  final bool isOtpSent;
  final bool needsRegistration;
  final String? registrationToken;
  final bool isBiometricEnabled;
  final bool isBiometricAvailable;
  final String? errorMessage;
  final String? successMessage;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.isOtpSent = false,
    this.needsRegistration = false,
    this.registrationToken,
    this.isBiometricEnabled = false,
    this.isBiometricAvailable = false,
    this.errorMessage,
    this.successMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? isOtpSent,
    bool? needsRegistration,
    String? registrationToken,
    bool? isBiometricEnabled,
    bool? isBiometricAvailable,
    String? errorMessage,
    String? successMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      needsRegistration: needsRegistration ?? this.needsRegistration,
      registrationToken: registrationToken ?? this.registrationToken,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isAuthenticated,
        isOtpSent,
        needsRegistration,
        registrationToken,
        isBiometricEnabled,
        isBiometricAvailable,
        errorMessage,
        successMessage,
      ];
}
// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SharedPrefsHelper sharedPrefs;
  final BiometricHelper biometricHelper;
  final AuthRepository authRepository;
  final TokenStorage tokenStorage;

  AuthBloc(this.sharedPrefs, this.biometricHelper, this.authRepository, this.tokenStorage)
      : super(const AuthState()) {
    on<CheckAuthStatus>((event, emit) async {
      final token = await tokenStorage.getAccessToken();
      final hasToken = token != null && token.isNotEmpty;
      emit(state.copyWith(isAuthenticated: hasToken));
      if (hasToken) {
        try {
          await authRepository.registerDevice();
        } catch (_) {}
      }
    });

    // kiem tra sinh trac hoc
    on<CheckBiometricStatus>((event, emit) async {
      try {
        final isAvailable = await biometricHelper.isBiometricAvailable();
        final isEnabled = sharedPrefs.isBiometricEnabled();
        emit(state.copyWith(
          isBiometricAvailable: isAvailable,
          isBiometricEnabled: isEnabled,
        ));
      } catch (e) {
        emit(state.copyWith(
          isBiometricAvailable: false,
          isBiometricEnabled: false,
        ));
      }
    });

    on<ToggleBiometric>((event, emit) async {
      await sharedPrefs.setBiometricEnabled(event.enabled);
      emit(state.copyWith(isBiometricEnabled: event.enabled));
    });
  // yeu cau gui ma otp
    on<SendOtpRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
      try {
        await authRepository.sendOtp(event.phone);
        emit(state.copyWith(isLoading: false, isOtpSent: true, successMessage: 'Mã OTP đã được gửi thành công!'));
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.getErrorMessage(e), 
        ));
      }
    });
  // xac thuc ma otp
    on<VerifyOtpRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
      try {
        final result = await authRepository.verifyOtp(event.phone, event.code);
        if (result.isRegistered) {
          emit(state.copyWith(isLoading: false, isAuthenticated: true));
          try {
            await authRepository.registerDevice();
          } catch (_) {}
        } else {
          emit(state.copyWith(
            isLoading: false,
            needsRegistration: true,
            registrationToken: result.registrationToken,
          ));
        }
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.getErrorMessage(e), 
        ));
      }
    });
// hoan tat thong tin tvien moi
    on<CompleteRegistrationRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
      try {
        await authRepository.completeRegistration(
          fullName: event.fullName,
          email: event.email,
          dob: event.dob,
          registrationToken: event.registrationToken,
        );
        emit(state.copyWith(isLoading: false, isAuthenticated: true));
        try {
          await authRepository.registerDevice();
        } catch (_) {}
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.getErrorMessage(e), 
        ));
      }
    });

    on<BiometricLoginRequested>((event, emit) async {
      if (!state.isBiometricEnabled) return;

      final success = await biometricHelper.authenticate();
      if (success) {
        emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
        final token = await tokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          emit(state.copyWith(isLoading: false, isAuthenticated: true));
        } else {
          emit(state.copyWith(isLoading: false, errorMessage: 'Phiên làm việc hết hạn. Vui lòng đăng nhập lại bằng mã OTP.'));
        }
      } else {
        emit(state.copyWith(errorMessage: 'Xác thực sinh trắc học thất bại'));
      }
    });
    // dang xuat
    on<GoogleLoginRequested>((event, emit) async {
      emit(state.copyWith(errorMessage: 'Tính năng đăng nhập Google đang được phát triển'));
    });

    on<LogoutRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
      try {
        await authRepository.logout();
        emit(const AuthState(isAuthenticated: false));
        add(CheckBiometricStatus());
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.getErrorMessage(e), 
        ));
      }
    });

    on<SessionExpired>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
      try {
        await authRepository.logout();
      } catch (_) {}
      emit(const AuthState(
        isAuthenticated: false,
        errorMessage: 'Phiên làm việc đã hết hạn. Vui lòng đăng nhập lại.',
      ));
      add(CheckBiometricStatus());
    });

    on<ClearOtpState>((event, emit) {
      emit(state.copyWith(isOtpSent: false, errorMessage: null, successMessage: null));
    });
  }
}