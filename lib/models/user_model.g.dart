// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      email: fields[2] as String,
      password: fields[3] as String,
      role: fields[4] as String,
      avatarUrl: fields[5] as String?,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.password)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.avatarUrl)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CandidateProfileAdapter extends TypeAdapter<CandidateProfile> {
  @override
  final int typeId = 1;

  @override
  CandidateProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CandidateProfile(
      userId: fields[0] as String,
      headline: fields[1] as String?,
      skills: (fields[2] as List).cast<String>(),
      experience: fields[3] as String?,
      githubUsername: fields[4] as String?,
      bio: fields[5] as String?,
      location: fields[6] as String?,
      portfolioUrl: fields[7] as String?,
      experienceLevel: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CandidateProfile obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.headline)
      ..writeByte(2)
      ..write(obj.skills)
      ..writeByte(3)
      ..write(obj.experience)
      ..writeByte(4)
      ..write(obj.githubUsername)
      ..writeByte(5)
      ..write(obj.bio)
      ..writeByte(6)
      ..write(obj.location)
      ..writeByte(7)
      ..write(obj.portfolioUrl)
      ..writeByte(8)
      ..write(obj.experienceLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CandidateProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class JobModelAdapter extends TypeAdapter<JobModel> {
  @override
  final int typeId = 2;

  @override
  JobModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JobModel(
      id: fields[0] as String,
      recruiterId: fields[1] as String,
      companyName: fields[2] as String,
      title: fields[3] as String,
      description: fields[4] as String,
      requiredSkills: (fields[5] as List).cast<String>(),
      location: fields[6] as String?,
      salaryRange: fields[7] as String?,
      jobType: fields[8] as String,
      createdAt: fields[9] as DateTime,
      isActive: fields[10] as bool,
      companyLogoUrl: fields[11] as String?,
      experienceLevel: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, JobModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.recruiterId)
      ..writeByte(2)
      ..write(obj.companyName)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.requiredSkills)
      ..writeByte(6)
      ..write(obj.location)
      ..writeByte(7)
      ..write(obj.salaryRange)
      ..writeByte(8)
      ..write(obj.jobType)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.isActive)
      ..writeByte(11)
      ..write(obj.companyLogoUrl)
      ..writeByte(12)
      ..write(obj.experienceLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SwipeModelAdapter extends TypeAdapter<SwipeModel> {
  @override
  final int typeId = 3;

  @override
  SwipeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SwipeModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      targetId: fields[2] as String,
      type: fields[3] as String,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SwipeModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.targetId)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SwipeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MatchModelAdapter extends TypeAdapter<MatchModel> {
  @override
  final int typeId = 4;

  @override
  MatchModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MatchModel(
      id: fields[0] as String,
      candidateId: fields[1] as String,
      jobId: fields[2] as String,
      recruiterId: fields[3] as String,
      matchedAt: fields[4] as DateTime,
      status: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MatchModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.candidateId)
      ..writeByte(2)
      ..write(obj.jobId)
      ..writeByte(3)
      ..write(obj.recruiterId)
      ..writeByte(4)
      ..write(obj.matchedAt)
      ..writeByte(5)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
