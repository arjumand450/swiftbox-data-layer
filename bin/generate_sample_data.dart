import 'dart:io';
import 'dart:math';
import 'package:swiftbox_data_layer/models/rider.dart';
import 'package:swiftbox_data_layer/models/parcel.dart';
import 'package:swiftbox_data_layer/models/delivery_attempt.dart';
import 'package:swiftbox_data_layer/storage/storage_service.dart';


Future<void> main(List<String> args) async {
  final riderCount = args.isNotEmpty ? int.parse(args[0]) : 5;
  final parcelCount = args.length > 1 ? int.parse(args[1]) : 30;
  final rnd = Random(42); 
  final storage = StorageService();
  await storage.initAt(Directory('hive_data').absolute.path);

  
  await storage.riders.clear();
  await storage.parcels.clear();
  await storage.attempts.clear();

  final now = DateTime.now();

  final riderIds = <String>[];
  for (var i = 1; i <= riderCount; i++) {
    final id = 'R${i.toString().padLeft(3, '0')}';
    riderIds.add(id);
    final rider = Rider(
      id: id,
      name: 'Rider ${i.toString().padLeft(3, '0')} (generated)',
      phone: '0000-000${i.toString().padLeft(4, '0')}',
    );
    await storage.riders.put(id, rider.toJson());
  }

  var attemptNo = 1;
  for (var i = 1; i <= parcelCount; i++) {
    final id = 'P${i.toString().padLeft(4, '0')}';
    final created = now.subtract(Duration(hours: rnd.nextInt(72) + 1));
    final status = ParcelStatus.values[rnd.nextInt(ParcelStatus.values.length)];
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

    if (status == ParcelStatus.delivered ||
        status == ParcelStatus.failed ||
        status == ParcelStatus.returned) {
      final aid = 'A${attemptNo.toString().padLeft(4, '0')}';
      attemptNo++;
      final outcome = status == ParcelStatus.delivered
          ? AttemptOutcome.delivered
          : AttemptOutcome.values[1 + rnd.nextInt(3)];
      final attempt = DeliveryAttempt(
        id: aid,
        parcelId: id,
        attemptedAt: parcel.updatedAt,
        outcome: outcome,
        note: 'Generated sample attempt',
      );
      await storage.attempts.put(aid, attempt.toJson());
    }
  }

  print('Generated sample data (no real people):');
  print('  riders:   ${storage.riders.length}');
  print('  parcels:  ${storage.parcels.length}');
  print('  attempts: ${storage.attempts.length}');
  await storage.close();
}