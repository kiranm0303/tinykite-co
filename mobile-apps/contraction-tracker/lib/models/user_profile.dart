// lib/models/user_profile.dart
import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String? phoneNumber;

  @HiveField(1)
  String? countryCode;

  @HiveField(2)
  String? language;

  @HiveField(3)
  DateTime? dueDate;

  @HiveField(4)
  DateTime? lmd;

  @HiveField(5)
  String? parity;

  @HiveField(6)
  String? authToken;

  @HiveField(7)
  bool isOnboardingComplete;

  UserProfile({
    this.phoneNumber,
    this.countryCode,
    this.language,
    this.dueDate,
    this.lmd,
    this.parity,
    this.authToken,
    this.isOnboardingComplete = false,
  });

  // Helper method to calculate due date from LMD
  DateTime? calculateDueDateFromLMD() {
    if (lmd != null) {
      return lmd!.add(const Duration(days: 280));
    }
    return null;
  }

  // Helper to get display name for parity
  String getParityDisplayName() {
    switch (parity) {
      case 'first':
        return 'First Child';
      case 'second':
        return 'Second Child';
      case 'third':
        return 'Third Child';
      case 'fourth_or_more':
        return 'Fourth or More';
      default:
        return 'Not specified';
    }
  }

  // Helper to get full phone number
  String getFullPhoneNumber() {
    if (phoneNumber != null && countryCode != null) {
      return '$countryCode $phoneNumber';
    }
    return phoneNumber ?? 'Not provided';
  }
}
