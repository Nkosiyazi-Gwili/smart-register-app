class User {
  final String id;
  final String employeeId;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String department;
  final String company;
  final String position;
  final String? phone;
  final String? avatar;
  final LeaveBalance leaveBalance;
  final String status;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.employeeId,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.department,
    required this.company,
    required this.position,
    this.phone,
    this.avatar,
    required this.leaveBalance,
    required this.status,
    required this.isActive,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  // Fixed copyWith method with all fields
  User copyWith({
    String? id,
    String? employeeId,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    String? department,
    String? company,
    String? position,
    String? phone,
    String? avatar,
    LeaveBalance? leaveBalance,
    String? status,
    bool? isActive,
    DateTime? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      department: department ?? this.department,
      company: company ?? this.company,
      position: position ?? this.position,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      leaveBalance: leaveBalance ?? this.leaveBalance,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      employeeId: json['employeeId'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      role: json['role'] ?? 'employee',
      department: json['department'] is String 
          ? json['department'] 
          : json['department']?['_id'] ?? json['department']?['id'] ?? '',
      company: json['company'] is String
          ? json['company']
          : json['company']?['_id'] ?? json['company']?['id'] ?? '',
      position: json['position'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      leaveBalance: LeaveBalance.fromJson(json['leaveBalance'] ?? {}),
      status: json['status'] ?? 'active',
      isActive: json['isActive'] ?? (json['status'] == 'active'),
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'department': department,
      'company': company,
      'position': position,
      'phone': phone,
      'avatar': avatar,
      'leaveBalance': leaveBalance.toJson(),
      'status': status,
      'isActive': isActive,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class LeaveBalance {
  final int vacation;
  final int sick;
  final int personal;
  final int maternity;
  final int paternity;

  LeaveBalance({
    this.vacation = 0,
    this.sick = 0,
    this.personal = 0,
    this.maternity = 0,
    this.paternity = 0,
  });

  // Add copyWith method for LeaveBalance too
  LeaveBalance copyWith({
    int? vacation,
    int? sick,
    int? personal,
    int? maternity,
    int? paternity,
  }) {
    return LeaveBalance(
      vacation: vacation ?? this.vacation,
      sick: sick ?? this.sick,
      personal: personal ?? this.personal,
      maternity: maternity ?? this.maternity,
      paternity: paternity ?? this.paternity,
    );
  }

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      vacation: json['vacation'] ?? 0,
      sick: json['sick'] ?? 0,
      personal: json['personal'] ?? 0,
      maternity: json['maternity'] ?? 0,
      paternity: json['paternity'] ?? 0,
    );
  }

   Map<String, dynamic> toJson() {
    return {
      'vacation': vacation,
      'sick': sick,
      'personal': personal,
      'maternity': maternity,
      'paternity': paternity,
    };
  }

  int get totalBalance => vacation + sick + personal + maternity + paternity;
}