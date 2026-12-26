import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sync_queue_item.dart';
import '../services/sync_service.dart';

class SyncStatusPage extends StatelessWidget {
  const SyncStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncService>();
    final items = sync.items;

    Widget count(String label, int n, Color c) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Text('$n',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: c)),
                  Text(label),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Sync status')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                count('Pending', sync.pendingCount, Colors.orange),
                count('Synced', sync.syncedCount, Colors.green),
                count('Failed', sync.failedCount, Colors.red),
              ],
            ),
          ),
          Text(sync.isSyncing
              ? 'Syncing...'
              : sync.isOnline
                  ? 'Online'
                  : 'Offline'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: sync.isSyncing ? null : () => sync.syncNow(),
                child: const Text('Sync now'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: sync.failedCount == 0 || sync.isSyncing
                    ? null
                    : () => sync.retryFailed(),
                child: const Text('Retry failed'),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Nothing queued yet'))
                : ListView(
                    children: [
                      for (final i in items)
                        ListTile(
                          dense: true,
                          leading: Icon(
                            i.status == SyncStatus.done
                                ? Icons.check_circle
                                : i.status == SyncStatus.failed
                                    ? Icons.error
                                    : Icons.schedule,
                            color: i.status == SyncStatus.done
                                ? Colors.green
                                : i.status == SyncStatus.failed
                                    ? Colors.red
                                    : Colors.orange,
                          ),
                          title: Text('Parcel ${i.entityId}'),
                          subtitle: Text(
                              '${i.status.name} • retries: ${i.retryCount}'),
                        ),
                      for (final c in sync.conflictLog)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.merge_type,
                              color: Colors.purple),
                          title: Text('Conflict: $c'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}