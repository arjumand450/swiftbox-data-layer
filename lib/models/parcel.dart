enum ParcelStatus {
  created,
  assigned,
  outForDelivery,
  delivered,
  failed,
  returned,
}

class Parcel {
  final String id;
  final String trackingCode;
  final String riderId;
  final ParcelStatus status;
  final String recipientLabel; 
  final String addressLabel; 
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isGenerated;

  Parcel({
    required this.id,
    required this.trackingCode,
    required this.riderId,
    required this.status,
    required this.recipientLabel,
    required this.addressLabel,
    required this.createdAt,
    required this.updatedAt,
    this.isGenerated = true,
  });

  Parcel copyWith({ParcelStatus? status, DateTime? updatedAt}) => Parcel(
        id: id,
        trackingCode: trackingCode,
        riderId: riderId,
        status: status ?? this.status,
        recipientLabel: recipientLabel,
        addressLabel: addressLabel,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isGenerated: isGenerated,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trackingCode': trackingCode,
        'riderId': riderId,
        'status': status.name,
        'recipientLabel': recipientLabel,
        'addressLabel': addressLabel,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isGenerated': isGenerated,
      };

  factory Parcel.fromJson(Map<String, dynamic> j) => Parcel(
        id: j['id'] as String,
        trackingCode: j['trackingCode'] as String,
        riderId: j['riderId'] as String,
        status: ParcelStatus.values.byName(j['status'] as String),
        recipientLabel: j['recipientLabel'] as String,
        addressLabel: j['addressLabel'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        isGenerated: j['isGenerated'] as bool? ?? true,
      );
}