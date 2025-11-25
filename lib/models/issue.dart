class Issue {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime reportedDate;
  final DateTime? resolvedDate;
  final String? resolvedBy;
  final String? solution;
  final List<String>? attachments;

  Issue({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.reportedDate,
    this.resolvedDate,
    this.resolvedBy,
    this.solution,
    this.attachments,
  });

  factory Issue.fromJson(Map<String, dynamic> json) {
    return Issue(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      priority: json['priority'],
      status: json['status'],
      reportedDate: DateTime.parse(json['reportedDate']),
      resolvedDate: json['resolvedDate'] != null ? DateTime.parse(json['resolvedDate']) : null,
      resolvedBy: json['resolvedBy'],
      solution: json['solution'],
      attachments: json['attachments'] != null ? List<String>.from(json['attachments']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'status': status,
      'reportedDate': reportedDate.toIso8601String(),
      'resolvedDate': resolvedDate?.toIso8601String(),
      'resolvedBy': resolvedBy,
      'solution': solution,
      'attachments': attachments,
    };
  }
}