import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/domain/entities/stock_tick_entity.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';

/// Displays a single stock row with isolated reactive price updates and a brief
/// green/red flash animation whenever the stock's LTP changes.
class PriceFlashTileWidget extends StatefulWidget {
  final String symbol;
  final VoidCallback onTap;
  final Widget? trailingWidget;
  final bool showDragHandle;
  final int? dragIndex;

  const PriceFlashTileWidget({
    super.key,
    required this.symbol,
    required this.onTap,
    this.trailingWidget,
    this.showDragHandle = false,
    this.dragIndex,
  });

  @override
  State<PriceFlashTileWidget> createState() => _PriceFlashTileState();
}

class _PriceFlashTileState extends State<PriceFlashTileWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flashController;
  late final MarketController _marketController;
  Worker? _tickWorker;
  TickDirection _lastFlashDirection = TickDirection.neutral;

  @override
  void initState() {
    super.initState();
    _marketController = Get.find<MarketController>();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );

    final rxTick = _marketController.observeTick(widget.symbol);
    _tickWorker = ever<StockTickEntity>(rxTick, (tick) {
      if (!mounted) return;
      if (tick.direction != TickDirection.neutral) {
        _lastFlashDirection = tick.direction;
        _flashController.forward(from: 0.0);
      }
    });
  }

  @override
  void dispose() {
    _tickWorker?.dispose();
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final rxTick = _marketController.observeTick(widget.symbol);
    final initialTick = rxTick.value;

    return AnimatedBuilder(
      animation: _flashController,
      builder: (context, child) {
        final progress = 1.0 - _flashController.value;
        Color flashBg = Colors.transparent;
        if (progress > 0 && _lastFlashDirection != TickDirection.neutral) {
          final baseColor = _lastFlashDirection == TickDirection.up
              ? AppColors.flashUpColor(brightness)
              : AppColors.flashDownColor(brightness);
          flashBg = baseColor.withValues(alpha: baseColor.a * progress);
        }

        return Material(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: flashBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: child,
            ),
          ),
        );
      },
      child: Row(
        children: [
          if (widget.showDragHandle && widget.dragIndex != null) ...[
            ReorderableDragStartListener(
              index: widget.dragIndex!,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: 20,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ),
          ],
          // Left: Static Symbol, Sector & Company Name (never needs rebuild on ticks)
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      initialTick.symbol,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'NSE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  initialTick.companyName,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Right: Granular Obx observing ONLY this symbol's live price & change
          Expanded(
            flex: 4,
            child: Obx(() {
              final tick = rxTick.value;
              final isUp = tick.isPositive;
              final statusColor = isUp
                  ? AppColors.profitColor(brightness)
                  : AppColors.lossColor(brightness);

              final directionIcon = tick.direction == TickDirection.up
                  ? Icons.arrow_drop_up_rounded
                  : (tick.direction == TickDirection.down
                        ? Icons.arrow_drop_down_rounded
                        : Icons.remove);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(directionIcon, size: 20, color: statusColor),
                      Text(
                        CurrencyFormatter.formatINR(tick.ltp),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${CurrencyFormatter.formatSignedINR(tick.change)} (${CurrencyFormatter.formatPercentage(tick.changePercent)})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }),
          ),
          if (widget.trailingWidget != null) ...[
            const SizedBox(width: 6),
            widget.trailingWidget!,
          ],
        ],
      ),
    );
  }
}
