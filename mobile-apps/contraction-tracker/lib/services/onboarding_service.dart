// lib/services/onboarding_service.dart
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/user_profile.dart';

class OnboardingService extends ChangeNotifier {
  final Box<UserProfile> _box;
  UserProfile? _profile;

  // Constructor with dependency injection
  // Allows passing mock box for testing, or uses real box by default
  OnboardingService({Box<UserProfile>? profileBox})
      : _box = profileBox ?? Hive.box<UserProfile>('userProfileBox') {
    _loadProfile();
  }

  void _loadProfile() {
    if (_box.isEmpty) {
      _profile = UserProfile();
      _box.put('profile', _profile!);
    } else {
      _profile = _box.get('profile');
    }
  }

  UserProfile get profile => _profile ?? UserProfile();

  // Onboarding completion status
  bool get isOnboardingComplete => _profile?.isOnboardingComplete ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    _profile?.isOnboardingComplete = value;
    await _profile?.save();
    notifyListeners();
  }

  // Phone number
  String? get phoneNumber => _profile?.phoneNumber;
  String? get countryCode => _profile?.countryCode;

  Future<void> savePhoneNumber(String phone, String countryCode) async {
    _profile?.phoneNumber = phone;
    _profile?.countryCode = countryCode;
    await _profile?.save();
    notifyListeners();
  }

  // Language
  String? get language => _profile?.language;

  Future<void> saveLanguage(String language) async {
    _profile?.language = language;
    await _profile?.save();
    notifyListeners();
  }

  // Due date and LMD
  DateTime? get dueDate => _profile?.dueDate;
  DateTime? get lmd => _profile?.lmd;

  Future<void> saveDueDate(DateTime dueDate) async {
    _profile?.dueDate = dueDate;
    await _profile?.save();
    notifyListeners();
  }

  Future<void> saveLMD(DateTime lmd) async {
    _profile?.lmd = lmd;
    // Calculate and save due date (LMD + 280 days)
    final dueDate = lmd.add(const Duration(days: 280));
    _profile?.dueDate = dueDate;
    await _profile?.save();
    notifyListeners();
  }

  // Parity
  String? get parity => _profile?.parity;

  Future<void> saveParity(String parity) async {
    _profile?.parity = parity;
    await _profile?.save();
    notifyListeners();
  }

  // Auth token (for future backend integration)
  String? get authToken => _profile?.authToken;

  Future<void> saveAuthToken(String token) async {
    _profile?.authToken = token;
    await _profile?.save();
    notifyListeners();
  }

  // Calculate due date from LMD
  DateTime calculateDueDateFromLMD(DateTime lmd) {
    return lmd.add(const Duration(days: 280)); // 40 weeks = 280 days
  }

  // Reset onboarding (for testing)
  Future<void> resetOnboarding() async {
    _profile?.phoneNumber = null;
    _profile?.countryCode = null;
    _profile?.language = null;
    _profile?.dueDate = null;
    _profile?.lmd = null;
    _profile?.parity = null;
    _profile?.authToken = null;
    _profile?.isOnboardingComplete = false;
    await _profile?.save();
    notifyListeners();
  }

  // Get full profile for display
  UserProfile getProfile() {
    return _profile ?? UserProfile();
  }

  // Update profile fields
  Future<void> updateDueDate(DateTime dueDate) async {
    _profile?.dueDate = dueDate;
    _profile?.lmd = null; // Clear LMD if setting due date directly
    await _profile?.save();
    notifyListeners();
  }

  Future<void> updateLMD(DateTime lmd) async {
    _profile?.lmd = lmd;
    _profile?.dueDate = calculateDueDateFromLMD(lmd);
    await _profile?.save();
    notifyListeners();
  }

  Future<void> updateParity(String parity) async {
    _profile?.parity = parity;
    await _profile?.save();
    notifyListeners();
  }

  // Calculate gestational age in weeks
  int getGestationalAgeInWeeks() {
    final due = dueDate;
    if (due == null) return 0;

    final now = DateTime.now();
    // Total pregnancy duration is 280 days (40 weeks)
    // Days remaining = DueDate - Now
    final remainingDays = due.difference(now).inDays;

    // Days pregnant = 280 - remainingDays
    final daysPregnant = 280 - remainingDays;

    // Weeks pregnant = daysPregnant / 7
    if (daysPregnant <= 0) return 0;
    return (daysPregnant / 7).floor();
  }
}
