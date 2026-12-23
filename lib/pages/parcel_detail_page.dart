import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../repositories/parcel_repository.dart';
import 'delivery_form_page.dart';

class ParcelDetailPage extends StatelessWidget {
  final String parcelId;
  const ParcelDetailPage({super.key, required this.parcelId});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ParcelRepository>();
    final matches = repo.parcels.where((p) => p.id == parcelId);

    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Parcel')),
        body: const Center(child: Text('Parcel not found')),
      );
    }

    final p = matches.first;
    final attempts = repo.attemptsFor(p.id);
    final fmt = DateFormat('d MMM yyyy, hh:mm a');

    return Scaffold(
      appBar: AppBar(title: Text(p.trackingCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row('Status', p.status.name),
          _row('Recipient', p.recipientLabel),
          _row('Address', p.addressLabel),
          _row('Rider', p.riderId),
          _row('Created', fmt.format(p.createdAt)),
          _row('Updated', fmt.format(p.updatedAt)),
          if (p.isGenerated)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Generated sample data',
                  style: TextStyle(color: Colors.grey)),
            ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.local_shipping),
            label: const Text('Record delivery'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DeliveryFormPage(parcel: p),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Attempts',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (attempts.isEmpty)
            const Text('No attempts yet')
          else
            for (final a in attempts)
              ListTile(
                dense: true,
                leading: const Icon(Icons.history),
                title: Text(a.outcome.name),
                subtitle: Text(
                    '${fmt.format(a.attemptedAt)}${a.note.isEmpty ? '' : '\n${a.note}'}'),
              ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 90,
                child: Text(label,
                    style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}