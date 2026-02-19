enum UserRole {
  admin(2, 'admin'),
  manager(3, 'manager'),
  trainer(4, 'trainer'),
  member(5, 'member'),
  receptionist(6, 'receptionist'), // Added just in case
  unknown(0, 'unknown')
  ;

  final int id;
  final String name;

  const UserRole(this.id, this.name);

  static UserRole fromId(dynamic id) {
    final searchId = int.tryParse(id.toString()) ?? 0;
    return UserRole.values.firstWhere(
      (role) => role.id == searchId,
      orElse: () =>
          UserRole.member, // Default to member as requested (5 is member)
    );
  }

  static UserRole fromName(String? name) {
    final normalized = name?.toLowerCase().trim();
    return UserRole.values.firstWhere(
      (role) => role.name == normalized,
      orElse: () => UserRole.member,
    );
  }
}
