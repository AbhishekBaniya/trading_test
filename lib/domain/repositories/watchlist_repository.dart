import 'package:trading_021/domain/entities/watchlist_entity.dart';

abstract class WatchlistRepository {
  List<WatchlistEntity> getWatchLists();
  String? getActiveWatchlistId();
  Future<void> saveWatchLists(List<WatchlistEntity> watchLists);
  Future<void> saveActiveWatchlistId(String watchlistId);
}
