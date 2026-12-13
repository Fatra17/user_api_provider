import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user.
///
/// Class ini menggunakan [ChangeNotifier] untuk memberitahu
/// listener saat state berubah.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;
  UserProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();
  // State
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _isDataLoaded = false;
  // Getter
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;
  String get searchQuery => _searchQuery;
  bool get isDataLoaded => _isDataLoaded;
  List<User> get users {
    if (_searchQuery.isEmpty) {
      return _users;
    }
    final query = _searchQuery.toLowerCase();
    return _users.where((user) {
      return user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query);
    }).toList();
  }

  /// Memuat daftar user dari API.
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDataLoaded && !forceRefresh && _users.isNotEmpty) {
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _users = await _apiService.getUsers();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh data user.
  Future<void> refresh() async {
    await fetchUsers(forceRefresh: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Menutup resource.
  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
