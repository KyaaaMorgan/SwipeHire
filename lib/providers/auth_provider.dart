import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get isCandidate => _currentUser?.role == 'candidate';
  bool get isRecruiter => _currentUser?.role == 'recruiter';

  final _db = DatabaseService.instance;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    if (userId != null) {
      _currentUser = _db.getUserById(userId);
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if email already exists
      if (_db.getUserByEmail(email) != null) {
        _error = 'Email sudah terdaftar';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel.create(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      await _db.saveUser(user);
      _currentUser = user;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', user.id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _db.getUserByEmail(email);

      if (user == null) {
        _error = 'Email tidak ditemukan';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (user.password != password) {
        _error = 'Password salah';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', user.id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    if (_currentUser == null) return;
    _currentUser!.name = name;
    await _db.saveUser(_currentUser!);
    notifyListeners();
  }
}
