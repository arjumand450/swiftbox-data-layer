import 'package:hive_flutter/hive_flutter.dart';
import 'storage_service.dart';

Future<StorageService> openAppStorage() async {
  await Hive.initFlutter();
  final s = StorageService();
  await s.openBoxes();
  return s;
}