import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class SwipeProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<JobModel> _availableJobs = [];
  List<UserModel> _availableCandidates = [];
  List<MatchModel> _candidateMatches = [];
  List<MatchModel> _recruiterMatches = [];
  MatchModel? _latestMatch;
  bool _isLoading = false;

  List<JobModel> get availableJobs => _availableJobs;
  List<UserModel> get availableCandidates => _availableCandidates;
  List<MatchModel> get candidateMatches => _candidateMatches;
  List<MatchModel> get recruiterMatches => _recruiterMatches;
  MatchModel? get latestMatch => _latestMatch;
  bool get isLoading => _isLoading;

  /// Load jobs available for the candidate to swipe
  void loadJobsForCandidate(String candidateId) {
    _isLoading = true;
    notifyListeners();

    final allJobs = _db.getAllJobs();
    final swipedIds = _db.getUserSwipes(candidateId).map((s) => s.targetId).toSet();

    _availableJobs = allJobs
        .where((j) => !swipedIds.contains(j.id))
        .toList()
      ..shuffle();

    _isLoading = false;
    notifyListeners();
  }

  /// Load candidates for a recruiter's job
  void loadCandidatesForRecruiter(String recruiterId, String jobId) {
    _isLoading = true;
    notifyListeners();

    final allCandidates = _db.getCandidates();
    // Swipes by recruiter where targetId = candidateId (context: job=jobId)
    final swipedIds = _db.getUserSwipes('${recruiterId}_$jobId')
        .map((s) => s.targetId)
        .toSet();

    _availableCandidates = allCandidates
        .where((c) => !swipedIds.contains(c.id))
        .toList()
      ..shuffle();

    _isLoading = false;
    notifyListeners();
  }

  /// Candidate swipes on a job
  Future<MatchModel?> candidateSwipeJob({
    required String candidateId,
    required String jobId,
    required bool isLike,
  }) async {
    final swipe = SwipeModel.create(
      userId: candidateId,
      targetId: jobId,
      type: isLike ? 'like' : 'dislike',
    );
    await _db.saveSwipe(swipe);

    MatchModel? match;
    if (isLike) {
      final job = _db.getJobById(jobId);
      if (job != null) {
        // Check if recruiter already liked this candidate for this job
        final recruiterSwipes = _db.getUserSwipes('${job.recruiterId}_$jobId');
        final recruiterLiked = recruiterSwipes.any(
          (s) => s.targetId == candidateId && s.type == 'like',
        );

        if (recruiterLiked) {
          match = MatchModel.create(
            candidateId: candidateId,
            jobId: jobId,
            recruiterId: job.recruiterId,
          );
          await _db.saveMatch(match);
          _latestMatch = match;
        }
      }
    }

    // Remove job from available list
    _availableJobs.removeWhere((j) => j.id == jobId);
    notifyListeners();

    return match;
  }

  /// Recruiter swipes on a candidate
  Future<MatchModel?> recruiterSwipeCandidate({
    required String recruiterId,
    required String candidateId,
    required String jobId,
    required bool isLike,
  }) async {
    final swipeKey = '${recruiterId}_$jobId';
    final swipe = SwipeModel.create(
      userId: swipeKey,
      targetId: candidateId,
      type: isLike ? 'like' : 'dislike',
    );
    await _db.saveSwipe(swipe);

    MatchModel? match;
    if (isLike) {
      // Check if candidate already liked this job
      final candidateSwipes = _db.getUserSwipes(candidateId);
      final candidateLiked = candidateSwipes.any(
        (s) => s.targetId == jobId && s.type == 'like',
      );

      if (candidateLiked && !_db.isMatched(candidateId, jobId)) {
        match = MatchModel.create(
          candidateId: candidateId,
          jobId: jobId,
          recruiterId: recruiterId,
        );
        await _db.saveMatch(match);
        _latestMatch = match;
      }
    }

    _availableCandidates.removeWhere((c) => c.id == candidateId);
    notifyListeners();

    return match;
  }

  void loadCandidateMatches(String candidateId) {
    _candidateMatches = _db.getCandidateMatches(candidateId);
    notifyListeners();
  }

  void loadRecruiterMatches(String recruiterId) {
    _recruiterMatches = _db.getRecruiterMatches(recruiterId);
    notifyListeners();
  }

  Future<void> updateMatchStatus(String matchId, String status) async {
    await _db.updateMatchStatus(matchId, status);
    notifyListeners();
  }

  void clearLatestMatch() {
    _latestMatch = null;
    notifyListeners();
  }
}
