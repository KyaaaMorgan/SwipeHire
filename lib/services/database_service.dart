import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class DatabaseService {
  static const String _usersBox = 'users';
  static const String _profilesBox = 'profiles';
  static const String _jobsBox = 'jobs';
  static const String _swipesBox = 'swipes';
  static const String _matchesBox = 'matches';

  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  DatabaseService._();

  Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(CandidateProfileAdapter());
    Hive.registerAdapter(JobModelAdapter());
    Hive.registerAdapter(SwipeModelAdapter());
    Hive.registerAdapter(MatchModelAdapter());

    await Hive.openBox<UserModel>(_usersBox);
    await Hive.openBox<CandidateProfile>(_profilesBox);
    await Hive.openBox<JobModel>(_jobsBox);
    await Hive.openBox<SwipeModel>(_swipesBox);
    await Hive.openBox<MatchModel>(_matchesBox);

    await _seedDemoData();
  }

  Box<UserModel> get usersBox => Hive.box<UserModel>(_usersBox);
  Box<CandidateProfile> get profilesBox => Hive.box<CandidateProfile>(_profilesBox);
  Box<JobModel> get jobsBox => Hive.box<JobModel>(_jobsBox);
  Box<SwipeModel> get swipesBox => Hive.box<SwipeModel>(_swipesBox);
  Box<MatchModel> get matchesBox => Hive.box<MatchModel>(_matchesBox);

  // ─── Users ────────────────────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) async {
    await usersBox.put(user.id, user);
  }

  UserModel? getUserById(String id) => usersBox.get(id);

  UserModel? getUserByEmail(String email) {
    try {
      return usersBox.values.firstWhere((u) => u.email == email);
    } catch (_) {
      return null;
    }
  }

  List<UserModel> getCandidates() =>
      usersBox.values.where((u) => u.role == 'candidate').toList();

  // ─── Profiles ─────────────────────────────────────────────────────────────
  Future<void> saveProfile(CandidateProfile profile) async {
    await profilesBox.put(profile.userId, profile);
  }

  CandidateProfile? getProfile(String userId) => profilesBox.get(userId);

  // ─── Jobs ─────────────────────────────────────────────────────────────────
  Future<void> saveJob(JobModel job) async {
    await jobsBox.put(job.id, job);
  }

  List<JobModel> getAllJobs() =>
      jobsBox.values.where((j) => j.isActive).toList();

  List<JobModel> getJobsByRecruiter(String recruiterId) =>
      jobsBox.values.where((j) => j.recruiterId == recruiterId).toList();

  JobModel? getJobById(String id) => jobsBox.get(id);

  Future<void> deleteJob(String jobId) async {
    await jobsBox.delete(jobId);
  }

  // ─── Swipes ───────────────────────────────────────────────────────────────
  Future<void> saveSwipe(SwipeModel swipe) async {
    await swipesBox.put(swipe.id, swipe);
  }

  bool hasUserSwiped(String userId, String targetId) {
    return swipesBox.values
        .any((s) => s.userId == userId && s.targetId == targetId);
  }

  List<SwipeModel> getUserSwipes(String userId) =>
      swipesBox.values.where((s) => s.userId == userId).toList();

  List<String> getLikedTargets(String userId) => swipesBox.values
      .where((s) => s.userId == userId && s.type == 'like')
      .map((s) => s.targetId)
      .toList();

  // ─── Matches ──────────────────────────────────────────────────────────────
  Future<void> saveMatch(MatchModel match) async {
    await matchesBox.put(match.id, match);
  }

  List<MatchModel> getCandidateMatches(String candidateId) =>
      matchesBox.values.where((m) => m.candidateId == candidateId).toList();

  List<MatchModel> getRecruiterMatches(String recruiterId) =>
      matchesBox.values.where((m) => m.recruiterId == recruiterId).toList();

  bool isMatched(String candidateId, String jobId) {
    return matchesBox.values
        .any((m) => m.candidateId == candidateId && m.jobId == jobId);
  }

  Future<void> updateMatchStatus(String matchId, String status) async {
    final match = matchesBox.get(matchId);
    if (match != null) {
      match.status = status;
      await match.save();
    }
  }

  /// Check if a mutual match should be created
  Future<MatchModel?> checkAndCreateMatch({
    required String candidateId,
    required String jobId,
    required String recruiterId,
    required bool isCandidateLiking, // true = candidate liked job, false = recruiter liked candidate
  }) async {
    if (isMatched(candidateId, jobId)) return null;

    final likedTargets = getLikedTargets(
      isCandidateLiking ? recruiterId : candidateId,
    );

    final otherLikedThis = likedTargets.contains(
      isCandidateLiking ? candidateId : jobId,
    );

    if (otherLikedThis) {
      final match = MatchModel.create(
        candidateId: candidateId,
        jobId: jobId,
        recruiterId: recruiterId,
      );
      await saveMatch(match);
      return match;
    }

    return null;
  }

  // ─── Seed Data ────────────────────────────────────────────────────────────
  Future<void> _seedDemoData() async {
    if (jobsBox.isNotEmpty) return; // already seeded

    // Seed recruiter accounts
    final recruiter1 = UserModel.create(
      name: 'Gojek HR',
      email: 'hr@gojek.com',
      password: 'demo123',
      role: 'recruiter',
    );
    final recruiter2 = UserModel.create(
      name: 'Tokopedia Talent',
      email: 'talent@tokopedia.com',
      password: 'demo123',
      role: 'recruiter',
    );
    final recruiter3 = UserModel.create(
      name: 'Traveloka Engineering',
      email: 'eng@traveloka.com',
      password: 'demo123',
      role: 'recruiter',
    );

    await saveUser(recruiter1);
    await saveUser(recruiter2);
    await saveUser(recruiter3);

    // Seed candidate accounts
    final candidate1 = UserModel.create(
      name: 'Andi Prasetyo',
      email: 'andi@gmail.com',
      password: 'demo123',
      role: 'candidate',
    );
    final candidate2 = UserModel.create(
      name: 'Sari Dewi',
      email: 'sari@gmail.com',
      password: 'demo123',
      role: 'candidate',
    );
    final candidate3 = UserModel.create(
      name: 'Budi Santoso',
      email: 'budi@gmail.com',
      password: 'demo123',
      role: 'candidate',
    );

    await saveUser(candidate1);
    await saveUser(candidate2);
    await saveUser(candidate3);

    // Seed candidate profiles
    await saveProfile(CandidateProfile(
      userId: candidate1.id,
      headline: 'Flutter Developer | Mobile Enthusiast',
      skills: ['Flutter', 'Dart', 'Firebase', 'REST API', 'Git'],
      experience: '2 years building mobile applications',
      githubUsername: 'andiprasetyo',
      bio: 'Passionate mobile developer with expertise in Flutter. Love building beautiful, performant apps.',
      location: 'Jakarta, Indonesia',
      experienceLevel: 'Junior (1-3 years)',
    ));

    await saveProfile(CandidateProfile(
      userId: candidate2.id,
      headline: 'Full Stack Developer | React & Node.js',
      skills: ['React', 'Node.js', 'TypeScript', 'PostgreSQL', 'Docker'],
      experience: '3 years in web development',
      githubUsername: 'saridewi',
      bio: 'Full-stack developer passionate about building scalable web applications.',
      location: 'Bandung, Indonesia',
      experienceLevel: 'Mid-Level (3-5 years)',
    ));

    await saveProfile(CandidateProfile(
      userId: candidate3.id,
      headline: 'Backend Engineer | Python & Go',
      skills: ['Python', 'Go', 'AWS', 'Kubernetes', 'MongoDB'],
      experience: '4 years in backend engineering',
      githubUsername: 'budisantoso',
      bio: 'Backend engineer with strong focus on scalability and performance.',
      location: 'Surabaya, Indonesia',
      experienceLevel: 'Mid-Level (3-5 years)',
    ));

    // Seed jobs
    final jobs = [
      JobModel.create(
        recruiterId: recruiter1.id,
        companyName: 'Gojek',
        title: 'Flutter Developer',
        description: 'Join our mobile team to build the next generation of Gojek app. You\'ll work on high-impact features used by millions of users across Southeast Asia.\n\nResponsibilities:\n• Develop and maintain Flutter mobile applications\n• Collaborate with designers and backend engineers\n• Write clean, testable code\n• Participate in code reviews',
        requiredSkills: ['Flutter', 'Dart', 'REST API', 'Git'],
        location: 'Jakarta (Hybrid)',
        salaryRange: 'Rp 10M - 20M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Junior (1-3 years)',
      ),
      JobModel.create(
        recruiterId: recruiter1.id,
        companyName: 'Gojek',
        title: 'Senior Android Engineer',
        description: 'We\'re looking for an experienced Android engineer to help scale our platform. You\'ll own features from design to deployment.\n\nResponsibilities:\n• Design and implement Android features\n• Mentor junior developers\n• Improve app performance and stability',
        requiredSkills: ['Kotlin', 'Android', 'CI/CD', 'Agile'],
        location: 'Jakarta',
        salaryRange: 'Rp 25M - 40M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Senior (5+ years)',
      ),
      JobModel.create(
        recruiterId: recruiter2.id,
        companyName: 'Tokopedia',
        title: 'Frontend Engineer (React)',
        description: 'Build beautiful, fast web experiences for Indonesia\'s largest marketplace. Work with a world-class engineering team.\n\nResponsibilities:\n• Build and maintain React components\n• Optimize frontend performance\n• Collaborate with product and design teams',
        requiredSkills: ['React', 'TypeScript', 'JavaScript', 'CSS'],
        location: 'Jakarta (Remote-friendly)',
        salaryRange: 'Rp 15M - 28M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Mid-Level (3-5 years)',
      ),
      JobModel.create(
        recruiterId: recruiter2.id,
        companyName: 'Tokopedia',
        title: 'Backend Engineer (Go)',
        description: 'Help us build the backbone of Tokopedia\'s microservices architecture. You\'ll design systems that handle millions of transactions daily.\n\nResponsibilities:\n• Design and build microservices with Go\n• Work on database optimization\n• Implement observability and monitoring',
        requiredSkills: ['Go', 'PostgreSQL', 'Redis', 'Kubernetes', 'Docker'],
        location: 'Jakarta',
        salaryRange: 'Rp 20M - 35M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Mid-Level (3-5 years)',
      ),
      JobModel.create(
        recruiterId: recruiter3.id,
        companyName: 'Traveloka',
        title: 'Machine Learning Engineer',
        description: 'Apply ML to solve real-world travel and fintech problems at scale. Join a team building recommendation systems and fraud detection.\n\nResponsibilities:\n• Build and deploy ML models\n• Work with large datasets\n• A/B test and iterate on models',
        requiredSkills: ['Python', 'Machine Learning', 'Data Science', 'SQL', 'AWS'],
        location: 'Jakarta',
        salaryRange: 'Rp 25M - 45M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Mid-Level (3-5 years)',
      ),
      JobModel.create(
        recruiterId: recruiter3.id,
        companyName: 'Traveloka',
        title: 'DevOps Engineer',
        description: 'Own the infrastructure that powers Southeast Asia\'s leading travel platform. Drive automation, reliability, and developer productivity.\n\nResponsibilities:\n• Manage cloud infrastructure on AWS/GCP\n• Build CI/CD pipelines\n• Implement SRE practices',
        requiredSkills: ['AWS', 'Docker', 'Kubernetes', 'CI/CD', 'Terraform'],
        location: 'Jakarta (Hybrid)',
        salaryRange: 'Rp 18M - 32M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Mid-Level (3-5 years)',
      ),
      JobModel.create(
        recruiterId: recruiter1.id,
        companyName: 'Gojek',
        title: 'UI/UX Designer',
        description: 'Design user experiences for our super-app used by millions daily. Collaborate with product, engineering, and research teams.\n\nResponsibilities:\n• Create wireframes and prototypes\n• Conduct user research\n• Maintain design system',
        requiredSkills: ['Figma', 'UI/UX Design', 'Adobe XD', 'Prototyping'],
        location: 'Jakarta',
        salaryRange: 'Rp 12M - 22M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Junior (1-3 years)',
      ),
      JobModel.create(
        recruiterId: recruiter2.id,
        companyName: 'Tokopedia',
        title: 'Data Engineer',
        description: 'Build and maintain data pipelines that power Tokopedia\'s data-driven decisions. Work with petabytes of data.\n\nResponsibilities:\n• Build ETL/ELT pipelines\n• Maintain data warehouse\n• Ensure data quality',
        requiredSkills: ['Python', 'SQL', 'Spark', 'Airflow', 'Data Science'],
        location: 'Jakarta (Remote)',
        salaryRange: 'Rp 20M - 35M / bulan',
        jobType: 'Full-time',
        experienceLevel: 'Mid-Level (3-5 years)',
      ),
    ];

    for (final job in jobs) {
      await saveJob(job);
    }
  }
}
