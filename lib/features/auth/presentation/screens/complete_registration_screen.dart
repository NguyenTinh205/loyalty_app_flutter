import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../controller/auth_bloc.dart';

class CompleteRegistrationScreen extends StatefulWidget {
  final String registrationToken;
  const CompleteRegistrationScreen({super.key, required this.registrationToken});

  @override
  State<CompleteRegistrationScreen> createState() => _CompleteRegistrationScreenState();
}

class _CompleteRegistrationScreenState extends State<CompleteRegistrationScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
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
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!, style: AppTextStyles.bodyM.copyWith(color: Colors.white)),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: Text(
              'Hoàn tất thông tin',
              style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
            ),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Thông tin cá nhân',
                    style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cung cấp thông tin để chúng tôi phục vụ bạn tốt hơn',
                    style: AppTextStyles.bodyM.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 32),

                  _buildLabel('Họ và tên'),
                  TextField(
                    controller: _fullNameController,
                    style: AppTextStyles.bodyM,
                    decoration: InputDecoration(
                      hintText: 'Nhập họ và tên của bạn',
                      hintStyle: AppTextStyles.bodyM.copyWith(color: AppColors.grey400),
                      prefixIcon: const Icon(Icons.person_outline, color: AppColors.gold),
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
                  ),
                  const SizedBox(height: 20),

                  _buildLabel('Email'),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: AppTextStyles.bodyM,
                    decoration: InputDecoration(
                      hintText: 'Nhập địa chỉ email',
                      hintStyle: AppTextStyles.bodyM.copyWith(color: AppColors.grey400),
                      prefixIcon: const Icon(Icons.email_outlined, color: AppColors.gold),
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
                  ),
                  const SizedBox(height: 20),

                  _buildLabel('Ngày sinh'),
                  TextField(
                    controller: _dobController,
                    style: AppTextStyles.bodyM,
                    decoration: InputDecoration(
                      hintText: 'DD/MM/YYYY',
                      hintStyle: AppTextStyles.bodyM.copyWith(color: AppColors.grey400),
                      prefixIcon: const Icon(Icons.calendar_today_outlined, color: AppColors.gold),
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
                  ),
                  const SizedBox(height: 40),

                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: state.isLoading
                              ? null
                              : () {
                                  if (_fullNameController.text.isNotEmpty &&
                                      _emailController.text.isNotEmpty &&
                                      _dobController.text.isNotEmpty) {
                                    context.read<AuthBloc>().add(
                                          CompleteRegistrationRequested(
                                            fullName: _fullNameController.text,
                                            email: _emailController.text,
                                            dob: _dobController.text,
                                            registrationToken: widget.registrationToken,
                                          ),
                                        );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold.withOpacity(0.08),
                            foregroundColor: AppColors.gold,
                            elevation: 0,
                            side: const BorderSide(color: AppColors.gold, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: state.isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(AppColors.gold),
                                  ),
                                )
                              : Text('HOÀN TẤT', style: AppTextStyles.button.copyWith(color: AppColors.gold, fontSize: 16)),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
