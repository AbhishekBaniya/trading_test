import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/utils/responsive_helper.dart';
import 'package:trading_021/domain/entities/watchlist_entity.dart';
import 'package:trading_021/presentation/controllers/watchlist_controller.dart';
import 'package:trading_021/presentation/pages/order_ticket_sheet.dart';
import 'package:trading_021/presentation/widgets/empty_state_widget.dart';
import 'package:trading_021/presentation/widgets/price_flash_tile.dart';
import 'package:trading_021/presentation/widgets/price_flash_tile_widget.dart';
import 'package:trading_021/presentation/widgets/stock_picker_sheet.dart';
import 'package:trading_021/presentation/widgets/stock_picker_sheet_widget.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  Future<void> _showCreateWatchlistDialog(
    BuildContext context,
    WatchlistController controller,
  ) async {
    final textController = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('New Watchlist'),
              content: TextField(
                controller: textController,
                autofocus: true,
                maxLength: 24,
                decoration: InputDecoration(
                  labelText: 'Watchlist Name',
                  hintText: 'e.g., Banking Picks',
                  errorText: errorText,
                ),
                onSubmitted: (_) async {
                  final err = await controller.createWatchlist(
                    textController.text,
                  );
                  if (err != null) {
                    setState(() => errorText = err);
                  } else if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final err = await controller.createWatchlist(
                      textController.text,
                    );
                    if (err != null) {
                      setState(() => errorText = err);
                    } else if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
    textController.dispose();
  }

  Future<void> _showRenameWatchlistDialog(
    BuildContext context,
    WatchlistController controller,
    WatchlistEntity watchlist,
  ) async {
    final textController = TextEditingController(text: watchlist.name);
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Rename Watchlist'),
              content: TextField(
                controller: textController,
                autofocus: true,
                maxLength: 24,
                decoration: InputDecoration(
                  labelText: 'Watchlist Name',
                  errorText: errorText,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final err = await controller.renameWatchlist(
                      watchlist.id,
                      textController.text,
                    );
                    if (err != null) {
                      setState(() => errorText = err);
                    } else if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    textController.dispose();
  }

  Future<void> _confirmDeleteWatchlist(
    BuildContext context,
    WatchlistController controller,
    WatchlistEntity watchlist,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${watchlist.name}"?'),
        content: const Text(
          'This watchlist and its saved stock order will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final err = await controller.deleteWatchlist(watchlist.id);
      if (err != null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WatchlistController>();
    final theme = Theme.of(context);
    final hPad = ResponsiveHelper.horizontalPadding(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.maxContentWidth(context),
        ),
        child: Column(
          children: [
            // Horizontal Watchlist Tabs + Create Button
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() {
                      final all = controller.watchLists;
                      final activeId = controller.activeWatchlistId.value;
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: all.map((wl) {
                            final isSelected = wl.id == activeId;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  '${wl.name} (${wl.symbols.length})',
                                ),
                                selected: isSelected,
                                onSelected: (_) =>
                                    controller.selectWatchlist(wl.id),
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Create Watchlist',
                    icon: const Icon(Icons.playlist_add_rounded),
                    onPressed: () =>
                        _showCreateWatchlistDialog(context, controller),
                  ),
                ],
              ),
            ),

            // Active Watchlist Action Toolbar (Add Stocks, Rename, Delete)
            Obx(() {
              final active = controller.activeWatchlist;
              if (active == null) return const SizedBox.shrink();

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Drag handle to reorder • Tap to trade',
                      style: theme.textTheme.labelSmall,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: () => StockPickerSheet.show(context),
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          label: const Text('Add Stocks'),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Watchlist Options',
                          onSelected: (action) {
                            if (action == 'rename') {
                              _showRenameWatchlistDialog(
                                context,
                                controller,
                                active,
                              );
                            } else if (action == 'delete') {
                              _confirmDeleteWatchlist(
                                context,
                                controller,
                                active,
                              );
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem<String>(
                              value: 'rename',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('Rename Watchlist'),
                                ],
                              ),
                            ),
                            if (controller.watchLists.length > 1)
                              const PopupMenuItem<String>(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline, size: 18),
                                    SizedBox(width: 8),
                                    Text('Delete Watchlist'),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            // Reorderable Stock List or Empty State
            Expanded(
              child: Obx(() {
                final active = controller.activeWatchlist;
                if (active == null || active.symbols.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.bookmark_add_outlined,
                    title: 'Watchlist is Empty',
                    subtitle: 'Add stocks from the 10 NSE symbols to track live prices and trade with one tap.',
                    actionLabel: 'Add Stocks',
                    onAction: () => StockPickerSheet.show(context),
                  );
                }
                final symbols = active.symbols;
                return ReorderableListView.builder(
                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                  buildDefaultDragHandles: false,
                  itemCount: symbols.length,
                  onReorder: (oldIndex, newIndex) =>
                      controller.reorderStocks(active.id, oldIndex, newIndex),
                  itemBuilder: (context, index) {
                    final symbol = symbols[index];
                    // Key combines watchlist ID + symbol so live ticks remain strictly bound after reorder
                    return Padding(
                      key: ValueKey('wl_${active.id}_$symbol'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: PriceFlashTileWidget(
                        symbol: symbol,
                        showDragHandle: true,
                        dragIndex: index,
                        onTap: () =>
                            OrderTicketSheet.show(context, symbol: symbol),
                        trailingWidget: IconButton(
                          tooltip: 'Remove from watchlist',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => controller.removeStockFromWatchlist(
                            active.id,
                            symbol,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
