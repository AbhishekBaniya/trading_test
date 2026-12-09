import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/responsive_helper.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/pages/order_ticket_sheet_page.dart';
import 'package:trading_021/presentation/widgets/price_flash_tile_widget.dart';

class MarketOverviewPage extends StatelessWidget {
  const MarketOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final marketController = Get.find<MarketController>();
    final portfolioController = Get.find<PortfolioController>();
    final theme = Theme.of(context);
    final symbols = marketController.allSymbols;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: Column(
          children: [
            // Top Status & Tick-Rate Control Bar
            Container(
              margin: EdgeInsets.fromLTRB(
                ResponsiveHelper.horizontalPadding(context),
                12,
                ResponsiveHelper.horizontalPadding(context),
                8,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Obx(() {
                            final running =
                                marketController.isFeedRunning.value;
                            return Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: running
                                    ? AppColors.profitColor(theme.brightness)
                                    : AppColors.lossColor(theme.brightness),
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            'NSE LIVE FEED',
                            style: theme.textTheme.labelSmall,
                          ),
                          const SizedBox(width: 8),
                          Obx(
                            () => Text(
                              '(${marketController.totalTicksProcessed.value} ticks)',
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                      Obx(
                        () => Text(
                          'Wallet: ${CurrencyFormatter.formatINR(portfolioController.walletBalance.value)}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Configurable Tick Rate & Pause Controls
                  Obx(() {
                    final interval = marketController.tickIntervalMs.value;
                    final running = marketController.isFeedRunning.value;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _RateChip(
                            label: '1x Normal (10/s)',
                            selected:
                                interval == AppConstants.defaultTickIntervalMs,
                            onTap: () => marketController.setTickInterval(
                              AppConstants.defaultTickIntervalMs,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _RateChip(
                            label: '3x Fast (30/s)',
                            selected:
                                interval == AppConstants.fastTickIntervalMs,
                            onTap: () => marketController.setTickInterval(
                              AppConstants.fastTickIntervalMs,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _RateChip(
                            label: '10x Stress (100/s)',
                            selected:
                                interval == AppConstants.stressTickIntervalMs,
                            onTap: () => marketController.setTickInterval(
                              AppConstants.stressTickIntervalMs,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            avatar: Icon(
                              running
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 16,
                            ),
                            label: Text(running ? 'Pause' : 'Resume'),
                            onPressed: marketController.toggleFeed,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Live 10-Stock Feed List
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveHelper.horizontalPadding(context),
                  4,
                  ResponsiveHelper.horizontalPadding(context),
                  24,
                ),
                itemCount: symbols.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final symbol = symbols[index];
                  return PriceFlashTileWidget(
                    key: ValueKey('market_$symbol'),
                    symbol: symbol,
                    onTap: () =>
                        OrderTicketSheetPage.show(context, symbol: symbol),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
    );
  }
}
