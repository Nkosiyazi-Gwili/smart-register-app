class WorkingHours {
  final String start;
  final String end;

  const WorkingHours({
    this.start = '09:00',
    this.end = '17:00',
  });

  factory WorkingHours.fromJson(Map<String, dynamic> json) {
    return WorkingHours(
      start: json['start'] ?? '09:00',
      end: json['end'] ?? '17:00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
    };
  }

  WorkingHours copyWith({
    String? start,
    String? end,
  }) {
    return WorkingHours(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  String toString() {
    return '$start - $end';
  }
}

class CompanySettings {
  final bool requireSelfie;
  final bool requireLocation;
  final bool autoApproveAttendance;

  const CompanySettings({
    this.requireSelfie = true,
    this.requireLocation = true,
    this.autoApproveAttendance = false,
  });

  factory CompanySettings.fromJson(Map<String, dynamic> json) {
    return CompanySettings(
      requireSelfie: json['requireSelfie'] ?? true,
      requireLocation: json['requireLocation'] ?? true,
      autoApproveAttendance: json['autoApproveAttendance'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requireSelfie': requireSelfie,
      'requireLocation': requireLocation,
      'autoApproveAttendance': autoApproveAttendance,
    };
  }

  CompanySettings copyWith({
    bool? requireSelfie,
    bool? requireLocation,
    bool? autoApproveAttendance,
  }) {
    return CompanySettings(
      requireSelfie: requireSelfie ?? this.requireSelfie,
      requireLocation: requireLocation ?? this.requireLocation,
      autoApproveAttendance: autoApproveAttendance ?? this.autoApproveAttendance,
    );
  }
}

class Company {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double radius;
  final String contactEmail;
  final String contactPhone;
  final WorkingHours workingHours;
  final CompanySettings settings;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Company({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.contactEmail,
    required this.contactPhone,
    required this.workingHours,
    required this.settings,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create Company from JSON
  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radius: (json['radius'] as num?)?.toDouble() ?? 50.0,
      contactEmail: json['contactEmail'] ?? '',
      contactPhone: json['contactPhone'] ?? '',
      workingHours: json['workingHours'] != null 
          ? WorkingHours.fromJson(json['workingHours'])
          : const WorkingHours(),
      settings: json['settings'] != null
          ? CompanySettings.fromJson(json['settings'])
          : const CompanySettings(),
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  // Convert Company to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'workingHours': workingHours.toJson(),
      'settings': settings.toJson(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Copy with method for immutability
  Company copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? radius,
    String? contactEmail,
    String? contactPhone,
    WorkingHours? workingHours,
    CompanySettings? settings,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      workingHours: workingHours ?? this.workingHours,
      settings: settings ?? this.settings,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isActive => status == 'active';
  bool get isInactive => status == 'inactive';

  // Location helpers
  Map<String, double> get location => {
    'latitude': latitude,
    'longitude': longitude,
  };

  // Validation helpers
  bool get isValidRadius => radius >= 1 && radius <= 1000;

  // Working hours helpers
  bool get hasValidWorkingHours {
    try {
      final startTime = _parseTime(workingHours.start);
      final endTime = _parseTime(workingHours.end);
      return startTime.isBefore(endTime);
    } catch (e) {
      return false;
    }
  }

  DateTime _parseTime(String time) {
    final parts = time.split(':');
    if (parts.length != 2) throw const FormatException('Invalid time format');
    
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw const FormatException('Invalid time values');
    }
    
    return DateTime(2023, 1, 1, hour, minute);
  }

  // For display purposes
  String get locationDisplay => 'Lat: $latitude, Lng: $longitude';
  String get radiusDisplay => '${radius}m radius';
  String get workingHoursDisplay => '${workingHours.start} - ${workingHours.end}';

  @override
  String toString() {
    return 'Company(id: $id, name: $name, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Company && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}