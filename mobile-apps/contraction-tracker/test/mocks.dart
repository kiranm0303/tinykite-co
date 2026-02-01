// Generate mocks for testing
// Run: flutter pub run build_runner build
import 'package:flutter_application_1/models/contraction.dart';
import 'package:flutter_application_1/models/user_profile.dart';
import 'package:hive/hive.dart';
import 'package:mockito/annotations.dart';

// This will generate mock classes for Box<Contraction> and Box<UserProfile>
@GenerateMocks([
  Box,
], customMocks: [
  MockSpec<Box<Contraction>>(as: #MockContractionBox),
  MockSpec<Box<UserProfile>>(as: #MockUserProfileBox),
])
void main() {}
