import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/sync_queue_item.dart';
import '../repositories/parcel_repository.dart';
import '../storage/storage_service.dart';

/// Sends queued deliveries to the mock API.
///
/// Retry rule: each item is tried up to [maxAttempts] times with
/// exponential backoff (2 s, 4 s, 8 s...). After that it is marked failed.
/// A failed item can be retried by the user from the sync status screen.
///
/// Conflict rule (last-write-wins by updatedAt): if the server answers 409
/// because its copy is newer, the server copy wins. The local parcel is
/// replaced with the server version and the queue item is marked done.
class SyncService extends ChangeNotifier {
  // Android emulator: 10.0.2.2. Real phone: your computer's IPv4 address.
  static String baseUrl = 'http://10.0.2.2:8080';
  static const maxAttempts = 3;
  static const periodicInterval = Duration(minutes: 1);

  final StorageService _storage;
  final ParcelRepository _parcels;
  SyncService(this._storage, this._parcels);

  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _timer;
  bool _online = false;
  bool isSyncing = false;
  final List<String> conflictLog = [];

  bool get isOnline => _online;

  List<SyncQueueItem> get items => _storage.syncQueue.values
      .map((m) => SyncQueueItem.fromJson(Map<String, dynamic>.from(m)))
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get pendingCount => items
      .where((i) =>
          i.status == SyncStatus.pending || i.status == SyncStatus.inProgress)
      .length;
  int get syncedCount => items.where((i) => i.status == SyncStatus.done).length;
  int get failedCount =>
      items.where((i) => i.status == SyncStatus.failed).length;

  bool _hasNetwork(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  Future<void> start() async {
    _online = _hasNetwork(await Connectivity().checkConnectivity());
    debugPrint('[Sync] started online=$_online pending=$pendingCount');
    _sub = Connectivity().onConnectivityChanged.listen((r) {
      final cameOnline = _hasNetwork(r) && !_online;
      _online = _hasNetwork(r);
      notifyListeners();
      if (cameOnline) syncNow();
    });
    _timer = Timer.periodic(periodicInterval, (_) => syncNow());
    syncNow();
  }

  Future<void> _save(SyncQueueItem i) async {
    await _storage.syncQueue.put(i.id, i.toJson());
    notifyListeners();
  }

  SyncQueueItem _copy(SyncQueueItem i,
          {int? retryCount, SyncStatus? status}) =>
      SyncQueueItem(
        id: i.id,
        entityType: i.entityType,
        entityId: i.entityId,
        action: i.action,
        payloadJson: i.payloadJson,
        createdAt: i.createdAt,
        retryCount: retryCount ?? i.retryCount,
        status: status ?? i.status,
      );

  /// Puts failed items back in the queue (used by the Retry button).
  Future<void> retryFailed() async {
    for (final i in items.where((i) => i.status == SyncStatus.failed)) {
      await _save(_copy(i, retryCount: 0, status: SyncStatus.pending));
    }
    await syncNow();
  }

  Future<void> syncNow() async {
    if (isSyncing) return;
    if (!_online) {
      debugPrint('[Sync] offline, skipping');
      return;
    }
    final todo = items
        .where((i) => i.status == SyncStatus.pending)
        .toList()
        .reversed // oldest first
        .toList();
    if (todo.isEmpty) return;

    isSyncing = true;
    notifyListeners();
    for (final item in todo) {
      await _process(item);
    }
    isSyncing = false;
    notifyListeners();
  }

  Future<void> _process(SyncQueueItem item) async {
    var current = _copy(item, status: SyncStatus.inProgress);
    await _save(current);

    while (current.retryCount < maxAttempts) {
      final attempt = current.retryCount + 1;
      debugPrint('[Sync] ${item.id} attempt $attempt/$maxAttempts');
      try {
        final res = await http
            .post(
              Uri.parse('$baseUrl/deliveries'),
              headers: {'Content-Type': 'application/json'},
              body: item.payloadJson,
            )
            .timeout(const Duration(seconds: 8));

        if (res.statusCode == 200 || res.statusCode == 201) {
          debugPrint('[Sync] ${item.id} SUCCESS');
          await _save(_copy(current, status: SyncStatus.done));
          return;
        }

        if (res.statusCode == 409) {
          // Conflict: the server copy is newer, so the server wins.
          final server = (jsonDecode(res.body) as Map)['server']
              as Map<String, dynamic>;
          debugPrint('[Sync] ${item.id} CONFLICT: server is newer, server wins');
          conflictLog.add('${item.entityId}: server copy was newer, kept server');
          await _parcels.applyServerParcel(server);
          await _save(_copy(current, status: SyncStatus.done));
          return;
        }
        debugPrint('[Sync] ${item.id} FAILED status ${res.statusCode}');
      } catch (e) {
        debugPrint('[Sync] ${item.id} FAILED error: $e');
      }

      current = _copy(current, retryCount: attempt, status: SyncStatus.inProgress);
      await _save(current);

      if (current.retryCount < maxAttempts) {
        final wait = Duration(seconds: 1 << current.retryCount); // 2, 4, 8
        debugPrint('[Sync] ${item.id} retry in ${wait.inSeconds}s (backoff)');
        await Future.delayed(wait);
      }
    }

    debugPrint('[Sync] ${item.id} marked FAILED after $maxAttempts attempts');
    await _save(_copy(current, status: SyncStatus.failed));
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}