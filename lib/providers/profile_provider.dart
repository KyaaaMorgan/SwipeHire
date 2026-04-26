import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class ProfileProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;

  CandidateProfile? _profile;
  bool _isLoading = false;
  String? _error;

  CandidateProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProfile => _profile != null;

  void loadProfile(String userId) {
    _profile = _db.getProfile(userId);
    notifyListeners();
  }

  Future<bool> saveProfile({
    required String userId,
    String? headline,
    required List<String> skills,
    String? experience,
    String? githubUsername,
    String? bio,
    String? location,
    String? portfolioUrl,
    String? experienceLevel,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final profile = CandidateProfile(
        userId: userId,
        headline: headline,
        skills: skills,
        experience: experience,
        githubUsername: githubUsername,
        bio: bio,
        location: location,
        portfolioUrl: portfolioUrl,
        experienceLevel: experienceLevel,
      );

      await _db.saveProfile(profile);
      _profile = profile;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Gagal menyimpan profil: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  CandidateProfile? getProfileByUserId(String userId) {
    return _db.getProfile(userId);
  }

  UserModel? getCandidateUser(String userId) {
    return _db.getUserById(userId);
  }
}
