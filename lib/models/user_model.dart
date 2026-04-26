import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String password;

  @HiveField(4)
  String role; // 'candidate' | 'recruiter'

  @HiveField(5)
  String? avatarUrl;

  @HiveField(6)
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserModel.create({
    required String name,
    required String email,
    required String password,
    required String role,
  }) {
    return UserModel(
      id: const Uuid().v4(),
      name: name,
      email: email,
      password: password,
      role: role,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'avatarUrl': avatarUrl,
    'createdAt': createdAt.toIso8601String(),
  };
}

@HiveType(typeId: 1)
class CandidateProfile extends HiveObject {
  @HiveField(0)
  String userId;

  @HiveField(1)
  String? headline;

  @HiveField(2)
  List<String> skills;

  @HiveField(3)
  String? experience;

  @HiveField(4)
  String? githubUsername;

  @HiveField(5)
  String? bio;

  @HiveField(6)
  String? location;

  @HiveField(7)
  String? portfolioUrl;

  @HiveField(8)
  String? experienceLevel;

  CandidateProfile({
    required this.userId,
    this.headline,
    required this.skills,
    this.experience,
    this.githubUsername,
    this.bio,
    this.location,
    this.portfolioUrl,
    this.experienceLevel,
  });
}

@HiveType(typeId: 2)
class JobModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String recruiterId;

  @HiveField(2)
  String companyName;

  @HiveField(3)
  String title;

  @HiveField(4)
  String description;

  @HiveField(5)
  List<String> requiredSkills;

  @HiveField(6)
  String? location;

  @HiveField(7)
  String? salaryRange;

  @HiveField(8)
  String jobType;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  bool isActive;

  @HiveField(11)
  String? companyLogoUrl;

  @HiveField(12)
  String? experienceLevel;

  JobModel({
    required this.id,
    required this.recruiterId,
    required this.companyName,
    required this.title,
    required this.description,
    required this.requiredSkills,
    this.location,
    this.salaryRange,
    required this.jobType,
    required this.createdAt,
    this.isActive = true,
    this.companyLogoUrl,
    this.experienceLevel,
  });

  factory JobModel.create({
    required String recruiterId,
    required String companyName,
    required String title,
    required String description,
    required List<String> requiredSkills,
    String? location,
    String? salaryRange,
    String jobType = 'Full-time',
    String? experienceLevel,
  }) {
    return JobModel(
      id: const Uuid().v4(),
      recruiterId: recruiterId,
      companyName: companyName,
      title: title,
      description: description,
      requiredSkills: requiredSkills,
      location: location,
      salaryRange: salaryRange,
      jobType: jobType,
      createdAt: DateTime.now(),
      experienceLevel: experienceLevel,
    );
  }
}

@HiveType(typeId: 3)
class SwipeModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String targetId; // jobId (for candidate) or candidateId (for recruiter)

  @HiveField(3)
  String type; // 'like' | 'dislike'

  @HiveField(4)
  DateTime createdAt;

  SwipeModel({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.type,
    required this.createdAt,
  });

  factory SwipeModel.create({
    required String userId,
    required String targetId,
    required String type,
  }) {
    return SwipeModel(
      id: const Uuid().v4(),
      userId: userId,
      targetId: targetId,
      type: type,
      createdAt: DateTime.now(),
    );
  }
}

@HiveType(typeId: 4)
class MatchModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String candidateId;

  @HiveField(2)
  String jobId;

  @HiveField(3)
  String recruiterId;

  @HiveField(4)
  DateTime matchedAt;

  @HiveField(5)
  String status; // 'matched' | 'interview' | 'rejected' | 'hired'

  MatchModel({
    required this.id,
    required this.candidateId,
    required this.jobId,
    required this.recruiterId,
    required this.matchedAt,
    this.status = 'matched',
  });

  factory MatchModel.create({
    required String candidateId,
    required String jobId,
    required String recruiterId,
  }) {
    return MatchModel(
      id: const Uuid().v4(),
      candidateId: candidateId,
      jobId: jobId,
      recruiterId: recruiterId,
      matchedAt: DateTime.now(),
    );
  }
}
