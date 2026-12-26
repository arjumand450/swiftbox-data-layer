## Screens (Task 2)

| Screen | File | How to reach it |
|---|---|---|
| Parcel list | `lib/pages/parcel_list_page.dart` | Opens when the app starts |
| Parcel detail | `lib/pages/parcel_detail_page.dart` | Tap a parcel in the list |
| Delivery form | `lib/pages/delivery_form_page.dart` | Tap "Record delivery" on the detail screen |

- State is managed with Provider (`ParcelRepository`). Saving a delivery updates Hive and the list at once.
- Each screen handles loading, empty and error states.
- On first start the app fills Hive with generated sample parcels (no real data).

### Validation rules
- Delivery status is required.
- "Delivered" needs a recipient name and a photo or signature placeholder.
- Other outcomes need a note explaining why.
- Name: 2 to 60 characters. Notes: up to 300 characters.

### Test steps
1. Run `flutter run -t lib/main.dart`.
2. Open a parcel, tap "Record delivery", save with empty fields and read the errors.
3. Fill the form and save. The status changes in the list.
4. Restart the app. The saved status is still there.

## Sync queue (Task 3)

Saving a delivery writes the attempt and parcel to Hive and adds an item to the `sync_queue_v1` box.
`SyncService` (`lib/services/sync_service.dart`) sends pending items to the mock API when the app is online,
every minute, and when the network comes back.

### Retry rule
Each item is tried up to 3 times with exponential backoff (2 s, 4 s). After that it is marked **failed**.
The Retry failed button on the sync status screen puts failed items back in the queue.

### Conflict rule
Last-write-wins by `updatedAt`. If the server copy of a parcel has a newer `updatedAt` than the delivery being sent,
the server answers 409, the **server version wins**, the local parcel is replaced with it, and the queue item is marked synced.
The conflict is listed on the sync status screen.

### Run the mock API
```
dart run bin/mock_server.dart
```
Android emulator reaches it at `http://10.0.2.2:8080`. On a real phone, set `baseUrl` in
`lib/services/sync_service.dart` to your computer's IPv4 address.

### Test a failed sync
1. Start the server in failure mode: `dart run bin/mock_server.dart --fail`
2. Save a delivery. After 3 attempts with backoff the item shows as **failed** on the sync status screen.
3. Restart the server without `--fail` and press **Retry failed**. The item becomes **synced**.

### Test a conflict
Plant a newer server copy, then save a delivery for that parcel:
```
curl.exe -X PUT http://localhost:8080/_seed/P0001 -H "Content-Type: application/json" -d "{\"parcelId\":\"P0001\",\"status\":\"delivered\",\"outcome\":\"delivered\",\"note\":\"server\",\"updatedAt\":\"2099-01-01T00:00:00.000\"}"
```