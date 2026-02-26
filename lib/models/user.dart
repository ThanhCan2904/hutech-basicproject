class User {
  final String id;
  final String user;
  final String name;
  final int age;
  final String gender;
  final String dob;
  final String address;
  final String email;
  final String role;
  final String department;
  final int height;
  final int weight;
  final String cccd;
  final String experience;
  final String jobDescription;
  final String position;
  final String counter; 

  final Map<String, dynamic>? schedule;

  User({
    required this.id,
    required this.user,
    required this.name,
    required this.age,
    required this.gender,
    required this.dob,
    required this.address,
    required this.email,
    required this.role,
    required this.department,
    required this.height,
    required this.weight,
    required this.counter,
    this.cccd = '',
    this.experience = '',
    this.jobDescription = '',
    this.position = '',
    this.schedule,
  });

  User copyWith({
    String? id,
    String? user,
    String? name,
    int? age,
    String? gender,
    String? dob,
    String? address,
    String? email,
    String? role,
    String? department,
    int? height,
    int? weight,
    String? cccd,
    String? experience,
    String? jobDescription,
    String? position,
    String? counter,
    Map<String, dynamic>? schedule,
  }) {
    return User(
      id: id ?? this.id,
      user: user ?? this.user,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      address: address ?? this.address,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      cccd: cccd ?? this.cccd,
      experience: experience ?? this.experience,
      jobDescription: jobDescription ?? this.jobDescription,
      position: position ?? this.position,
      counter: counter ?? this.counter,
      schedule: schedule ?? this.schedule,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? json['user']?.toString() ?? '',
      user: json['user']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      age: (json['age'] is int) ? json['age'] : (int.tryParse(json['age']?.toString() ?? '0') ?? 0),
      gender: json['gender']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      height: (json['height_cm'] != null)
          ? ((json['height_cm'] is int) ? json['height_cm'] : (int.tryParse(json['height_cm'].toString()) ?? 0))
          : ((json['height'] is int) ? json['height'] : (int.tryParse(json['height']?.toString() ?? '0') ?? 0)),
      weight: (json['weight_kg'] != null)
          ? ((json['weight_kg'] is int) ? json['weight_kg'] : (int.tryParse(json['weight_kg'].toString()) ?? 0))
          : ((json['weight'] is int) ? json['weight'] : (int.tryParse(json['weight']?.toString() ?? '0') ?? 0)),
      cccd: json['cccd']?.toString() ?? '',
      experience: json['experience']?.toString() ?? '',
      jobDescription: json['job_description']?.toString() ?? '',
      position: json['position']?.toString() ?? json['job_description']?.toString() ?? '',
      counter: json['counter']?.toString() ?? '',
      schedule: json['schedule'] is Map<String, dynamic> ? json['schedule'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "user": user,
      "name": name,
      "age": age,
      "gender": gender,
      "dob": dob,
      "address": address,
      "email": email,
      "role": role,
      "department": department,
      "height_cm": height,
      "weight_kg": weight,
      "cccd": cccd,
      "experience": experience,
      "job_description": jobDescription,
      "position": position,
      "counter": counter,
      "schedule": schedule,
    };
  }
}
