import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/parcel.dart';
import '../repositories/parcel_repository.dart';
import 'parcel_detail_page.dart';
import 'sync_status_page.dart';

class ParcelListPage extends StatelessWidget {
  const ParcelListPage({super.key});

  Color _color(ParcelStatus s) {
    switch (s) {
      case ParcelStatus.delivered:
        return Colors.green;
      case ParcelStatus.failed:
      case ParcelStatus.returned:
        return Colors.red;
      case ParcelStatus.outForDelivery:
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ParcelRepository>();

    Widget body;
    if (repo.isLoading && repo.parcels.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (repo.error != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(repo.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<ParcelRepository>().load(),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    } else if (repo.parcels.isEmpty) {
      body = const Center(child: Text('No parcels yet'));
    } else {
      body = ListView.builder(
        itemCount: repo.parcels.length,
        itemBuilder: (context, i) {
          final p = repo.parcels[i];
          return ListTile(
            leading: Icon(Icons.inventory_2, color: _color(p.status)),
            title: Text(p.trackingCode),
            subtitle: Text('${p.recipientLabel}\n${p.status.name}'),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ParcelDetailPage(parcelId: p.id),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
            appBar: AppBar(
        title: const Text('My parcels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync status',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SyncStatusPage()),
            ),
          ),
        ],
      ),
      body: body,
    );
  }
}