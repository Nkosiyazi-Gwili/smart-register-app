import 'package:intl/intl.dart';

class AttendanceLocation {
  final String? address;
  final double? latitude;
  final double? longitude;

  const AttendanceLocation({
    this.address,
    this.latitude,
    this.longitude,
  });

  factory AttendanceLocation.fromJson(Map<String, dynamic> json) {
    return AttendanceLocation(
      address: json['address'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  AttendanceLocation copyWith({
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return AttendanceLocation(
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  bool get hasLocation => latitude != null && longitude != null;

  @override
  String toString() {
    return 'AttendanceLocation(address: $address, lat: $latitude, lng: $longitude)';
  }
}

class Attendance {
  final String id;
  final String userId;
  final String type; // 'in' or 'out'
  final DateTime timestamp;
  final AttendanceLocation? location;
  final String? selfie; // Base64 encoded image or URL
  final String status;
  final String? notes;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
   String get typeDisplay {
    return isClockIn ? 'Clocked In' : 'Clocked Out';
  }

  Attendance({
    required this.id,
    required this.userId,
    required this.type,
    required this.timestamp,
    this.location,
    this.selfie,
    required this.status,
    this.notes,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create Attendance from JSON
  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'] ?? json['_id'] ?? '',
      userId: json['user'] is String ? json['user'] : json['user']?['_id'] ?? json['user']?['id'] ?? '',
      type: json['type'] ?? '',
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : DateTime.now(),
      location: json['location'] != null ? AttendanceLocation.fromJson(json['location']) : null,
      selfie: json['selfie'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      approvedBy: json['approvedBy'] is String ? json['approvedBy'] : json['approvedBy']?['_id'] ?? json['approvedBy']?['id'],
      approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  // Convert Attendance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': userId,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      if (location != null) 'location': location!.toJson(),
      if (selfie != null) 'selfie': selfie,
      'status': status,
      if (notes != null) 'notes': notes,
      if (approvedBy != null) 'approvedBy': approvedBy,
      if (approvedAt != null) 'approvedAt': approvedAt!.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Copy with method for immutability
  Attendance copyWith({
    String? id,
    String? userId,
    String? type,
    DateTime? timestamp,
    AttendanceLocation? location,
    String? selfie,
    String? status,
    String? notes,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      selfie: selfie ?? this.selfie,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isClockIn => type == 'in';
  bool get isClockOut => type == 'out';
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get hasSelfie => selfie != null && selfie!.isNotEmpty;
  bool get hasLocation => location != null && location!.hasLocation;
  bool get isApprovedOrPending => isApproved || isPending;

  // For display purposes
  String get timeDisplay => DateFormat('HH:mm').format(timestamp);
  String get dateDisplay => DateFormat('MMM d, yyyy').format(timestamp);
  String get dateTimeDisplay => DateFormat('MMM d, yyyy HH:mm').format(timestamp);

  @override
  String toString() {
    return 'Attendance(id: $id, type: $type, status: $status, time: $timeDisplay)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Attendance && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}