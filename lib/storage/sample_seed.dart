import 'dart:math';
import '../models/rider.dart';
import '../models/parcel.dart';
import '../models/delivery_attempt.dart';
import 'storage_service.dart';

/// unless [force] is true. No real names or personal data.
Future<void> seedSampleData(
  StorageService storage, {
  int riderCount = 5,
  int parcelCount = 30,
  bool force = false,
}) async {
  if (!force && storage.parcels.isNotEmpty) return;

  final rnd = Random(42);
  await storage.riders.clear();
  await storage.parcels.clear();
  await storage.attempts.clear();

  final now = DateTime.now();
  final riderIds = <String>[];
  for (var i = 1; i <= riderCount; i++) {
    final id = 'R${i.toString().padLeft(3, '0')}';
    riderIds.add(id);
    await storage.riders.put(
      id,
      Rider(
        id: id,
        name: 'Rider ${i.toString().padLeft(3, '0')} (generated)',
        phone: '0000-000${i.toString().padLeft(4, '0')}',
      ).toJson(),
    );
  }

  var attemptNo = 1;
  for (var i = 1; i <= parcelCount; i++) {
    final id = 'P${i.toString().padLeft(4, '0')}';
    final created = now.subtract(Duration(hours: rnd.nextInt(72) + 1));
    const open = [
      ParcelStatus.assigned,
      ParcelStatus.outForDelivery,
      ParcelStatus.assigned,
      ParcelStatus.outForDelivery,
      ParcelStatus.delivered,
      ParcelStatus.failed,
    ];
    final status = open[rnd.nextInt(open.length)];
    final parcel = Parcel(
      id: id,
      trackingCode: 'SBX-GEN-${i.toString().padLeft(6, '0')}',
      riderId: riderIds[rnd.nextInt(riderIds.length)],
      status: status,
      recipientLabel: 'Recipient ${i.toString().padLeft(3, '0')} (generated)',
      addressLabel: 'Sample Address ${i.toString().padLeft(3, '0')} (generated)',
      createdAt: created,
      updatedAt: created.add(Duration(minutes: rnd.nextInt(180))),
    );
    await storage.parcels.put(id, parcel.toJson());

    if (status == ParcelStatus.delivered || status == ParcelStatus.failed) {
      final aid = 'A${attemptNo.toString().padLeft(4, '0')}';
      attemptNo++;
      await storage.attempts.put(
        aid,
        DeliveryAttempt(
          id: aid,
          parcelId: id,
          attemptedAt: parcel.updatedAt,
          outcome: status == ParcelStatus.delivered
              ? AttemptOutcome.delivered
              : AttemptOutcome.recipientAbsent,
          note: 'Generated sample attempt',
        ).toJson(),
      );
    }
  }
}