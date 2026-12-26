import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/parcel_list_page.dart';
import 'repositories/parcel_repository.dart';
import 'services/sync_service.dart';
import 'storage/app_storage.dart';
import 'storage/sample_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await openAppStorage();
  await seedSampleData(storage);

  final repo = ParcelRepository(storage);
  await repo.load();

  final sync = SyncService(storage, repo);
  sync.start(); // background, not awaited

  runApp(MyApp(repository: repo, syncService: sync));
}

class MyApp extends StatelessWidget {
  final ParcelRepository repository;
  final SyncService syncService;
  const MyApp({super.key, required this.repository, required this.syncService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider.value(value: syncService),
      ],
      child: MaterialApp(
        title: 'SwiftBox Rider',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
          useMaterial3: true,
        ),
        home: const ParcelListPage(),
      ),
    );
  }
}