import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/core/utils/responsive_helper.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/pages/order_ticket_sheet_page.dart';
import 'package:trading_021/presentation/widgets/empty_state_widget.dart';

class HoldingsPage extends StatelessWidget {
  const HoldingsPage({super.key});

  String _sortLabel(HoldingsSortOption option) {
    switch (option) {
      case HoldingsSortOption.pnlDescending:
        return 'P&L: High → Low';
      case HoldingsSortOption.pnlAscending:
        return 'P&L: Low → High';
      case HoldingsSortOption.symbolAscending:
        return 'Symbol: A → Z';
      case HoldingsSortOption.currentValueDescending:
        return 'Value: High → Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final portfolioController = Get.find<PortfolioController>();
    final marketController = Get.find<MarketController>();
    final theme = Theme.of(context);
    final hPad = ResponsiveHelper.horizontalPadding(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: Obx(() {
          if (portfolioController.holdings.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.pie_chart_outline_rounded,
              title: 'No Holdings Yet',
              subtitle: 'Your executed BUY orders will appear here with real-time P&L and portfolio valuation.',
            );
          }

          // Re-evaluates sort order reactively as ticks arrive or sort option changes
          //marketController.totalTicksProcessed.value;
          //final sortedList = portfolioController.sortedHoldings;

          final sortedList = portfolioController.displayedHoldings;

          return Column(
            children: [
              // Top Real-Time Aggregate Summary Card
              Padding(
                padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
                child: _AggregateSummaryCard(
                  portfolioController: portfolioController,
                  marketController: marketController,
                ),
              ),

              // Sort Toolbar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Holdings (${sortedList.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                    PopupMenuButton<HoldingsSortOption>(
                      tooltip: 'Sort Holdings',
                      initialValue: portfolioController.sortOption.value,
                      onSelected: portfolioController.setSortOption,
                      itemBuilder: (_) => HoldingsSortOption.values
                          .map(
                            (opt) => PopupMenuItem<HoldingsSortOption>(
                              value: opt,
                              child: Text(_sortLabel(opt)),
                            ),
                          )
                          .toList(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.sort_rounded, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              _sortLabel(portfolioController.sortOption.value),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Live Holdings List
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                  itemCount: sortedList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final holding = sortedList[index];
                    return _HoldingRowCard(
                      key: ValueKey('holding_${holding.symbol}'),
                      holding: holding,
                      marketController: marketController,
                      onTap: () => OrderTicketSheetPage.show(
                        context,
                        symbol: holding.symbol,
                        initialSide: OrderSide.sell,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _AggregateSummaryCard extends StatelessWidget {
  final PortfolioController portfolioController;
  final MarketController marketController;

  const _AggregateSummaryCard({
    required this.portfolioController,
    required this.marketController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          // Subscribe to market tick updates so summary always matches sum of rows
          marketController.totalTicksProcessed.value;
          final summary = portfolioController.computeLiveSummary();
          final pnlColor = summary.isProfit
              ? AppColors.profitColor(brightness)
              : AppColors.lossColor(brightness);

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested Capital',
                        style: theme.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatINR(summary.totalInvested),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Current Value', style: theme.textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyFormatter.formatINR(summary.currentValue),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Unrealized P&L',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${CurrencyFormatter.formatSignedINR(summary.totalPnL)} (${CurrencyFormatter.formatPercentage(summary.totalPnLPercent)})',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: pnlColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _HoldingRowCard extends StatelessWidget {
  final HoldingEntity holding;
  final MarketController marketController;
  final VoidCallback onTap;

  const _HoldingRowCard({
    super.key,
    required this.holding,
    required this.marketController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final rxTick = marketController.observeTick(holding.symbol);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Obx(() {
            final ltp = rxTick.value.ltp;
            final currentVal = holding.currentValue(ltp);
            final pnl = holding.unrealizedPnL(ltp);
            final pnlPct = holding.unrealizedPnLPercent(ltp);
            final isProfit =
                pnl >= rxTick.value.previousClose - rxTick.value.previousClose;
            final pnlColor = isProfit
                ? AppColors.profitColor(brightness)
                : AppColors.lossColor(brightness);

            return Column(
              children: [
                // Top Row: Symbol + Qty & Avg Cost on Left | Live P&L on Right
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              holding.symbol,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${holding.quantity} QTY',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Avg: ${CurrencyFormatter.formatINR(holding.averageCost)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatSignedINR(pnl),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: pnlColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          CurrencyFormatter.formatPercentage(pnlPct),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: pnlColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 18),
                // Bottom Row: Live LTP & Current Market Value
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LTP: ${CurrencyFormatter.formatINR(ltp)}',
                      style: theme.textTheme.labelSmall,
                    ),
                    Text(
                      'Cur. Val: ${CurrencyFormatter.formatINR(currentVal)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
