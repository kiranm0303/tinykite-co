// lib/services/providers.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contraction_service.dart';
import 'onboarding_service.dart';

// ChangeNotifier provider so UI reacts to notifyListeners()
final contractionServiceProvider =
    ChangeNotifierProvider<ContractionService>((ref) {
  return ContractionService();
});

// ThemeMode provider (light/dark toggle, defaults to system)
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// Onboarding service provider
final onboardingServiceProvider =
    ChangeNotifierProvider<OnboardingService>((ref) {
  throw UnimplementedError('OnboardingService must be overridden');
});
