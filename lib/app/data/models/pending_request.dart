/// Open change request (reschedule or cancel) on a booking.
class PendingRequest {
  final String type; // 'reschedule' | 'cancel'
  final String requestedBy; // 'customer' | 'client'
  final DateTime? requestedStartTime;
  final DateTime? requestedEndTime;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  const PendingRequest({
    required this.type,
    required this.requestedBy,
    this.requestedStartTime,
    this.requestedEndTime,
    this.createdAt,
    this.expiresAt,
  });

  bool get isReschedule => type == 'reschedule';
  bool get isCancel => type == 'cancel';

  /// Returns null when [json] is not a map (old backend / no request).
  static PendingRequest? fromJson(dynamic json) {
    if (json is! Map) return null;
    final type = json['type']?.toString() ?? '';
    if (type.isEmpty) return null;
    DateTime? parse(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString());
    return PendingRequest(
      type: type,
      requestedBy: json['requestedBy']?.toString() ?? '',
      requestedStartTime: parse(json['requestedStartTime']),
      requestedEndTime: parse(json['requestedEndTime']),
      createdAt: parse(json['createdAt']),
      expiresAt: parse(json['expiresAt']),
    );
  }
}
