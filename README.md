# SwiftBox Data Layer

Offline data layer for the SwiftBox rider app: models, Hive storage and a sample data generator. No screens yet.

**All sample data is generated.** Names look like `Rider 001 (generated)` and `Recipient 014 (generated)`. Phones and addresses are placeholders. There is no real or personal data.

## Data model

| Model | Fields |
|---|---|
| Rider | id, name, phone, isGenerated |
| Parcel | id, trackingCode, riderId, status, recipientLabel, addressLabel, createdAt, updatedAt, isGenerated |
| DeliveryAttempt | id, parcelId, attemptedAt, outcome, note, isGenerated |
| SyncQueueItem | id, entityType, entityId, action, payloadJson, createdAt, retryCount, status |

- `ParcelStatus`: created, assigned, outForDelivery, delivered, failed, returned
- `AttemptOutcome`: delivered, recipientAbsent, addressNotFound, refused
- `SyncStatus`: pending, inProgress, failed, done

```
Rider 1---* Parcel 1---* DeliveryAttempt
              \
               * SyncQueueItem (entityType + entityId points to a parcel or attempt)
```

## Hive boxes

| Box | Holds |
|---|---|
| `riders_v1` | riders, key = rider id |
| `parcels_v1` | parcels, key = parcel id |
| `attempts_v1` | delivery attempts |
| `sync_queue_v1` | changes waiting to sync |
| `meta` | `schemaVersion` |

Boxes store JSON maps from `toJson()`. The `_v1` suffix allows a later `_v2` migration. Boxes are opened in `lib/storage/storage_service.dart`.

## Architecture decision
See [docs/ADR-001-local-first-hive-json.md](docs/ADR-001-local-first-hive-json.md).

## Run the generator

```
flutter pub get
dart run bin/generate_sample_data.dart
```

Optional counts: `dart run bin/generate_sample_data.dart 8 50` (8 riders, 50 parcels).
It writes to the local `hive_data/` folder (ignored by git) and prints how many riders, parcels and attempts were saved. The random seed is fixed, so the data is the same each run.