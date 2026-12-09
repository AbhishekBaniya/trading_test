import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/controllers/theme_controller.dart';
import 'package:trading_021/presentation/pages/holdings_page.dart';
import 'package:trading_021/presentation/pages/market_overview_page.dart';
import 'package:trading_021/presentation/pages/order_history_page.dart';
import 'package:trading_021/presentation/pages/watchlist_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    MarketOverviewPage(),
    WatchlistPage(),
    HoldingsPage(),
    OrderHistoryPage(),
  ];

  static const List<String> _titles = <String>[
    'Market Live',
    'Watchlists',
    'Holdings',
    'Order Book',
  ];

  void _showThemeSelector(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance Theme',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final current = themeController.themeMode.value;
                  return Column(
                    children: [
                      RadioListTile<ThemeMode>(
                        title: const Text('System Default'),
                        value: ThemeMode.system,
                        groupValue: current,
                        onChanged: (val) {
                          if (val != null) themeController.setThemeMode(val);
                          Navigator.pop(ctx);
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Light Mode'),
                        value: ThemeMode.light,
                        groupValue: current,
                        onChanged: (val) {
                          if (val != null) themeController.setThemeMode(val);
                          Navigator.pop(ctx);
                        },
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Dark Mode (OLED)'),
                        value: ThemeMode.dark,
                        groupValue: current,
                        onChanged: (val) {
                          if (val != null) themeController.setThemeMode(val);
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmResetAccount(BuildContext context) async {
    final portfolioController = Get.find<PortfolioController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Demo Wallet?'),
        content: const Text(
          'This will restore your virtual wallet balance to ₹5,00,000.00 and clear all holdings and order history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await portfolioController.resetDemoAccount();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo account reset to ₹5,00,000.00')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '021',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(_titles[_selectedIndex]),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch Theme',
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => _showThemeSelector(context),
          ),
          PopupMenuButton<String>(
            tooltip: 'More Options',
            onSelected: (value) {
              if (value == 'reset') {
                _confirmResetAccount(context);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.refresh_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Reset Demo Balance'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_rounded),
            label: 'Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border_rounded),
            activeIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline_rounded),
            activeIcon: Icon(Icons.pie_chart_rounded),
            label: 'Holdings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
