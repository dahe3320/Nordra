import 'package:hive/hive.dart';

part 'contractor.g.dart';

@HiveType(typeId: 14)
class Contractor {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String role; // electrician, plumber, carpenter, general, etc.

  @HiveField(3)
  final String? phone;

  @HiveField(4)
  final String? email;

  @HiveField(5)
  final String? company;

  @HiveField(6)
  final double? hourlyRate;

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  final List<String>
      assignedProjectIds; // Projects this contractor is working on

  Contractor({
    required this.id,
    required this.name,
    required this.role,
    this.phone,
    this.email,
    this.company,
    this.hourlyRate,
    this.notes,
    this.assignedProjectIds = const [],
  });

  Contractor copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    String? email,
    String? company,
    double? hourlyRate,
    String? notes,
    List<String>? assignedProjectIds,
  }) {
    return Contractor(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      company: company ?? this.company,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      notes: notes ?? this.notes,
      assignedProjectIds: assignedProjectIds ?? this.assignedProjectIds,
    );
  }

  // Helper method to get role icon
  static String getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'electrician':
        return '⚡';
      case 'plumber':
        return '🔧';
      case 'carpenter':
        return '🪚';
      case 'painter':
        return '🎨';
      case 'mason':
        return '🧱';
      case 'roofer':
        return '🏠';
      case 'hvac':
        return '❄️';
      case 'general':
        return '👷';
      default:
        return '🔨';
    }
  }

  // Common contractor roles
  static const List<String> commonRoles = [
    'General Contractor',
    'Electrician',
    'Plumber',
    'Carpenter',
    'Painter',
    'Mason',
    'Roofer',
    'HVAC Technician',
    'Drywall Installer',
    'Flooring Specialist',
    'Landscaper',
    'Other',
  ];
}
