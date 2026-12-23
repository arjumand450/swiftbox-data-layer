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