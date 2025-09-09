import 'package:intl/intl.dart';

class Employee {
  final int? id;
  final String name;
  final String position;
  final String department;
  final DateTime joiningDate;
  final bool isActive;
  final String email;
  final double salary;

  Employee({
    this.id,
    required this.name,
    required this.position,
    required this.department,
    required this.joiningDate,
    required this.isActive,
    required this.email,
    required this.salary,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'department': department,
      'joiningDate': joiningDate.toIso8601String(),
      'isActive': isActive ? 1 : 0,
      'email': email,
      'salary': salary,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      name: map['name'],
      position: map['position'],
      department: map['department'],
      joiningDate: DateTime.parse(map['joiningDate']),
      isActive: map['isActive'] == 1,
      email: map['email'],
      salary: map['salary'],
    );
  }

  Employee copyWith({
    int? id,
    String? name,
    String? position,
    String? department,
    DateTime? joiningDate,
    bool? isActive,
    String? email,
    double? salary,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      department: department ?? this.department,
      joiningDate: joiningDate ?? this.joiningDate,
      isActive: isActive ?? this.isActive,
      email: email ?? this.email,
      salary: salary ?? this.salary,
    );
  }

  bool get hasMoreThanFiveYears {
    final now = DateTime.now();
    final difference = now.difference(joiningDate);
    return difference.inDays >= (5 * 365);
  }

  bool get shouldBeHighlighted => hasMoreThanFiveYears && isActive;

  double get yearsOfService {
    return DateTime.now().difference(joiningDate).inDays / 365;
  }

  String get formattedJoiningDate {
    return DateFormat('MMM yyyy').format(joiningDate);
  }

  String get initials {
    return name.split(' ').map((n) => n[0]).take(2).join().toUpperCase();
  }
}