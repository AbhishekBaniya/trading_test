import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/order_ticket_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/pages/order_confirmation_page.dart';

class OrderTicketSheetPage extends StatefulWidget {
  final String symbol;
  final OrderSide initialSide;

  const OrderTicketSheetPage({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  static Future<void> show(
    BuildContext context, {
    required String symbol,
    OrderSide initialSide = OrderSide.buy,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          OrderTicketSheetPage(symbol: symbol, initialSide: initialSide),
    );
  }

  @override
  State<OrderTicketSheetPage> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends State<OrderTicketSheetPage> {
  late final String _tag;
  late final OrderTicketController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'ticket_${widget.symbol}_${DateTime.now().microsecondsSinceEpoch}';
    _controller = Get.put(
      OrderTicketController(
        symbol: widget.symbol,
        marketController: Get.find<MarketController>(),
        portfolioController: Get.find<PortfolioController>(),
        initialSide: widget.initialSide,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<OrderTicketController>(tag: _tag);
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final executedOrder = await _controller.submitOrder();
    if (executedOrder != null && mounted) {
      final navigator = Navigator.of(context);
      navigator.pop(); // Close ticket sheet
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => OrderConfirmationPage(order: executedOrder),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final marketController = Get.find<MarketController>();
    final stockMeta = AppConstants.stockBySymbol[widget.symbol];
    final rxTick = marketController.observeTick(widget.symbol);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Header: Stock Symbol + Live LTP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.symbol,
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        stockMeta?.companyName ?? 'NSE Equity',
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Obx(() {
                  final tick = rxTick.value;
                  final color = tick.isPositive
                      ? AppColors.profitColor(theme.brightness)
                      : AppColors.lossColor(theme.brightness);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.formatINR(tick.ltp),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${CurrencyFormatter.formatSignedINR(tick.change)} (${CurrencyFormatter.formatPercentage(tick.changePercent)})',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
            const SizedBox(height: 18),

            // BUY / SELL Segmented Toggle
            Obx(() {
              final isBuy = _controller.side.value == OrderSide.buy;
              return Row(
                children: [
                  Expanded(
                    child: _SideTabButton(
                      label: 'BUY',
                      selected: isBuy,
                      activeColor: AppColors.profitColor(theme.brightness),
                      onTap: () => _controller.setSide(OrderSide.buy),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SideTabButton(
                      label: 'SELL',
                      selected: !isBuy,
                      activeColor: AppColors.lossColor(theme.brightness),
                      onTap: () => _controller.setSide(OrderSide.sell),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),

            // Available Wallet Balance & Held Shares Strip
            Obx(() {
              final wallet = _controller.availableWalletBalance;
              final held = _controller.availableHeldQuantity;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Margin: ${CurrencyFormatter.formatINR(wallet)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                    Text(
                      'Held: $held qty',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Quantity Field (Allows typing to test validation errors cleanly)
            Text('Quantity (Market Order)', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              key: const Key('order_quantity_field'),
              controller: _controller.quantityTextController,
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              inputFormatters: [LengthLimitingTextInputFormatter(8)],
              onChanged: _controller.onQuantityChanged,
              decoration: const InputDecoration(
                hintText: 'Enter shares (e.g., 5)',
                suffixText: 'SHARES',
              ),
            ),
            const SizedBox(height: 10),

            // Quick Quantity Chips
            Obx(() {
              final isSell = _controller.side.value == OrderSide.sell;
              final held = _controller.availableHeldQuantity;
              return Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('+1'),
                    onPressed: () => _controller.addQuickQuantity(1),
                  ),
                  ActionChip(
                    label: const Text('+5'),
                    onPressed: () => _controller.addQuickQuantity(5),
                  ),
                  ActionChip(
                    label: const Text('+10'),
                    onPressed: () => _controller.addQuickQuantity(10),
                  ),
                  ActionChip(
                    label: const Text('+50'),
                    onPressed: () => _controller.addQuickQuantity(50),
                  ),
                  if (isSell && held > 0)
                    ActionChip(
                      label: Text('Sell All ($held)'),
                      onPressed: _controller.setMaxSellQuantity,
                    ),
                ],
              );
            }),
            const SizedBox(height: 14),

            // Live Inline Validation Error Banner
            Obx(() {
              final error = _controller.validationError;
              if (error == null) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.error.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            // Real-Time Projected Order Value Summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estimated Order Value',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Obx(() {
                    // Observe rxTick so value updates live with every tick
                    rxTick.value;
                    final value = _controller.projectedOrderValue;
                    return Text(
                      CurrencyFormatter.formatINR(value),
                      style: theme.textTheme.titleLarge,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Primary Submit CTA
            Obx(() {
              final isBuy = _controller.side.value == OrderSide.buy;
              final canSubmit = _controller.canSubmit;
              final btnColor = isBuy
                  ? AppColors.profitColor(theme.brightness)
                  : AppColors.lossColor(theme.brightness);
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  key: const Key('submit_order_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: btnColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: canSubmit ? _handleSubmit : null,
                  child: _controller.isSubmitting.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '${isBuy ? 'BUY' : 'SELL'} ${widget.symbol} AT MARKET',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            letterSpacing: 0.4,
                          ),
                        ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SideTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  const _SideTabButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? activeColor : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? activeColor : theme.dividerColor,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: selected ? Colors.white : theme.textTheme.bodyLarge?.color,
          ),
        ),
      ),
    );
  }
}
