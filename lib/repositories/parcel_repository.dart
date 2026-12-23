import 'package:flutter/foundation.dart';
import '../models/parcel.dart';
import '../models/delivery_attempt.dart';
import '../storage/storage_service.dart';

class ParcelRepository extends ChangeNotifier {
  final StorageService _storage;
  ParcelRepository(this._storage);

  bool isLoading = false;
  String? error;
  List<Parcel> parcels = [];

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

  List<DeliveryAttempt> attemptsFor(String parcelId) {
    final list = _storage.attempts.values
        .map((m) => DeliveryAttempt.fromJson(Map<String, dynamic>.from(m)))
        .where((a) => a.parcelId == parcelId)
        .toList()
      ..sort((a, b) => b.attemptedAt.compareTo(a.attemptedAt));
    return list;
  }

  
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

    await load(); 
  }
}