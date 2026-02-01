import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppRole {
  none,
  monitor,
  viewer;

  static AppRole fromString(String value) {
    return AppRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppRole.none,
    );
  }
}

class RoleNotifier extends StateNotifier<AppRole> {
  RoleNotifier() : super(AppRole.none) {
    _loadRole();
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    final roleString = prefs.getString('app_role');
    if (roleString != null) {
      state = AppRole.fromString(roleString);
    }
  }

  Future<void> setRole(AppRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_role', role.name);
    state = role;
  }
}

final roleProvider = StateNotifierProvider<RoleNotifier, AppRole>((ref) {
  return RoleNotifier();
});
