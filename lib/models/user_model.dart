enum UserStatus { waiting, ready, onTheWay, arrived, inCar }

enum UserRole { driver, passenger }

class UserModel {
  final String id;
  final String name;
  final UserRole role;
  UserStatus status;
  DateTime? lastUpdated;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    this.status = UserStatus.waiting,
    this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.toString().split('.').last,
      'status': status.toString().split('.').last,
      'lastUpdated': lastUpdated?.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == json['role'],
      ),
      status: UserStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastUpdated'])
          : null,
    );
  }
}
