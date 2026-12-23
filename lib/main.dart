import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/parcel_list_page.dart';
import 'repositories/parcel_repository.dart';
import 'storage/app_storage.dart';
import 'storage/sample_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await openAppStorage();
  
  await seedSampleData(storage);

  final repo = ParcelRepository(storage);
  await repo.load();

  runApp(MyApp(repository: repo));
}

class MyApp extends StatelessWidget {
  final ParcelRepository repository;
  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: repository,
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