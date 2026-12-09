import 'package:decimal/decimal.dart';

class StockSeed {
  final String symbol;
  final String companyName;
  final String sector;
  final Decimal initialPrice;

  const StockSeed({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.initialPrice,
  });
}

class AppConstants {
  AppConstants._();

  static const String appName = '021 Trade';

  /// Initial virtual wallet balance: ₹5,00,000.00
  static final Decimal initialWalletBalance = Decimal.parse('500000.00');

  /// Default tick interval in milliseconds (1000ms = 1 tick/sec per stock)
  static const int defaultTickIntervalMs = 1000;

  /// Stress test tick interval in milliseconds (100ms = 10 ticks/sec per stock = 100 ticks/sec overall)
  static const int stressTickIntervalMs = 100;

  /// Fast tick interval in milliseconds (333ms = ~3 ticks/sec per stock = 30 ticks/sec overall)
  static const int fastTickIntervalMs = 333;

  /// The 10 mandated NSE stocks with realistic baseline prices
  static final List<StockSeed> supportedStocks = <StockSeed>[
    StockSeed(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      sector: 'Energy & Retail',
      initialPrice: Decimal.parse('2950.00'),
    ),
    StockSeed(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services Ltd.',
      sector: 'IT Services',
      initialPrice: Decimal.parse('3890.00'),
    ),
    StockSeed(
      symbol: 'INFY',
      companyName: 'Infosys Ltd.',
      sector: 'IT Services',
      initialPrice: Decimal.parse('1620.00'),
    ),
    StockSeed(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank Ltd.',
      sector: 'Banking',
      initialPrice: Decimal.parse('1680.00'),
    ),
    StockSeed(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank Ltd.',
      sector: 'Banking',
      initialPrice: Decimal.parse('1240.00'),
    ),
    StockSeed(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      sector: 'PSU Banking',
      initialPrice: Decimal.parse('815.00'),
    ),
    StockSeed(
      symbol: 'ITC',
      companyName: 'ITC Ltd.',
      sector: 'FMCG',
      initialPrice: Decimal.parse('475.00'),
    ),
    StockSeed(
      symbol: 'LT',
      companyName: 'Larsen & Toubro Ltd.',
      sector: 'Infrastructure',
      initialPrice: Decimal.parse('3560.00'),
    ),
    StockSeed(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel Ltd.',
      sector: 'Telecom',
      initialPrice: Decimal.parse('1590.00'),
    ),
    StockSeed(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank Ltd.',
      sector: 'Banking',
      initialPrice: Decimal.parse('1180.00'),
    ),
  ];

  static final Map<String, StockSeed> stockBySymbol = {
    for (final stock in supportedStocks) stock.symbol: stock,
  };
}
