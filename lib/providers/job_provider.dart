import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class JobProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<JobModel> _myJobs = [];
  bool _isLoading = false;
  String? _error;

  List<JobModel> get myJobs => _myJobs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void loadMyJobs(String recruiterId) {
    _myJobs = _db.getJobsByRecruiter(recruiterId);
    notifyListeners();
  }

  Future<bool> createJob({
    required String recruiterId,
    required String companyName,
    required String title,
    required String description,
    required List<String> requiredSkills,
    String? location,
    String? salaryRange,
    String jobType = 'Full-time',
    String? experienceLevel,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final job = JobModel.create(
        recruiterId: recruiterId,
        companyName: companyName,
        title: title,
        description: description,
        requiredSkills: requiredSkills,
        location: location,
        salaryRange: salaryRange,
        jobType: jobType,
        experienceLevel: experienceLevel,
      );

      await _db.saveJob(job);
      _myJobs.insert(0, job);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal membuat lowongan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleJobActive(String jobId) async {
    final job = _db.getJobById(jobId);
    if (job != null) {
      job.isActive = !job.isActive;
      await _db.saveJob(job);
      loadMyJobs(job.recruiterId);
    }
  }

  Future<void> deleteJob(String jobId) async {
    await _db.deleteJob(jobId);
    _myJobs.removeWhere((j) => j.id == jobId);
    notifyListeners();
  }
}
