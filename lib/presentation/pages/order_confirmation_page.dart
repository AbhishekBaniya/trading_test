import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/core/utils/responsive_helper.dart';
import 'package:trading_021/domain/entities/order_entity.dart';

class OrderConfirmationPage extends StatelessWidget {
  final TradeOrderEntity order;

  const OrderConfirmationPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBuy = order.side == OrderSide.buy;
    final accentColor = isBuy
        ? AppColors.profitColor(theme.brightness)
        : AppColors.lossColor(theme.brightness);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.maxContentWidth(context),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              ResponsiveHelper.horizontalPadding(context),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 56,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Market Order Executed',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${isBuy ? 'BOUGHT' : 'SOLD'} ${order.quantity} ${order.symbol} @ ${CurrencyFormatter.formatINR(order.executionPrice)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _ReceiptRow(label: 'Order ID', value: order.id),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Symbol',
                          value: '${order.symbol} (NSE)',
                        ),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Side',
                          value: isBuy ? 'BUY' : 'SELL',
                          valueColor: accentColor,
                        ),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Executed Quantity',
                          value: '${order.quantity} shares',
                        ),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Execution Price (LTP)',
                          value: CurrencyFormatter.formatINR(
                            order.executionPrice,
                          ),
                        ),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Total Order Value',
                          value: CurrencyFormatter.formatINR(order.totalValue),
                          isBold: true,
                        ),
                        const Divider(height: 20),
                        _ReceiptRow(
                          label: 'Timestamp',
                          value: DateFormat('dd MMM yyyy, hh:mm:ss a')
                              .format(order.timestamp),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: valueColor,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
