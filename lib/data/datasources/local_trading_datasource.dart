import 'package:decimal/decimal.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/constants/storage_keys_constants.dart';
import 'package:trading_021/core/services/local_storage_service.dart';
import 'package:trading_021/data/models/holding_model.dart';
import 'package:trading_021/data/models/trade_order_model.dart';
import 'package:trading_021/data/models/watchlist_model.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/domain/entities/order_entity.dart';
import 'package:trading_021/domain/entities/watchlist_entity.dart';

class LocalTradingDataSource {
  final LocalStorageService _storage;

  LocalTradingDataSource(this._storage);

  List<WatchlistEntity> getWatchLists() {
    final raw = _storage.getString(StorageKeys.watchLists);
    if (raw == null || raw.isEmpty) {
      return <WatchlistEntity>[
        const WatchlistEntity(
          id: 'wl_default_1',
          name: 'Nifty Core',
          symbols: <String>['RELIANCE', 'TCS', 'HDFCBANK', 'INFY', 'ICICIBANK'],
        ),
        const WatchlistEntity(
          id: 'wl_default_2',
          name: 'Momentum',
          symbols: <String>['SBIN', 'BHARTIARTL', 'LT', 'ITC', 'AXISBANK'],
        ),
      ];
    }
    try {
      return WatchlistModel.decodeList(raw);
    } catch (_) {
      return <WatchlistEntity>[];
    }
  }

  Future<void> saveWatchLists(List<WatchlistEntity> watchLists) async {
    await _storage.setString(
      StorageKeys.watchLists,
      WatchlistModel.encodeList(watchLists),
    );
  }

  String? getActiveWatchlistId() {
    return _storage.getString(StorageKeys.activeWatchlistId);
  }

  Future<void> saveActiveWatchlistId(String id) async {
    await _storage.setString(StorageKeys.activeWatchlistId, id);
  }

  Decimal getWalletBalance() {
    final raw = _storage.getString(StorageKeys.walletBalance);
    if (raw == null || raw.isEmpty) {
      return AppConstants.initialWalletBalance;
    }
    return Decimal.tryParse(raw) ?? AppConstants.initialWalletBalance;
  }

  Future<void> saveWalletBalance(Decimal balance) async {
    await _storage.setString(StorageKeys.walletBalance, balance.toString());
  }

  List<HoldingEntity> getHoldings() {
    final raw = _storage.getString(StorageKeys.holdings);
    if (raw == null || raw.isEmpty) return <HoldingEntity>[];
    try {
      return HoldingModel.decodeList(raw);
    } catch (_) {
      return <HoldingEntity>[];
    }
  }

  Future<void> saveHoldings(List<HoldingEntity> holdings) async {
    await _storage.setString(
      StorageKeys.holdings,
      HoldingModel.encodeList(holdings),
    );
  }

  List<TradeOrderEntity> getOrderHistory() {
    final raw = _storage.getString(StorageKeys.orders);
    if (raw == null || raw.isEmpty) return <TradeOrderEntity>[];
    try {
      return TradeOrderModel.decodeList(raw);
    } catch (_) {
      return <TradeOrderEntity>[];
    }
  }

  Future<void> saveOrderHistory(List<TradeOrderEntity> orders) async {
    await _storage.setString(
      StorageKeys.orders,
      TradeOrderModel.encodeList(orders),
    );
  }

  Future<void> resetAccount() async {
    await _storage.remove(StorageKeys.walletBalance);
    await _storage.remove(StorageKeys.holdings);
    await _storage.remove(StorageKeys.orders);
  }
}
