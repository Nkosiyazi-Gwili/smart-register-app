class Department {
  final String id;
  final String name;
  final String? description;
  final String? managerId;
  final String companyId;
  final int employeeCount;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Department({
    required this.id,
    required this.name,
    this.description,
    this.managerId,
    required this.companyId,
    required this.employeeCount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor to create Department from JSON
  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      managerId: json['manager'] is String ? json['manager'] : json['manager']?['_id'] ?? json['manager']?['id'],
      companyId: json['company'] is String ? json['company'] : json['company']?['_id'] ?? json['company']?['id'] ?? '',
      employeeCount: json['employeeCount'] ?? 0,
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  // Convert Department to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'manager': managerId,
      'company': companyId,
      'employeeCount': employeeCount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Copy with method for immutability
  Department copyWith({
    String? id,
    String? name,
    String? description,
    String? managerId,
    String? companyId,
    int? employeeCount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      managerId: managerId ?? this.managerId,
      companyId: companyId ?? this.companyId,
      employeeCount: employeeCount ?? this.employeeCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  bool get isActive => status == 'active';
  bool get isInactive => status == 'inactive';

  // For display purposes
  String get displayName => name;
  String get employeeCountDisplay => '$employeeCount employee${employeeCount != 1 ? 's' : ''}';

  @override
  String toString() {
    return 'Department(id: $id, name: $name, employeeCount: $employeeCount, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Department && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}