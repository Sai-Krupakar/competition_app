import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final _authService = AuthService();
  
  UserProfile? _currentUser;
  bool _isAuthenticated = false;
  bool _isLoading = false;

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get isAdmin => _currentUser?.role == 'admin';

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        _currentUser = await _authService.getUserProfile(user.id);
        _isAuthenticated = true;
      } else {
        _currentUser = null;
        _isAuthenticated = false;
      }
    } catch (e) {
      _currentUser = null;
      _isAuthenticated = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userId = await _authService.signIn(email, password);
      if (userId != null) {
        _currentUser = await _authService.getUserProfile(userId);
        _isAuthenticated = true;
      }
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userId = await _authService.signUp(
        email: email,
        password: password,
        username: username,
        fullName: fullName,
      );
      
      if (userId != null) {
        _currentUser = await _authService.getUserProfile(userId);
        _isAuthenticated = true;
      }
      
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<String?> updateProfile({
    String? username,
    String? fullName,
    String? bio,
    String? avatarUrl,
  }) async {
    if (_currentUser == null) return 'Not authenticated';

    try {
      await _authService.updateProfile(
        userId: _currentUser!.id,
        username: username,
        fullName: fullName,
        bio: bio,
        avatarUrl: avatarUrl,
      );

      _currentUser = await _authService.getUserProfile(_currentUser!.id);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
