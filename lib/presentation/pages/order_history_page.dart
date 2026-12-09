import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/core/utils/responsive_helper.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/widgets/empty_state_widget.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PortfolioController>();
    final theme = Theme.of(context);
    final hPad = ResponsiveHelper.horizontalPadding(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: Obx(() {
          final orders = controller.orderHistory;
          if (orders.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: 'No Executed Orders Yet',
              subtitle: 'Tap any stock from Market or Watchlist to place your first simulated market order.',
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final order = orders[index];
              final isBuy = order.side == OrderSide.buy;
              final badgeColor = isBuy
                  ? AppColors.profitColor(theme.brightness)
                  : AppColors.lossColor(theme.brightness);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isBuy ? 'BUY' : 'SELL',
                          style: TextStyle(
                            color: badgeColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.symbol,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${order.quantity} qty @ ${CurrencyFormatter.formatINR(order.executionPrice)}',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              DateFormat('dd MMM, hh:mm:ss a')
                                  .format(order.timestamp),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.formatINR(order.totalValue),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'FILLED',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.profitColor(theme.brightness),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
