import 'package:hive/hive.dart';

class StorageService {
  static const schemaVersion = 1;

  static const ridersBoxName = 'riders_v1';
  static const parcelsBoxName = 'parcels_v1';
  static const attemptsBoxName = 'attempts_v1';
  static const syncQueueBoxName = 'sync_queue_v1';
  static const metaBoxName = 'meta';

  late final Box<Map> riders;
  late final Box<Map> parcels;
  late final Box<Map> attempts;
  late final Box<Map> syncQueue;
  late final Box meta;

  Future<void> initAt(String path) async {
    Hive.init(path);
    await openBoxes();
  }

  Future<void> openBoxes() async {
    riders = await Hive.openBox<Map>(ridersBoxName);
    parcels = await Hive.openBox<Map>(parcelsBoxName);
    attempts = await Hive.openBox<Map>(attemptsBoxName);
    syncQueue = await Hive.openBox<Map>(syncQueueBoxName);
    meta = await Hive.openBox(metaBoxName);

    final stored = meta.get('schemaVersion');
    if (stored == null) {
      await meta.put('schemaVersion', schemaVersion);
    } else if (stored != schemaVersion) {
      throw StateError('Unsupported schema version: $stored');
    }
  }

  Future<void> close() => Hive.close();
}