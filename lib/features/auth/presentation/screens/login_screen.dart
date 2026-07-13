import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../controller/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController(text: '+84816178749');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<AuthBloc>()..add(CheckBiometricStatus()),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.isAuthenticated) {
            context.go('/home');
          } else if (state.isOtpSent) {
            context.push('/otp', extra: _phoneController.text);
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
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Text(
                    'TiVi Buffet',
                    style: AppTextStyles.h1.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Đăng nhập hoặc Đăng ký',
                    style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bắt đầu hành trình ẩm thực của bạn ngay hôm nay.',
                    style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 32),

                  Text(
                    'Số điện thoại',
                    style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                   TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: AppTextStyles.bodyM,
                    decoration: InputDecoration(
                      hintText: 'Nhập số điện thoại (VD: +84...)',
                      hintStyle: AppTextStyles.bodyM.copyWith(color: AppColors.grey400),
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: AppColors.gold,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.grey200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.grey200,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.gold,
                          width: 1.5,
                        ),
                      ),
                    ),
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
                                  String phone = _phoneController.text.trim();
                                  if (phone.isNotEmpty) {
                                    if (phone.startsWith('0')) {
                                      phone = '+84${phone.substring(1)}';
                                      _phoneController.text = phone;
                                    } else if (phone.startsWith('84') && !phone.startsWith('+')) {
                                      phone = '+$phone';
                                      _phoneController.text = phone;
                                    } else if (!phone.startsWith('+')) {
                                      phone = '+84$phone';
                                      _phoneController.text = phone;
                                    }
                                    context.read<AuthBloc>().add(
                                      SendOtpRequested(phone),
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
                                  'TIẾP TỤC',
                                  style: AppTextStyles.button.copyWith(fontSize: 16, color: AppColors.gold),
                                ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      if (state.isBiometricAvailable &&
                          state.isBiometricEnabled) {
                        return Center(
                          child: Column(
                            children: [
                              Text(
                                'Đăng nhập nhanh',
                                style: AppTextStyles.bodyS.copyWith(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              IconButton(
                                onPressed: () {
                                  context.read<AuthBloc>().add(
                                    BiometricLoginRequested(),
                                  );
                                },
                                icon: const Icon(
                                  Icons.fingerprint,
                                  size: 60,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton.icon(
                        icon: const Icon(
                          Icons.developer_mode,
                          color: Colors.grey,
                        ),
                        label: const Text(
                          'Xem thông tin thiết bị & FCM',
                          style: TextStyle(color: Colors.grey),
                        ),
                        onPressed: () async {
                          final info = await NotificationService()
                              .getDeviceAndNotificationInfo();
                          if (!context.mounted) return;
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text('Thông tin Thiết bị & FCM'),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: info.entries.map((e) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              e.key.toUpperCase(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: Colors.blueGrey,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            SelectableText(
                                              e.value,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontFamily: 'monospace',
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            ElevatedButton(
                                              onPressed: () {
                                                Clipboard.setData(
                                                  ClipboardData(text: e.value),
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Đã copy ${e.key}!',
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: const Text('Copy'),
                                            ),
                                            const Divider(),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Đóng'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
