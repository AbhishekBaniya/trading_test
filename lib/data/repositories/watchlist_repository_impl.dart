import 'package:trading_021/data/datasources/local_trading_datasource.dart';
import 'package:trading_021/domain/entities/watchlist_entity.dart';
import 'package:trading_021/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final LocalTradingDataSource _localDataSource;

  WatchlistRepositoryImpl(this._localDataSource);

  @override
  List<WatchlistEntity> getWatchLists() => _localDataSource.getWatchLists();

  @override
  String? getActiveWatchlistId() => _localDataSource.getActiveWatchlistId();

  @override
  Future<void> saveWatchLists(List<WatchlistEntity> watchLists) =>
      _localDataSource.saveWatchLists(watchLists);

  @override
  Future<void> saveActiveWatchlistId(String watchlistId) =>
      _localDataSource.saveActiveWatchlistId(watchlistId);
}
