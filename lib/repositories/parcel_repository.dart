import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/parcel.dart';
import '../models/delivery_attempt.dart';
import '../models/sync_queue_item.dart';
import '../storage/storage_service.dart';

class ParcelRepository extends ChangeNotifier {
  final StorageService _storage;
  ParcelRepository(this._storage);

  bool isLoading = false;
  String? error;
  List<Parcel> parcels = [];

  /// Reads all parcels from Hive, newest first.
  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      parcels = _storage.parcels.values
          .map((m) => Parcel.fromJson(Map<String, dynamic>.from(m)))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      error = 'Could not load parcels: $e';
    }
    isLoading = false;
    notifyListeners();
  }

  /// Attempts made for one parcel, newest first.
  List<DeliveryAttempt> attemptsFor(String parcelId) {
    final list = _storage.attempts.values
        .map((m) => DeliveryAttempt.fromJson(Map<String, dynamic>.from(m)))
        .where((a) => a.parcelId == parcelId)
        .toList()
      ..sort((a, b) => b.attemptedAt.compareTo(a.attemptedAt));
    return list;
  }

  /// Saves a delivery attempt, updates the parcel status in Hive,
  /// and queues the change for the sync worker.
  Future<void> saveDelivery({
    required Parcel parcel,
    required ParcelStatus newStatus,
    required AttemptOutcome outcome,
    required String note,
  }) async {
    final now = DateTime.now();
    final aid = 'A${now.microsecondsSinceEpoch}';

    final attempt = DeliveryAttempt(
      id: aid,
      parcelId: parcel.id,
      attemptedAt: now,
      outcome: outcome,
      note: note,
      isGenerated: false,
    );
    await _storage.attempts.put(aid, attempt.toJson());

    final updated = parcel.copyWith(status: newStatus, updatedAt: now);
    await _storage.parcels.put(parcel.id, updated.toJson());

    // Queue this change so the sync worker can send it to the server.
    final qid = 'Q${now.microsecondsSinceEpoch}';
    final item = SyncQueueItem(
      id: qid,
      entityType: 'delivery',
      entityId: parcel.id,
      action: 'create',
      payloadJson: jsonEncode({
        'parcelId': parcel.id,
        'status': newStatus.name,
        'outcome': outcome.name,
        'note': note,
        'updatedAt': updated.updatedAt.toIso8601String(),
      }),
      createdAt: now,
    );
    await _storage.syncQueue.put(qid, item.toJson());

    await load(); // list updates without restarting the app
  }

  /// Called by the sync service when the server copy wins:
  /// replaces the local parcel with the server's version.
  Future<void> applyServerParcel(Map<String, dynamic> serverPayload) async {
    final id = serverPayload['parcelId'] as String;
    final raw = _storage.parcels.get(id);
    if (raw == null) return;
    final local = Parcel.fromJson(Map<String, dynamic>.from(raw));
    final updated = local.copyWith(
      status: ParcelStatus.values.byName(serverPayload['status'] as String),
      updatedAt: DateTime.parse(serverPayload['updatedAt'] as String),
    );
    await _storage.parcels.put(id, updated.toJson());
    await load();
  }
}