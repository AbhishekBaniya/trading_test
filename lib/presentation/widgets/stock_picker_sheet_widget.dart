import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/watchlist_controller.dart';

class StockPickerSheet extends StatelessWidget {
  const StockPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const StockPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final watchlistController = Get.find<WatchlistController>();
    final marketController = Get.find<MarketController>();
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    final wlName =
                        watchlistController.activeWatchlist?.name ??
                        'Watchlist';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manage Stocks',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Add or remove NSE stocks in "$wlName"',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    );
                  }),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: AppConstants.supportedStocks.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 16),
                itemBuilder: (context, index) {
                  final stock = AppConstants.supportedStocks[index];
                  final rxTick = marketController.observeTick(stock.symbol);

                  return Obx(() {
                    final activeWl = watchlistController.activeWatchlist;
                    final isAdded =
                        activeWl?.symbols.contains(stock.symbol) ?? false;
                    final livePrice = rxTick.value.ltp;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      title: Text(
                        stock.symbol,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        '${stock.companyName} • ${CurrencyFormatter.formatINR(livePrice)}',
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton.filledTonal(
                        onPressed: () => watchlistController
                            .toggleStockInActiveWatchlist(stock.symbol),
                        icon: Icon(
                          isAdded ? Icons.check_rounded : Icons.add_rounded,
                          color: isAdded ? theme.colorScheme.primary : null,
                        ),
                        tooltip: isAdded
                            ? 'Remove from watchlist'
                            : 'Add to watchlist',
                      ),
                      onTap: () => watchlistController
                          .toggleStockInActiveWatchlist(stock.symbol),
                    );
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
