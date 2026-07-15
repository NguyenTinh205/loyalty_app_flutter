import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../../../../core/di/injection.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../points/data/models/point_preview_model.dart';
import '../../../../core/network/alice_provider.dart';
import '../../../loyalty/domain/repositories/loyalty_repository.dart';
import '../../../loyalty/domain/entities/member_voucher.dart';
import '../../../loyalty/domain/entities/voucher.dart';

class InvoiceCheckoutScreen extends StatefulWidget {
  final String token;

  const InvoiceCheckoutScreen({super.key, required this.token});

  @override
  State<InvoiceCheckoutScreen> createState() => _InvoiceCheckoutScreenState();
}

class _InvoiceCheckoutScreenState extends State<InvoiceCheckoutScreen> {
  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;
  PointPreviewModel? _previewData;
  double? _originalAmount;
  String? _selectedVoucherCode;
  int? _selectedPaymentMethodId;
  socket_io.Socket? _socket;
  final TextEditingController _manualVoucherController =
      TextEditingController();
  Timer? _pollingTimer;
  bool _isPaymentSuccessHandled = false;
  bool _isWaitingDialogShowing = false;

  List<MemberVoucher> _myVouchers = [];
  bool _isLoadingVouchers = false;

  @override
  void initState() {
    super.initState();
    _fetchCheckoutPreview();
    _fetchMyVouchers();
  }

  Future<void> _fetchMyVouchers() async {
    setState(() {
      _isLoadingVouchers = true;
    });
    try {
      final loyaltyRepo = sl<LoyaltyRepository>();
      final vouchers = await loyaltyRepo.getMyVouchers(status: 'UNUSED');
      setState(() {
        _myVouchers = vouchers;
        _isLoadingVouchers = false;
      });
    } catch (e) {
      debugPrint("Lỗi tải danh sách voucher thành viên: $e");
      setState(() {
        _isLoadingVouchers = false;
      });
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _manualVoucherController.dispose();
    _closeSocket();
    super.dispose();
  }

  Future<void> _fetchCheckoutPreview({
    String? voucherCode,
    bool isLocalUpdate = false,
  }) async {
    debugPrint(
      "TOKEN GỬI LÊN PREVIEW API: '${widget.token}' (Độ dài: ${widget.token.length}), VOUCHER: '$voucherCode'",
    );
    if (isLocalUpdate) {
      setState(() {
        _isUpdating = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final tokenStorage = sl<TokenStorage>();
      final accessToken = await tokenStorage.getAccessToken();
      final dio = sl<Dio>();

      final cleanToken = widget.token.trim();
      final queryParams = <String, dynamic>{'token': cleanToken};
      if (voucherCode != null && voucherCode.isNotEmpty) {
        queryParams['voucher_code'] = voucherCode;
      }

      final response = await dio.get(
        '/api/member/self-payment/preview',
        queryParameters: queryParams,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.data['success'] == true) {
        final preview = PointPreviewModel.fromJson(response.data['data']);
        setState(() {
          _previewData = preview;
          _isLoading = false;
          _isUpdating = false;

          // Save original final amount without voucher
          if (voucherCode == null) {
            _originalAmount = preview.finalAmount;
          }

          // Set default payment method if available (only on initial load)
          if (!isLocalUpdate && preview.paymentMethods.isNotEmpty) {
            _selectedPaymentMethodId = int.tryParse(
              preview.paymentMethods.first['id']?.toString() ?? '',
            );
          }
        });
      } else {
        setState(() {
          _errorMessage =
              response.data['message'] ?? 'Không thể tải thông tin hóa đơn';
          _isLoading = false;
          _isUpdating = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Đã có lỗi xảy ra kết nối đến server: $e';
        _isLoading = false;
        _isUpdating = false;
      });
    }
  }

  // Socket management
  void _connectSocket(int invoiceId) {
    _closeSocket();
    final baseUrl = sl<Dio>().options.baseUrl;
    debugPrint("Kết nối Socket.io đến: $baseUrl");

    _socket = socket_io.io(
      baseUrl,
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint("Socket connected. Joining room for invoice: $invoiceId");
      _socket!.emit('join_invoice', invoiceId);
    });

    _socket!.on('PAYMENT_SUCCESS', (data) {
      debugPrint("Nhận sự kiện PAYMENT_SUCCESS qua socket: $data");
      _handlePaymentSuccess();
    });

    _socket!.onDisconnect((_) {
      debugPrint("Socket disconnected");
    });

    _socket!.onConnectError((err) {
      debugPrint("Socket connection error: $err");
    });
  }

  void _closeSocket() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
  }

  void _handlePaymentSuccess() {
    if (_isPaymentSuccessHandled) return;
    _isPaymentSuccessHandled = true;
    _closeSocket();
    if (mounted) {
      if (_isWaitingDialogShowing) {
        _isWaitingDialogShowing = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
      _showSuccessDialog();
    }
  }

  // Calculate base total amount (without voucher)
  double get _subtotal {
    return _originalAmount ?? _previewData?.finalAmount ?? 0.0;
  }

  // Calculate discount amount returned from server calculations
  double get _discountAmount {
    if (_selectedVoucherCode == null || _previewData == null) return 0.0;
    final diff = _subtotal - _finalAmount;
    return diff < 0 ? 0.0 : diff;
  }

  double get _finalAmount {
    return _previewData?.finalAmount ?? 0.0;
  }

  Future<void> _confirmPayment() async {
    if (_previewData == null) return;

    if (_selectedPaymentMethodId == null &&
        _previewData!.paymentMethods.isNotEmpty) {
      _showErrorSnackBar("Vui lòng chọn phương thức thanh toán!");
      return;
    }

    // Show processing loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          const Center(child: CircularProgressIndicator(color: AppColors.gold)),
    );

    try {
      final tokenStorage = sl<TokenStorage>();
      final accessToken = await tokenStorage.getAccessToken();
      final dio = sl<Dio>();

      final selectedPm = _previewData?.paymentMethods.firstWhere(
        (pm) =>
            int.tryParse(pm['id']?.toString() ?? '') ==
            _selectedPaymentMethodId,
        orElse: () => <String, dynamic>{},
      );
      final selectedPmCode =
          selectedPm?['code']?.toString().toUpperCase() ?? '';
      final isCash = selectedPmCode == 'CASH' || _selectedPaymentMethodId == 1;

      final body = <String, dynamic>{
        'token': widget.token.trim(),
        'payment_method_id': _selectedPaymentMethodId,
      };
      if (_selectedVoucherCode != null && _selectedVoucherCode!.isNotEmpty) {
        body['voucher_code'] = _selectedVoucherCode;
      }

      final response = await dio.post(
        '/api/member/self-payment/checkout',
        data: body,
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );

      if (response.data['success'] == true) {
        final checkoutData = response.data['data'];
        final checkoutUrl =
            checkoutData?['checkout_url']?.toString() ??
            checkoutData?['checkoutUrl']?.toString();

        if (!mounted) return;

        // Dismiss loading dialog
        Navigator.of(context, rootNavigator: true).pop();

        if (isCash) {
          // Connect socket and listen to payment success
          _connectSocket(_previewData!.invoiceId);
          _showWaitingDialog(isCash: true);
        } else if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
          final uri = Uri.parse(checkoutUrl);
          bool launched = false;
          try {
            // Direct launch with externalApplication mode
            launched = await launchUrl(
              uri,
              mode: LaunchMode.externalApplication,
            );
          } catch (_) {}

          if (!launched) {
            try {
              // Fallback to platform default mode if external app fails
              launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
            } catch (_) {}
          }

          if (launched) {
            // Connect socket and listen to payment success
            _connectSocket(_previewData!.invoiceId);

            // Show waiting screen/dialog
            if (mounted) {
              _showWaitingDialog(isCash: false);
            }
          } else {
            _showErrorSnackBar(
              "Không thể mở liên kết thanh toán: $checkoutUrl",
            );
          }
        } else {
          // Online payment selected but no checkout URL was returned
          final isOnlinePayment = selectedPmCode != 'CASH';
          if (isOnlinePayment) {
            _showErrorSnackBar(
              "Không tìm thấy liên kết thanh toán cho phương thức $selectedPmCode. Vui lòng thử lại hoặc chọn phương thức khác.",
            );
          } else {
            // Success directly for offline methods
            _handlePaymentSuccess();
          }
        }
      } else {
        if (!mounted) return;
        Navigator.of(
          context,
          rootNavigator: true,
        ).pop(); // Dismiss loading dialog
        _showErrorSnackBar(response.data['message'] ?? 'Thanh toán thất bại');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(
        context,
        rootNavigator: true,
      ).pop(); // Dismiss loading dialog
      _showErrorSnackBar('Đã xảy ra lỗi khi xử lý thanh toán: $e');
    }
  }

  void _showWaitingDialog({bool isCash = false}) {
    _isWaitingDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    color: AppColors.gold,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  isCash ? "Chờ Xác Nhận" : "Đang Chờ Thanh Toán...",
                  style: AppTextStyles.h3.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  isCash
                      ? "Chờ nhân viên ấn xác nhận trên StaffApp"
                      : "Vui lòng hoàn tất thanh toán trên trình duyệt web. Ứng dụng sẽ tự động cập nhật ngay khi bạn thanh toán thành công.",
                  style: AppTextStyles.bodyS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      _isWaitingDialogShowing = false;
                      _closeSocket();
                      Navigator.of(ctx).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.grey300),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Hủy và quay lại",
                      style: AppTextStyles.button.copyWith(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.gold,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  "Thanh Toán Thành Công!",
                  style: AppTextStyles.h3.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  "Hóa đơn ${_previewData!.invoiceCode} của bạn đã được thanh toán hoàn tất.",
                  style: AppTextStyles.bodyS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_selectedVoucherCode != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    "Đã áp dụng mã:\n$_selectedVoucherCode",
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      context.go('/home');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Quay về Trang chủ",
                      style: AppTextStyles.button.copyWith(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  String _formatCurrency(num val) {
    final rounded = val.round();
    return '${rounded.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ';
  }

  void _showInvoiceDetailsSheet() {
    if (_previewData?.invoice == null) return;
    final invoice = _previewData!.invoice!;
    final items = invoice.details;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final double screenHeight = MediaQuery.of(context).size.height;
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          constraints: BoxConstraints(maxHeight: screenHeight * 0.75),
          padding: EdgeInsets.only(
            top: 16,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.grey300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Chi Tiết Hóa Đơn",
                    style: AppTextStyles.h3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "Mã: ${invoice.invoiceCode}",
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.grey200),
              const SizedBox(height: 12),
              // List of items
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: AppTextStyles.bodyM.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${_formatCurrency(item.unitPrice)} x ${item.quantity}",
                                  style: AppTextStyles.bodyS.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _formatCurrency(item.unitPrice * item.quantity),
                            style: AppTextStyles.bodyM.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.grey200),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tạm tính:",
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    _formatCurrency(invoice.subTotal.round()),
                    style: AppTextStyles.bodyM.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (invoice.taxAmount > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Thuế (VAT 10%):",
                      style: AppTextStyles.bodyM.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      _formatCurrency(invoice.taxAmount.round()),
                      style: AppTextStyles.bodyM.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
              if (invoice.serviceCharge > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Phí dịch vụ:",
                      style: AppTextStyles.bodyM.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      _formatCurrency(invoice.serviceCharge.round()),
                      style: AppTextStyles.bodyM.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              const Divider(color: AppColors.grey200),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tổng tiền chưa giảm:",
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatCurrency((invoice.subTotal + invoice.taxAmount + invoice.serviceCharge).round()),
                    style: AppTextStyles.bodyM.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Mức giảm ưu đãi:",
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    "- ${_formatCurrency((invoice.voucherDiscount + invoice.discountAmount).round())}",
                    style: AppTextStyles.bodyM.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.grey200),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tổng số tiền thanh toán:",
                    style: AppTextStyles.bodyL.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    _formatCurrency(invoice.finalAmount.round()),
                    style: AppTextStyles.h3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showVoucherBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            // Gộp danh sách voucher từ ví thành viên và từ preview
            final uniqueVouchers = <String, dynamic>{};

            for (var mv in _myVouchers) {
              if (mv.voucher != null) {
                uniqueVouchers[mv.voucher!.code] = mv.voucher!;
              }
            }

            if (_previewData != null) {
              for (var v in _previewData!.vouchers) {
                uniqueVouchers[v.code] = v;
              }
            }

            final allVouchers = uniqueVouchers.values.toList();
            final eligible = allVouchers
                .where((v) => _subtotal >= v.minOrderValue)
                .toList();
            final ineligible = allVouchers
                .where((v) => _subtotal < v.minOrderValue)
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.grey300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.confirmation_num_outlined,
                              color: AppColors.gold,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Chọn Ưu Đãi",
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textSecondary,
                            size: 24,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.grey200, height: 1),
                  Expanded(
                    child: _isLoadingVouchers
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold,
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                              vertical: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Thanh nhập mã thủ công
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: AppColors.grey300,
                                          ),
                                        ),
                                        child: TextField(
                                          controller: _manualVoucherController,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 14,
                                          ),
                                          decoration: const InputDecoration(
                                            hintText: "Nhập mã khuyến mãi",
                                            hintStyle: TextStyle(
                                              color: AppColors.grey400,
                                              fontSize: 14,
                                            ),
                                            prefixIcon: Icon(
                                              Icons.local_offer_outlined,
                                              color: AppColors.grey400,
                                              size: 20,
                                            ),
                                            border: InputBorder.none,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  vertical: 14,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          final code = _manualVoucherController
                                              .text
                                              .trim();
                                          if (code.isNotEmpty) {
                                            Navigator.pop(context);
                                            setState(() {
                                              _selectedVoucherCode = code;
                                            });
                                            _fetchCheckoutPreview(
                                              voucherCode: code,
                                              isLocalUpdate: true,
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.gold,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          "Áp dụng",
                                          style: AppTextStyles.button.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                if (allVouchers.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 48.0,
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.hourglass_empty_rounded,
                                            color: AppColors.grey400,
                                            size: 48,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            "Bạn chưa có voucher nào trong ví",
                                            style: AppTextStyles.bodyM.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else ...[
                                  if (eligible.isNotEmpty) ...[
                                    Text(
                                      "Sẵn sàng sử dụng",
                                      style: AppTextStyles.bodyL.copyWith(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...eligible.map((v) {
                                      final isSelected =
                                          _selectedVoucherCode == v.code;
                                      return _buildVoucherCardForSheet(
                                        v,
                                        true,
                                        isSelected,
                                        () {
                                          setSheetState(() {
                                            if (_selectedVoucherCode ==
                                                v.code) {
                                              _selectedVoucherCode = null;
                                            } else {
                                              _selectedVoucherCode = v.code;
                                            }
                                          });
                                        },
                                      );
                                    }),
                                    const SizedBox(height: 20),
                                  ],
                                  if (ineligible.isNotEmpty) ...[
                                    Text(
                                      "Chưa đủ điều kiện",
                                      style: AppTextStyles.bodyL.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...ineligible.map((v) {
                                      return _buildVoucherCardForSheet(
                                        v,
                                        false,
                                        false,
                                        () {},
                                      );
                                    }),
                                    const SizedBox(height: 20),
                                  ],
                                ],
                              ],
                            ),
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.grey200, width: 1),
                      ),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _fetchCheckoutPreview(
                            voucherCode: _selectedVoucherCode,
                            isLocalUpdate: true,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Xác nhận chọn",
                          style: AppTextStyles.button.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColors.background;
    final cardColor = AppColors.surface;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.gold),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: AppTextStyles.bodyM.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _fetchCheckoutPreview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                  ),
                  child: const Text(
                    "Tải lại",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Chi tiết & Thanh toán",
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report_rounded, color: AppColors.gold),
            onPressed: () => alice.showInspector(),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Invoice Info Section
                  GestureDetector(
                    onTap: _showInvoiceDetailsSheet,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.grey200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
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
                              Expanded(
                                child: Text(
                                  _previewData!.invoiceCode,
                                  style: AppTextStyles.bodyL.copyWith(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                children: [
                                  Text(
                                    "Xem chi tiết",
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppColors.textSecondary,
                                    size: 10,
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _previewData!.invoiceStatus ?? 'DRAFT',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: AppColors.grey200),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Tổng hóa đơn gốc",
                                style: AppTextStyles.bodyL.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _formatCurrency(_subtotal),
                                style: AppTextStyles.bodyL.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Voucher Picker Section
                  Text(
                    "Áp dụng ưu đãi (Voucher)",
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _showVoucherBottomSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.grey200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_offer_rounded,
                            color: AppColors.gold,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedVoucherCode != null
                                  ? "Đã chọn 1 voucher: $_selectedVoucherCode"
                                  : "Chọn hoặc nhập mã ưu đãi",
                              style: AppTextStyles.bodyM.copyWith(
                                color: _selectedVoucherCode != null
                                    ? AppColors.gold
                                    : AppColors.textSecondary,
                                fontWeight: _selectedVoucherCode != null
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.textSecondary,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Payment Methods Section
                  Text(
                    "Phương thức thanh toán",
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_previewData!.paymentMethods.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        "Không có phương thức thanh toán khả dụng",
                        style: AppTextStyles.bodyS.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ..._previewData!.paymentMethods.map((pm) {
                      final pmId = int.tryParse(pm['id']?.toString() ?? '');
                      final pmName = pm['name']?.toString() ?? 'Thanh toán';
                      final pmCode = pm['code']?.toString() ?? '';
                      final isSelected = _selectedPaymentMethodId == pmId;

                      return GestureDetector(
                        onTap: () {
                          if (_isUpdating) return;
                          setState(() {
                            _selectedPaymentMethodId = pmId;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6.0),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.gold.withValues(alpha: 0.05)
                                : cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.gold
                                  : AppColors.grey200,
                              width: isSelected ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.01),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                pmCode.toLowerCase() == 'payos'
                                    ? Icons.payment_rounded
                                    : Icons.account_balance_wallet_rounded,
                                color: isSelected
                                    ? AppColors.gold
                                    : AppColors.textSecondary,
                                size: 24,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  pmName,
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: isSelected
                                        ? AppColors.gold
                                        : AppColors.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: isSelected
                                    ? AppColors.gold
                                    : AppColors.grey300,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 24),

                  // 4. Payment Calculation Summary
                  Builder(
                    builder: (context) {
                      final subTotalVal = _previewData?.invoice?.subTotal ?? _subtotal;
                      final taxVal = _previewData?.invoice?.taxAmount ?? 0.0;
                      final serviceVal = _previewData?.invoice?.serviceCharge ?? 0.0;
                      final double originalTotal = subTotalVal + taxVal + serviceVal;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.grey200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tiền tạm tính",
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  _formatCurrency(subTotalVal),
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            if (taxVal > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Thuế (VAT 10%)",
                                    style: AppTextStyles.bodyM.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(taxVal),
                                    style: AppTextStyles.bodyM.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (serviceVal > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Phí dịch vụ",
                                    style: AppTextStyles.bodyM.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(serviceVal),
                                    style: AppTextStyles.bodyM.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            const Divider(color: AppColors.grey200),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Tổng tiền chưa giảm",
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _formatCurrency(originalTotal),
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Mức giảm ưu đãi",
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  "- ${_formatCurrency(
                                      _previewData?.invoice != null
                                          ? (_previewData!.invoice!.voucherDiscount +
                                              _previewData!.invoice!.discountAmount)
                                          : _discountAmount
                                  )}",
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: AppColors.grey200),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    "Tổng số tiền thanh toán",
                                    style: AppTextStyles.bodyL.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _formatCurrency(_finalAmount),
                                  style: AppTextStyles.bodyL.copyWith(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                  const SizedBox(height: 32),

                  // 5. Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirmPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Xác nhận thanh toán",
                        style: AppTextStyles.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          if (_isUpdating)
            Container(
              color: AppColors.background.withValues(alpha: 0.5),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.gold),
              ),
            ),
        ],
      ),
    );
  }

  String _getDiscountText(dynamic voucher) {
    if (voucher.discountType == DiscountType.percent) {
      return '${voucher.discountValue.toStringAsFixed(0)}%';
    } else {
      final value = voucher.discountValue;
      if (value >= 1000) {
        final k = (value / 1000).toStringAsFixed(0);
        return '${k}K';
      }
      return '${value.toStringAsFixed(0)}đ';
    }
  }

  Widget _buildVoucherCardForSheet(
    dynamic voucher,
    bool isEligible,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final bgColor = AppColors.background;
    final cardColor = AppColors.surface;
    final discountStr = _getDiscountText(voucher);

    final leftGradient = isEligible
        ? (isSelected
              ? const LinearGradient(
                  colors: [Color(0xFFFED876), Color(0xFFD97724)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [
                    const Color(0xFFFED876).withOpacity(0.15),
                    const Color(0xFFD97724).withOpacity(0.15),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ))
        : const LinearGradient(
            colors: [AppColors.grey300, AppColors.grey200],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final textColor = isEligible
        ? (isSelected ? Colors.black : AppColors.gold)
        : AppColors.grey400;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        height: 104,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.gold.withValues(alpha: 0.05)
                    : cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.gold : AppColors.grey200,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 96,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: leftGradient,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(13),
                        bottomLeft: Radius.circular(13),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "GIẢM",
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: textColor.withOpacity(0.75),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          discountStr,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomPaint(
                    size: const Size(1, double.infinity),
                    painter: DashedLinePainter(
                      color: isSelected
                          ? AppColors.gold.withOpacity(0.3)
                          : AppColors.grey200,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  voucher.code,
                                  style: AppTextStyles.bodyM.copyWith(
                                    color: isEligible
                                        ? AppColors.textPrimary
                                        : AppColors.grey500,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  voucher.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyS.copyWith(
                                    color: isEligible
                                        ? AppColors.textSecondary
                                        : AppColors.grey400,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (!isEligible) ...[
                                  // Hiển thị thanh tiến trình mua thêm để đạt đơn tối thiểu
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                          child: LinearProgressIndicator(
                                            value:
                                                _subtotal /
                                                voucher.minOrderValue,
                                            backgroundColor: AppColors.grey200,
                                            color: Colors.red.withOpacity(0.6),
                                            minHeight: 3,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Mua thêm ${_formatCurrency(voucher.minOrderValue - _subtotal)}",
                                        style: const TextStyle(
                                          fontSize: 9,
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  Text(
                                    voucher.validTo != null
                                        ? "Hạn dùng: ${voucher.validTo!.day}/${voucher.validTo!.month}/${voucher.validTo!.year}"
                                        : "Không giới hạn HSD",
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: isSelected
                                          ? AppColors.gold
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isEligible)
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? AppColors.gold
                                  : AppColors.grey300,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -8,
              left: 88,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bgColor,
                ),
              ),
            ),
            Positioned(
              bottom: -8,
              left: 88,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bgColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;
  DashedLinePainter({this.color = AppColors.grey300});

  @override
  void paint(Canvas canvas, Size size) {
    double dashHeight = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
