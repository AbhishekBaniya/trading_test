import 'package:get/get.dart';
import 'package:trading_021/domain/entities/watchlist_entity.dart';
import 'package:trading_021/domain/repositories/watchlist_repository.dart';

class WatchlistController extends GetxController {
  final WatchlistRepository _watchlistRepository;

  WatchlistController(this._watchlistRepository);

  final RxList<WatchlistEntity> watchLists = <WatchlistEntity>[].obs;
  final RxString activeWatchlistId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadWatchLists();
  }

  void _loadWatchLists() {
    final loaded = _watchlistRepository.getWatchLists();
    watchLists.assignAll(loaded);

    final savedActiveId = _watchlistRepository.getActiveWatchlistId();
    if (savedActiveId != null && watchLists.any((w) => w.id == savedActiveId)) {
      activeWatchlistId.value = savedActiveId;
    } else if (watchLists.isNotEmpty) {
      activeWatchlistId.value = watchLists.first.id;
    }
  }

  WatchlistEntity? get activeWatchlist {
    if (watchLists.isEmpty) return null;
    return watchLists.firstWhereOrNull(
          (w) => w.id == activeWatchlistId.value,
        ) ??
        watchLists.first;
  }

  Future<void> selectWatchlist(String id) async {
    activeWatchlistId.value = id;
    await _watchlistRepository.saveActiveWatchlistId(id);
  }

  Future<String?> createWatchlist(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty) return 'Watchlist name cannot be empty';
    if (name.length > 24) return 'Name must be 24 characters or fewer';
    if (watchLists.any((w) => w.name.toLowerCase() == name.toLowerCase())) {
      return 'A watchlist with this name already exists';
    }

    final newWl = WatchlistEntity(
      id: 'wl_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      symbols: const <String>[],
    );
    watchLists.add(newWl);
    activeWatchlistId.value = newWl.id;

    await _watchlistRepository.saveWatchLists(watchLists);
    await _watchlistRepository.saveActiveWatchlistId(newWl.id);
    return null;
  }

  Future<String?> renameWatchlist(String id, String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty) return 'Watchlist name cannot be empty';
    if (name.length > 24) return 'Name must be 24 characters or fewer';
    if (watchLists.any(
      (w) => w.id != id && w.name.toLowerCase() == name.toLowerCase(),
    )) {
      return 'A watchlist with this name already exists';
    }

    final idx = watchLists.indexWhere((w) => w.id == id);
    if (idx == -1) return 'Watchlist not found';

    watchLists[idx] = watchLists[idx].copyWith(name: name);
    await _watchlistRepository.saveWatchLists(watchLists);
    return null;
  }

  Future<String?> deleteWatchlist(String id) async {
    if (watchLists.length <= 1) {
      return 'At least one watchlist must remain';
    }
    watchLists.removeWhere((w) => w.id == id);
    if (activeWatchlistId.value == id && watchLists.isNotEmpty) {
      activeWatchlistId.value = watchLists.first.id;
      await _watchlistRepository.saveActiveWatchlistId(activeWatchlistId.value);
    }
    await _watchlistRepository.saveWatchLists(watchLists);
    return null;
  }

  Future<void> toggleStockInActiveWatchlist(String symbol) async {
    final current = activeWatchlist;
    if (current == null) return;

    final updatedSymbols = List<String>.from(current.symbols);
    if (updatedSymbols.contains(symbol)) {
      updatedSymbols.remove(symbol);
    } else {
      updatedSymbols.add(symbol);
    }

    final idx = watchLists.indexWhere((w) => w.id == current.id);
    if (idx != -1) {
      watchLists[idx] = current.copyWith(symbols: updatedSymbols);
      await _watchlistRepository.saveWatchLists(watchLists);
    }
  }

  Future<void> removeStockFromWatchlist(
    String watchlistId,
    String symbol,
  ) async {
    final idx = watchLists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;

    final current = watchLists[idx];
    final updatedSymbols = List<String>.from(current.symbols)..remove(symbol);
    watchLists[idx] = current.copyWith(symbols: updatedSymbols);
    await _watchlistRepository.saveWatchLists(watchLists);
  }

  Future<void> reorderStocks(
    String watchlistId,
    int oldIndex,
    int newIndex,
  ) async {
    final idx = watchLists.indexWhere((w) => w.id == watchlistId);
    if (idx == -1) return;

    final current = watchLists[idx];
    final updated = List<String>.from(current.symbols);
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    watchLists[idx] = current.copyWith(symbols: updated);
    await _watchlistRepository.saveWatchLists(watchLists);
  }
}
