enum SyncStatus { pending, inProgress, failed, done }

class SyncQueueItem {
  final String id;
  final String entityType; 
  final String entityId;
  final String action; 
  final String payloadJson;
  final DateTime createdAt;
  final int retryCount;
  final SyncStatus status;

  SyncQueueItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.payloadJson,
    required this.createdAt,
    this.retryCount = 0,
    this.status = SyncStatus.pending,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'entityType': entityType,
        'entityId': entityId,
        'action': action,
        'payloadJson': payloadJson,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
        'status': status.name,
      };

  factory SyncQueueItem.fromJson(Map<String, dynamic> j) => SyncQueueItem(
        id: j['id'] as String,
        entityType: j['entityType'] as String,
        entityId: j['entityId'] as String,
        action: j['action'] as String,
        payloadJson: j['payloadJson'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        retryCount: j['retryCount'] as int? ?? 0,
        status: SyncStatus.values.byName(j['status'] as String),
      );
}