import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/delivery_attempt.dart';
import '../models/parcel.dart';
import '../repositories/parcel_repository.dart';

class DeliveryFormPage extends StatefulWidget {
  final Parcel parcel;
  const DeliveryFormPage({super.key, required this.parcel});

  @override
  State<DeliveryFormPage> createState() => _DeliveryFormPageState();
}

class _DeliveryFormPageState extends State<DeliveryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _recipient = TextEditingController();
  final _notes = TextEditingController();

  AttemptOutcome? _outcome;
  String? _proofPlaceholder; 
  bool _saving = false;

  @override
  void dispose() {
    _recipient.dispose();
    _notes.dispose();
    super.dispose();
  }

  ParcelStatus _statusFor(AttemptOutcome o) =>
      o == AttemptOutcome.delivered ? ParcelStatus.delivered : ParcelStatus.failed;

  String _label(AttemptOutcome o) {
    switch (o) {
      case AttemptOutcome.delivered:
        return 'Delivered';
      case AttemptOutcome.recipientAbsent:
        return 'Recipient absent';
      case AttemptOutcome.addressNotFound:
        return 'Address not found';
      case AttemptOutcome.refused:
        return 'Refused';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final noteParts = <String>[
      if (_recipient.text.trim().isNotEmpty)
        'Received by: ${_recipient.text.trim()}',
      if (_notes.text.trim().isNotEmpty) _notes.text.trim(),
      if (_proofPlaceholder != null) 'Proof: $_proofPlaceholder',
    ];

    try {
      await context.read<ParcelRepository>().saveDelivery(
            parcel: widget.parcel,
            newStatus: _statusFor(_outcome!),
            outcome: _outcome!,
            note: noteParts.join(' | '),
          );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final delivered = _outcome == AttemptOutcome.delivered;

    return Scaffold(
      appBar: AppBar(title: Text('Deliver ${widget.parcel.trackingCode}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<AttemptOutcome>(
                initialValue: _outcome,
                decoration: const InputDecoration(
                    labelText: 'Delivery status',
                    border: OutlineInputBorder()),
                items: [
                  for (final o in AttemptOutcome.values)
                    DropdownMenuItem(value: o, child: Text(_label(o))),
                ],
                onChanged: (v) => setState(() => _outcome = v),
                validator: (v) => v == null ? 'Choose a delivery status' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipient,
                decoration: InputDecoration(
                    labelText: delivered
                        ? 'Recipient name (required)'
                        : 'Recipient name',
                    border: const OutlineInputBorder()),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (delivered && t.isEmpty) {
                    return 'Enter who received the parcel';
                  }
                  if (t.isNotEmpty && t.length < 2) {
                    return 'Name is too short';
                  }
                  if (t.length > 60) return 'Name is too long (max 60)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Notes', border: OutlineInputBorder()),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (_outcome != null &&
                      _outcome != AttemptOutcome.delivered &&
                      t.isEmpty) {
                    return 'Add a note explaining why it was not delivered';
                  }
                  if (t.length > 300) return 'Notes are too long (max 300)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              FormField<String>(
                validator: (_) => (delivered && _proofPlaceholder == null)
                    ? 'Add a photo or signature placeholder'
                    : null,
                builder: (state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Photo'),
                          onPressed: () {
                            setState(() => _proofPlaceholder =
                                '/mock/photos/${widget.parcel.id}.jpg');
                            state.didChange(_proofPlaceholder);
                          },
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.draw),
                          label: const Text('Signature'),
                          onPressed: () {
                            setState(() => _proofPlaceholder =
                                '/mock/signatures/${widget.parcel.id}.png');
                            state.didChange(_proofPlaceholder);
                          },
                        ),
                      ],
                    ),
                    if (_proofPlaceholder != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_proofPlaceholder!,
                            style: const TextStyle(fontSize: 12)),
                      ),
                    if (state.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(state.errorText!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48)),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save delivery'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}