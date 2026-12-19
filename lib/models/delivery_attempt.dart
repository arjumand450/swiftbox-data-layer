enum AttemptOutcome { delivered, recipientAbsent, addressNotFound, refused }

class DeliveryAttempt {
  final String id;
  final String parcelId;
  final DateTime attemptedAt;
  final AttemptOutcome outcome;
  final String note;
  final bool isGenerated;

  DeliveryAttempt({
    required this.id,
    required this.parcelId,
    required this.attemptedAt,
    required this.outcome,
    this.note = '',
    this.isGenerated = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'parcelId': parcelId,
        'attemptedAt': attemptedAt.toIso8601String(),
        'outcome': outcome.name,
        'note': note,
        'isGenerated': isGenerated,
      };

  factory DeliveryAttempt.fromJson(Map<String, dynamic> j) => DeliveryAttempt(
        id: j['id'] as String,
        parcelId: j['parcelId'] as String,
        attemptedAt: DateTime.parse(j['attemptedAt'] as String),
        outcome: AttemptOutcome.values.byName(j['outcome'] as String),
        note: j['note'] as String? ?? '',
        isGenerated: j['isGenerated'] as bool? ?? true,
      );
}