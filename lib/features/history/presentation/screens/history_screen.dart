import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../features/loyalty/domain/entities/invoice.dart';
import '../../../../features/loyalty/domain/entities/point_transaction.dart';
import '../controller/history_bloc.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<HistoryBloc>()..add(FetchHistoryData()),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFFBF9F8),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFBF9F8),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF000000), size: 20),
              onPressed: () => context.pop(),
            ),
            title: const Text(
              'Lịch sử giao dịch',
              style: TextStyle(
                color: Color(0xFF000000),
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE4E2E2), width: 1),
                  ),
                ),
                child: const TabBar(
                  labelColor: Color(0xFF735C00),
                  unselectedLabelColor: Color(0xFF747878),
                  indicatorColor: Color(0xFF735C00),
                  indicatorWeight: 3,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                  tabs: [
                    Tab(text: 'Điểm tích lũy'),
                    Tab(text: 'Hóa đơn'),
                  ],
                ),
              ),
            ),
          ),
          body: const TabBarView(
            children: [
              _PointsTabContent(),
              _InvoicesTabContent(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TAB 1: ĐIỂM TÍCH LŨY
// ─────────────────────────────────────────────
class _PointsTabContent extends StatelessWidget {
  const _PointsTabContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF735C00)));
        } else if (state is HistoryLoaded) {
          if (state.transactions.isEmpty) {
            return const _EmptyState(
              icon: Icons.stars_rounded,
              message: 'Chưa có biến động điểm',
              description: 'Mọi hoạt động tích lũy và đổi quà của bạn sẽ xuất hiện tại đây.',
            );
          }
          return RefreshIndicator(
            color: const Color(0xFF735C00),
            onRefresh: () async {
              context.read<HistoryBloc>().add(FetchHistoryData());
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: state.transactions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _TransactionCard(transaction: state.transactions[index]);
              },
            ),
          );
        } else if (state is HistoryError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }
}

// ─────────────────────────────────────────────
// TAB 2: HÓA ĐƠN
// ─────────────────────────────────────────────
class _InvoicesTabContent extends StatelessWidget {
  const _InvoicesTabContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF735C00)));
        } else if (state is HistoryLoaded) {
          if (state.invoices.isEmpty) {
            return const _EmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'Chưa có lịch sử mua hàng',
              description: 'Lịch sử mua sắm và hóa đơn tại các chi nhánh sẽ được hiển thị tại đây.',
            );
          }
          return RefreshIndicator(
            color: const Color(0xFF735C00),
            onRefresh: () async {
              context.read<HistoryBloc>().add(FetchHistoryData());
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: state.invoices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final invoice = state.invoices[index];
                PointTransaction? matchingTx;
                try {
                  matchingTx = state.transactions.firstWhere(
                    (tx) => tx.transactionType == PointTransactionType.earn &&
                        tx.description != null &&
                        tx.description!.contains(invoice.invoiceCode),
                  );
                } catch (_) {
                  matchingTx = null;
                }
                return _InvoiceCard(
                  invoice: invoice,
                  matchingTransaction: matchingTx,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => _InvoiceDetailSheet(
                        invoice: invoice,
                        matchingTransaction: matchingTx,
                      ),
                    );
                  },
                );
              },
            ),
          );
        } else if (state is HistoryError) {
          return Center(child: Text(state.message));
        }
        return const SizedBox();
      },
    );
  }
}

// ─────────────────────────────────────────────
// CARD HÓA ĐƠN (trong danh sách)
// ─────────────────────────────────────────────
class _InvoiceCard extends StatelessWidget {
  final Invoice invoice;
  final PointTransaction? matchingTransaction;
  final VoidCallback onTap;

  const _InvoiceCard({
    required this.invoice,
    this.matchingTransaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFmt = NumberFormat('#,###', 'vi_VN');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

    final (statusLabel, statusColor, statusBg) = switch (invoice.status) {
      InvoiceStatus.completed => ('Hoàn thành', const Color(0xFF2E7D32), const Color(0xFFE8F5E9)),
      InvoiceStatus.cancelled => ('Đã hủy', const Color(0xFFC62828), const Color(0xFFFFEBEE)),
      InvoiceStatus.refunded => ('Hoàn tiền', const Color(0xFF0288D1), const Color(0xFFE1F5FE)),
    };

    final paymentIcon = switch (invoice.paymentMethod) {
      PaymentMethod.momo => Icons.phone_android_rounded,
      PaymentMethod.vnpay => Icons.qr_code_rounded,
      PaymentMethod.card => Icons.credit_card_rounded,
      PaymentMethod.transfer => Icons.account_balance_rounded,
      PaymentMethod.cash => Icons.payments_rounded,
      null => Icons.payments_rounded,
    };

    final paymentLabel = switch (invoice.paymentMethod) {
      PaymentMethod.momo => 'MoMo',
      PaymentMethod.vnpay => 'VNPay',
      PaymentMethod.card => 'Thẻ ngân hàng',
      PaymentMethod.transfer => 'Chuyển khoản',
      PaymentMethod.cash => 'Tiền mặt',
      null => 'Không xác định',
    };

    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE4E2E2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFDF5),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                  border: Border(bottom: BorderSide(color: Color(0xFFE4E2E2))),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF735C00).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF735C00), size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.invoiceCode,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1B1C1C),
                            ),
                          ),
                          Text(
                            dateFmt.format(invoice.createdAt),
                            style: const TextStyle(fontSize: 11, color: Color(0xFF747878)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Chi nhánh
                    if (invoice.branchName != null)
                      _InfoRow(
                        icon: Icons.store_mall_directory_outlined,
                        text: invoice.branchName!,
                      ),
                    if (invoice.tableNumber != null) ...[
                      const SizedBox(height: 6),
                      _InfoRow(
                        icon: Icons.table_restaurant_outlined,
                        text: 'Bàn ${invoice.tableNumber}',
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Items preview (tối đa 2 item)
                    ...invoice.details.take(2).map((d) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(right: 8, top: 1),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF735C00),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${d.quantity}x ${d.productName}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF444748)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${currencyFmt.format(d.totalPrice)}đ',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF444748)),
                              ),
                            ],
                          ),
                        )),
                    if (invoice.details.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 4),
                        child: Text(
                          '+${invoice.details.length - 2} món khác...',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF747878), fontStyle: FontStyle.italic),
                        ),
                      ),

                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFE4E2E2)),
                    const SizedBox(height: 12),

                    // Footer: payment + total + points
                    Row(
                      children: [
                        Icon(paymentIcon, size: 14, color: const Color(0xFF747878)),
                        const SizedBox(width: 4),
                        Text(paymentLabel, style: const TextStyle(fontSize: 12, color: Color(0xFF747878))),
                        const Spacer(),
                        if (invoice.pointsEarned > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFED65B).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFF9E7E00).withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stars_rounded, size: 10, color: Color(0xFF735C00)),
                                const SizedBox(width: 3),
                                Text(
                                  '+${matchingTransaction != null ? matchingTransaction!.points : (invoice.pointsEarned * invoice.pointsMultiplier).floor()} điểm',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF735C00),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          '${currencyFmt.format(invoice.finalAmount)}đ',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1B1C1C),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tap to view detail
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F3EE),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
                  border: Border(top: BorderSide(color: Color(0xFFE4E2E2))),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Xem chi tiết', style: TextStyle(fontSize: 12, color: Color(0xFF735C00), fontWeight: FontWeight.w600)),
                    SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded, size: 16, color: Color(0xFF735C00)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// BOTTOM SHEET: CHI TIẾT HÓA ĐƠN
// ─────────────────────────────────────────────
class _InvoiceDetailSheet extends StatelessWidget {
  final Invoice invoice;
  final PointTransaction? matchingTransaction;

  const _InvoiceDetailSheet({
    required this.invoice,
    this.matchingTransaction,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFmt = NumberFormat('#,###', 'vi_VN');
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

    final (statusLabel, statusColor, statusBg) = switch (invoice.status) {
      InvoiceStatus.completed => ('Hoàn thành', const Color(0xFF2E7D32), const Color(0xFFE8F5E9)),
      InvoiceStatus.cancelled => ('Đã hủy', const Color(0xFFC62828), const Color(0xFFFFEBEE)),
      InvoiceStatus.refunded => ('Hoàn tiền', const Color(0xFF0288D1), const Color(0xFFE1F5FE)),
    };

    final paymentLabel = switch (invoice.paymentMethod) {
      PaymentMethod.momo => 'Ví MoMo',
      PaymentMethod.vnpay => 'VNPay',
      PaymentMethod.card => 'Thẻ ngân hàng',
      PaymentMethod.transfer => 'Chuyển khoản',
      PaymentMethod.cash => 'Tiền mặt',
      null => 'Không xác định',
    };

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  children: [
                    // Title row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chi tiết hóa đơn',
                                style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                invoice.invoiceCode,
                                style: AppTextStyles.bodyM.copyWith(color: AppColors.gold, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: invoice.invoiceCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Đã sao chép mã hóa đơn', style: AppTextStyles.bodyM.copyWith(color: Colors.white)),
                                duration: const Duration(seconds: 2),
                                backgroundColor: AppColors.gold,
                              ),
                            );
                          },
                          child: const Icon(Icons.copy_rounded, size: 20, color: AppColors.grey500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Status + time
                    _DetailCard(
                      children: [
                        _DetailRow(
                          label: 'Trạng thái',
                          value: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusLabel,
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold, color: statusColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          label: 'Thời gian',
                          value: Text(
                            dateFmt.format(invoice.createdAt),
                            style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                          ),
                        ),
                        if (invoice.branchName != null) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Chi nhánh',
                            value: Flexible(
                              child: Text(
                                invoice.branchName!,
                                style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ),
                        ],
                        if (invoice.tableNumber != null) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Số bàn',
                            value: Text(
                              'Bàn ${invoice.tableNumber}',
                              style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                        if (invoice.employeeName != null) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Nhân viên',
                            value: Text(
                              invoice.employeeName!,
                              style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _DetailRow(
                          label: 'Thanh toán',
                          value: Text(
                            paymentLabel,
                            style: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Danh sách món
                    _SectionTitle(title: 'Danh sách món (${invoice.details.length} món)'),
                    const SizedBox(height: 8),
                    _DetailCard(
                      children: [
                        ...invoice.details.map((d) => _ProductRow(detail: d, currencyFmt: currencyFmt)),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Tổng tiền
                    _SectionTitle(title: 'Tổng cộng'),
                    const SizedBox(height: 8),
                    _DetailCard(
                      children: [
                        _AmountRow(label: 'Tạm tính', value: '${currencyFmt.format(invoice.subTotal)}đ'),
                        _buildVATAndTotalBeforeDiscountRows(invoice, currencyFmt),
                        if (invoice.discountAmount > 0) ...[
                          const SizedBox(height: 8),
                          _AmountRow(
                            label: 'Giảm giá',
                            value: '-${currencyFmt.format(invoice.discountAmount)}đ',
                            valueColor: const Color(0xFF2E7D32),
                          ),
                        ],
                        if (invoice.voucherDiscount > 0) ...[
                          const SizedBox(height: 8),
                          _AmountRow(
                            label: 'Voucher',
                            value: '-${currencyFmt.format(invoice.voucherDiscount)}đ',
                            valueColor: const Color(0xFF2E7D32),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: AppColors.grey200),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Thành tiền',
                              style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            Text(
                              '${currencyFmt.format(invoice.finalAmount)}đ',
                              style: AppTextStyles.h3.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.gold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Điểm tích lũy
                    if (invoice.pointsEarned > 0) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.gold.withOpacity(0.12),
                              AppColors.gold.withOpacity(0.04),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.stars_rounded, color: AppColors.gold, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Điểm tích lũy được',
                                    style: AppTextStyles.bodyS.copyWith(color: AppColors.gold, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '+${matchingTransaction != null ? matchingTransaction!.points : (invoice.pointsEarned * invoice.pointsMultiplier).floor()} điểm',
                                        style: AppTextStyles.h3.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.gold,
                                        ),
                                      ),
                                      if ((matchingTransaction != null ? matchingTransaction!.multiplierApplied : invoice.pointsMultiplier) > 1.0) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.gold,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'x${(matchingTransaction != null ? matchingTransaction!.multiplierApplied : invoice.pointsMultiplier).toStringAsFixed(1)}',
                                            style: AppTextStyles.caption.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// TRANSACTION CARD (Điểm tích lũy)
// ─────────────────────────────────────────────
class _TransactionCard extends StatelessWidget {
  final PointTransaction transaction;

  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    final Color typeColor;
    final Color typeBgColor;
    final IconData typeIcon;
    final String sign;
    final String defaultTitle;

    switch (transaction.transactionType) {
      case PointTransactionType.earn:
        typeColor = const Color(0xFF2E7D32);
        typeBgColor = const Color(0xFF2E7D32).withOpacity(0.08);
        typeIcon = Icons.add_circle_outline_rounded;
        sign = '+';
        defaultTitle = 'Tích điểm từ hóa đơn';
        break;
      case PointTransactionType.redeem:
        typeColor = const Color(0xFFC62828);
        typeBgColor = const Color(0xFFC62828).withOpacity(0.08);
        typeIcon = Icons.remove_circle_outline_rounded;
        sign = '-';
        defaultTitle = 'Đổi mã ưu đãi';
        break;
      case PointTransactionType.refund:
        typeColor = const Color(0xFF0288D1);
        typeBgColor = const Color(0xFF0288D1).withOpacity(0.08);
        typeIcon = Icons.settings_backup_restore_rounded;
        sign = '+';
        defaultTitle = 'Hoàn trả điểm tích lũy';
        break;
      case PointTransactionType.adjust:
        typeColor = const Color(0xFF735C00);
        typeBgColor = const Color(0xFF735C00).withOpacity(0.08);
        typeIcon = Icons.tune_rounded;
        sign = transaction.points >= 0 ? '+' : '';
        defaultTitle = 'Điều chỉnh điểm hệ thống';
        break;
      case PointTransactionType.expire:
        typeColor = const Color(0xFF747878);
        typeBgColor = const Color(0xFF747878).withOpacity(0.08);
        typeIcon = Icons.timer_off_rounded;
        sign = '-';
        defaultTitle = 'Điểm hết hạn sử dụng';
        break;
    }

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: typeBgColor, shape: BoxShape.circle),
              child: Icon(typeIcon, color: typeColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          transaction.description ?? defaultTitle,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1B1C1C)),
                        ),
                      ),
                      if (transaction.multiplierApplied > 1.0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFED65B).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFF9E7E00).withOpacity(0.3)),
                          ),
                          child: Text(
                            'x${transaction.multiplierApplied.toStringAsFixed(1)}',
                            style: const TextStyle(color: Color(0xFF735C00), fontWeight: FontWeight.bold, fontSize: 10),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dateFormat.format(transaction.createdAt),
                    style: const TextStyle(color: Color(0xFF747878), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$sign${transaction.points}',
              style: TextStyle(color: typeColor, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED HELPER WIDGETS
// ─────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: const Color(0xFF747878)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF747878)), overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444748), letterSpacing: 0.3),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final List<Widget> children;
  const _DetailCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final Widget value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF747878))),
        const Spacer(),
        value,
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final InvoiceDetail detail;
  final NumberFormat currencyFmt;
  const _ProductRow({required this.detail, required this.currencyFmt});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF735C00).withOpacity(0.08),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                '${detail.quantity}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF735C00)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(detail.productName, style: const TextStyle(fontSize: 13, color: Color(0xFF1B1C1C))),
                Text(
                  '${currencyFmt.format(detail.unitPrice)}đ / món',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF747878)),
                ),
              ],
            ),
          ),
          Text(
            '${currencyFmt.format(detail.totalPrice)}đ',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1B1C1C)),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _AmountRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF444748),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF747878))),
        Text(value, style: TextStyle(fontSize: 13, color: valueColor, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String description;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(color: Color(0xFFE4E2E2), shape: BoxShape.circle),
              child: Icon(icon, size: 48, color: const Color(0xFF747878)),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: const TextStyle(color: Color(0xFF1B1C1C), fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(color: Color(0xFF444748), fontSize: 14, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildVATAndTotalBeforeDiscountRows(Invoice invoice, NumberFormat currencyFmt) {
  final displayTax = invoice.taxAmount > 0
      ? invoice.taxAmount
      : (invoice.finalAmount + invoice.voucherDiscount + invoice.discountAmount - invoice.subTotal - invoice.serviceCharge)
          .clamp(0.0, double.infinity);

  final showVAT = displayTax > 0;
  final showServiceCharge = invoice.serviceCharge > 0;
  
  final totalBeforeDiscount = invoice.subTotal + displayTax + invoice.serviceCharge;
  final showTotalBeforeDiscount = invoice.voucherDiscount > 0 || invoice.discountAmount > 0;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (showVAT) ...[
        const SizedBox(height: 8),
        _AmountRow(label: 'Thuế (VAT)', value: '${currencyFmt.format(displayTax)}đ'),
      ],
      if (showServiceCharge) ...[
        const SizedBox(height: 8),
        _AmountRow(label: 'Phí dịch vụ', value: '${currencyFmt.format(invoice.serviceCharge)}đ'),
      ],
      if (showTotalBeforeDiscount) ...[
        const SizedBox(height: 8),
        _AmountRow(
          label: 'Tổng tiền chưa giảm',
          value: '${currencyFmt.format(totalBeforeDiscount)}đ',
        ),
      ],
    ],
  );
}
