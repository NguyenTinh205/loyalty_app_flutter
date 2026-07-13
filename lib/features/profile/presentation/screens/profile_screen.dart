import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../auth/presentation/controller/auth_bloc.dart';
import '../controller/profile_bloc.dart';
import '../../../../features/loyalty/domain/entities/member.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _isInitialized = false;

  // Local state fields
  late String _fullName;
  late String _email;
  late String _phoneNumber;
  DateTime? _dateOfBirth;
  late String _gender;

  // Original state fields for change detection
  late String _originalFullName;
  late String _originalEmail;
  late String _originalPhoneNumber;
  DateTime? _originalDateOfBirth;
  late String _originalGender;

  bool get _hasChanges {
    return _fullName != _originalFullName ||
        _email != _originalEmail ||
        _phoneNumber != _originalPhoneNumber ||
        _dateOfBirth != _originalDateOfBirth ||
        _gender != _originalGender;
  }

  void _saveChanges(BuildContext context) {
    if (_fullName.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng nhập họ tên')));
      return;
    }

    final formattedDob = _dateOfBirth != null
        ? _dateOfBirth!.toIso8601String()
        : '';

    context.read<ProfileBloc>().add(
      UpdateProfileData(
        fullName: _fullName,
        email: _email,
        dob: formattedDob,
        gender: _gender,
      ),
    );
  }

  void _cancelEditing() {
    setState(() {
      _fullName = _originalFullName;
      _email = _originalEmail;
      _phoneNumber = _originalPhoneNumber;
      _dateOfBirth = _originalDateOfBirth;
      _gender = _originalGender;
      _isEditing = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<ProfileBloc>()..add(FetchProfileData()),
        ),
        BlocProvider.value(value: sl<AuthBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (!state.isAuthenticated) {
                context.go('/login');
              }
            },
          ),
          BlocListener<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is ProfileUpdateSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cập nhật thông tin thành công!'),
                    backgroundColor: Colors.green,
                  ),
                );
                _isInitialized = false;
                context.read<ProfileBloc>().add(FetchProfileData());
                setState(() {
                  _isEditing = false;
                });
              } else if (state is ProfileError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: const Color(0xFFFBF9F8), // bg-background
          appBar: AppBar(
            backgroundColor: const Color(0xFFFBF9F8),
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Color(0xFF000000),
                size: 20,
              ),
              onPressed: () {
                if (_isEditing) {
                  _cancelEditing();
                } else {
                  context.pop();
                }
              },
            ),
            title: const Text(
              'Thông tin cá nhân',
              style: TextStyle(
                color: Color(0xFF000000),
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
            actions: [
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoaded) {
                    return IconButton(
                      icon: Icon(
                        _isEditing ? Icons.close_rounded : Icons.edit_rounded,
                        color: const Color(0xFF735C00),
                        size: 22,
                      ),
                      tooltip: _isEditing ? 'Hủy' : 'Chỉnh sửa',
                      onPressed: () {
                        setState(() {
                          if (_isEditing) {
                            _cancelEditing();
                          } else {
                            _isEditing = true;
                          }
                        });
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
          body: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF735C00)),
                );
              } else if (state is ProfileLoaded) {
                // Initialize local state values once
                if (!_isInitialized) {
                  final m = state.member;
                  _fullName = m.fullName ?? '';
                  _email = m.email ?? '';
                  _phoneNumber = m.phoneNumber;
                  _dateOfBirth = m.dateOfBirth;
                  final rawGender = m.gender?.toUpperCase();
                  _gender = (rawGender == 'MALE' || rawGender == 'FEMALE') ? rawGender! : 'MALE';

                  _originalFullName = _fullName;
                  _originalEmail = _email;
                  _originalPhoneNumber = _phoneNumber;
                  _originalDateOfBirth = _dateOfBirth;
                  _originalGender = _gender;

                  _isInitialized = true;
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Header Section
                      _buildAvatarHeader(state.member),
                      const SizedBox(height: 28),

                      // Personal Information Section
                      _buildSectionTitle("Thông tin tài khoản"),
                      _buildPersonalInfoCard(context),

                      // Conditional Save Button
                      if (_isEditing && _hasChanges) ...[
                        const SizedBox(height: 20),
                        _buildSaveButton(context),
                      ],
                      const SizedBox(height: 28),

                      // Loyalty Details Card
                      _buildSectionTitle("Thẻ thành viên của tôi"),
                      _buildLoyaltyCard(state.member),
                      const SizedBox(height: 24),

                      // Utilities Section
                      _buildSectionTitle("Tiện ích của tôi"),
                      _buildUtilityCard(context),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              } else if (state is ProfileError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF735C00), // secondary
          fontWeight: FontWeight.bold,
          fontSize: 11,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildAvatarHeader(Member member) {
    final displayImage = NetworkImage('https://api.dicebear.com/7.x/fun-emoji/png?seed=${member.phoneNumber}');

    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF735C00).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFE4E2E2),
              backgroundImage: displayImage,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _fullName.isEmpty ? 'Quý khách' : _fullName,
            style: const TextStyle(
              color: Color(0xFF1B1C1C),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFED65B).withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF9E7E00).withOpacity(0.3),
              ),
            ),
            child: Text(
              member.tier?.tierName.toUpperCase() ?? 'THÀNH VIÊN',
              style: const TextStyle(
                color: Color(0xFF735C00),
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(BuildContext context) {
    final dobFormat = DateFormat('dd/MM/yyyy');
    final dobString = _dateOfBirth != null
        ? dobFormat.format(_dateOfBirth!)
        : 'Chưa cập nhật';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC4C7C7).withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildProfileField(
            'Họ và tên',
            _fullName,
            Icons.person_outline_rounded,
            onChanged: (val) => setState(() => _fullName = val),
          ),
          _buildDivider(),
          _buildProfileField(
            'Số điện thoại',
            _phoneNumber,
            Icons.phone_iphone_rounded,
            onChanged: (val) => setState(() => _phoneNumber = val),
            isEnabled: false,
          ),
          _buildDivider(),
          _buildProfileField(
            'Địa chỉ Email',
            _email,
            Icons.email_outlined,
            onChanged: (val) => setState(() => _email = val),
          ),
          _buildDivider(),
          _buildGenderField(),
          _buildDivider(),
          _buildProfileField(
            'Ngày sinh',
            dobString,
            Icons.cake_outlined,
            onChanged: (_) {},
            isEnabled: false,
          ),
        ],
      ),
    );
  }

  Widget _buildGenderField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFED65B).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.wc_rounded, color: Color(0xFF735C00), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Giới tính',
                  style: TextStyle(
                    color: Color(0xFF747878),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                if (_isEditing)
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _gender == 'MALE' || _gender == 'FEMALE' ? _gender : 'MALE',
                      isDense: true,
                      style: const TextStyle(
                        color: Color(0xFF1B1C1C),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF735C00)),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _gender = newValue;
                          });
                        }
                      },
                      items: const [
                        DropdownMenuItem(
                          value: 'MALE',
                          child: Text('Nam'),
                        ),
                        DropdownMenuItem(
                          value: 'FEMALE',
                          child: Text('Nữ'),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    _gender == 'MALE' ? 'Nam' : 'Nữ',
                    style: const TextStyle(
                      color: Color(0xFF1B1C1C),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileField(
    String label,
    String value,
    IconData icon, {
    required ValueChanged<String> onChanged,
    bool isEnabled = true,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFED65B).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF735C00), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF747878),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                if (_isEditing && isEnabled)
                  GestureDetector(
                    onTap: onTap,
                    child: AbsorbPointer(
                      absorbing: onTap != null,
                      child: TextFormField(
                        initialValue: value,
                        onChanged: onChanged,
                        style: const TextStyle(
                          color: Color(0xFF1B1C1C),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    value.isEmpty ? 'Chưa cập nhật' : value,
                    style: const TextStyle(
                      color: Color(0xFF1B1C1C),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 1,
        color: const Color(0xFFC4C7C7).withOpacity(0.2),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _saveChanges(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF000000), // primary (black)
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          "LƯU THAY ĐỔI",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Color _parseHexColor(String? hexString, Color defaultColor) {
    if (hexString == null || hexString.isEmpty) return defaultColor;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(
      int.tryParse(buffer.toString(), radix: 16) ?? defaultColor.value,
    );
  }

  Widget _buildLoyaltyCard(Member member) {
    final isMaxTier = member.tier?.tierName.toLowerCase().contains('diamond') == true ||
        member.tier?.tierName.toLowerCase().contains('kim cương') == true ||
        member.progress?.nextTierName.isEmpty == true;

    final currentPoints = member.progress?.current ?? member.currentPoints;
    final nextTierPoints =
        member.progress?.target ?? member.tier?.minPoints ?? 1000;
    final progressVal = isMaxTier
        ? 1.0
        : (member.progress != null
            ? (member.progress!.percentage / 100.0)
            : (member.totalAccumulatedPoints /
                  (nextTierPoints == 0 ? 1 : nextTierPoints)));

    final tierColor = _parseHexColor(
      member.tier?.colorCode,
      const Color(0xFFFED65B),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF303031),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "THẺ THÀNH VIÊN KỸ THUẬT SỐ",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tierColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  member.tier?.tierName.toUpperCase() ?? 'MEMBER',
                  style: TextStyle(
                    color: tierColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Barcode for scanning
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: RepaintBoundary(
                    child: BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: member.barcode ?? '000000000',
                      width: double.infinity,
                      height: 44,
                      drawText: false,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F1F1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    member.barcode ?? "SNK-0000-0000",
                    style: const TextStyle(
                      letterSpacing: 3,
                      fontSize: 10,
                      color: Color(0xFF303031),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Điểm hiện tại: $currentPoints",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                isMaxTier
                    ? "Tổng tích lũy: ${member.totalAccumulatedPoints} điểm"
                    : (member.progress != null
                        ? "Mục tiêu: $nextTierPoints điểm"
                        : "Tích lũy: ${member.totalAccumulatedPoints} điểm"),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressVal > 1.0
                  ? 1.0
                  : (progressVal < 0.0 ? 0.0 : progressVal),
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(tierColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isMaxTier
                ? "Bạn đã đạt cấp bậc cao nhất (DIAMOND). Xin chúc mừng bạn đã sở hữu mọi đặc quyền cao cấp nhất!"
                : (member.progress != null
                    ? "Tiến trình thăng hạng: Lên hạng ${member.progress!.nextTierName} khi đạt $nextTierPoints điểm."
                    : "Quyền lợi hạng: ${member.tier?.benefits ?? 'Tích lũy điểm để thăng hạng và nhận ưu đãi đặc quyền.'}"),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E2E2)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.event_note_rounded,
            color: AppColors.gold,
            size: 20,
          ),
        ),
        title: const Text(
          'Lịch sử đặt bàn',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: AppColors.textPrimary,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: AppColors.textSecondary,
          size: 16,
        ),
        onTap: () {
          context.push('/booking-history');
        },
      ),
    );
  }
}
