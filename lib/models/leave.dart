class Leave {
  final String id;
  final String user;
  final String company;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final EmergencyContact? emergencyContact;
  final List<Document> documents;
  final DateTime appliedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Leave({
    required this.id,
    required this.user,
    required this.company,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.emergencyContact,
    required this.documents,
    required this.appliedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  // Getter for duration (matches your virtual field)
  int get duration {
    final ms = endDate.difference(startDate).inMilliseconds;
    return (ms / (1000 * 60 * 60 * 24)).ceil() + 1; // Include both start and end dates
  }

  // Getter for totalDays (alias for duration)
  int get totalDays => duration;

  // Backward compatibility getters
    String get userId => user; // For compatibility with old code
    DateTime get appliedDate => appliedAt; // For compatibility with old code
    DateTime? get approvedDate => approvedAt; // For compatibility with old code
    String? get comments => rejectionReason; // For compatibility with old code

    // Helper to format emergency contact as string
    String get emergencyContactString {
      if (emergencyContact == null || emergencyContact!.isEmpty) return '';
      return '${emergencyContact!.name} (${emergencyContact!.phone}) - ${emergencyContact!.relationship}';
    }

  factory Leave.fromJson(Map<String, dynamic> json) {
    return Leave(
      id: json['id'] ?? json['_id'] ?? '',
      user: json['user'] is String ? json['user'] : json['user']?['_id'] ?? json['user']?['id'] ?? '',
      company: json['company'] is String ? json['company'] : json['company']?['_id'] ?? json['company']?['id'] ?? '',
      leaveType: json['leaveType'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'pending',
      approvedBy: json['approvedBy'] is String ? json['approvedBy'] : json['approvedBy']?['_id'] ?? json['approvedBy']?['id'],
      approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt']) : null,
      rejectionReason: json['rejectionReason'],
      emergencyContact: json['emergencyContact'] != null 
          ? EmergencyContact.fromJson(json['emergencyContact'])
          : null,
      documents: json['documents'] != null 
          ? (json['documents'] as List).map((doc) => Document.fromJson(doc)).toList()
          : [],
      appliedAt: json['appliedAt'] != null ? DateTime.parse(json['appliedAt']) : DateTime.now(),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user,
      'company': company,
      'leaveType': leaveType,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'reason': reason,
      'status': status,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'emergencyContact': emergencyContact?.toJson(),
      'documents': documents.map((doc) => doc.toJson()).toList(),
      'appliedAt': appliedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Helper methods
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isCancelled => status.toLowerCase() == 'cancelled';

  // For display purposes - convert leaveType to title case
  String get type => leaveType[0].toUpperCase() + leaveType.substring(1);
}

class EmergencyContact {
  final String? name;
  final String? phone;
  final String? relationship;

  EmergencyContact({
    this.name,
    this.phone,
    this.relationship,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'],
      phone: json['phone'],
      relationship: json['relationship'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'relationship': relationship,
    };
  }

  bool get isEmpty => name == null && phone == null && relationship == null;
}

class Document {
  final String name;
  final String url;
  final DateTime uploadedAt;

  Document({
    required this.name,
    required this.url,
    required this.uploadedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      uploadedAt: json['uploadedAt'] != null ? DateTime.parse(json['uploadedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
      'uploadedAt': uploadedAt.toIso8601String(),
    };
  }
}