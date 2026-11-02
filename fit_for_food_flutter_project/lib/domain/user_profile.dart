enum Sex {
  female('Female'),
  male('Male');

  const Sex(this.label);

  final String label;
}

/// Physical activity level with its energy expenditure multiplier.
enum ActivityLevel {
  sedentary('Sedentary', 'Little or no exercise', 1.2),
  light('Lightly active', 'Exercise 1-3 days a week', 1.375),
  moderate('Moderately active', 'Exercise 3-5 days a week', 1.55),
  active('Very active', 'Exercise 6-7 days a week', 1.725),
  extraActive('Extra active', 'Physical job or twice-daily training', 1.9);

  const ActivityLevel(this.label, this.description, this.factor);

  final String label;
  final String description;
  final double factor;
}

/// Local user profile. There are no accounts: the profile lives on device.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.goalWeightKg,
    required this.activityLevel,
  });

  static const int minAge = 14;
  static const int maxAge = 100;
  static const double minHeightCm = 120;
  static const double maxHeightCm = 230;
  static const double minWeightKg = 30;
  static const double maxWeightKg = 300;

  final String name;
  final Sex sex;
  final int age;
  final double heightCm;

  /// Current body weight.
  final double weightKg;
  final double goalWeightKg;
  final ActivityLevel activityLevel;

  UserProfile copyWith({
    String? name,
    Sex? sex,
    int? age,
    double? heightCm,
    double? weightKg,
    double? goalWeightKg,
    ActivityLevel? activityLevel,
  }) {
    return UserProfile(
      name: name ?? this.name,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
      activityLevel: activityLevel ?? this.activityLevel,
    );
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'sex': sex.name,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'goalWeightKg': goalWeightKg,
        'activityLevel': activityLevel.name,
      };

  factory UserProfile.fromJson(Map<String, Object?> json) {
    return UserProfile(
      name: json['name'] as String,
      sex: Sex.values.byName(json['sex'] as String),
      age: (json['age'] as num).toInt(),
      heightCm: (json['heightCm'] as num).toDouble(),
      weightKg: (json['weightKg'] as num).toDouble(),
      goalWeightKg: (json['goalWeightKg'] as num).toDouble(),
      activityLevel:
          ActivityLevel.values.byName(json['activityLevel'] as String),
    );
  }

  /// Body mass index in kg per square metre.
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));
}
