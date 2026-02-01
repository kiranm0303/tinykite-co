// lib/widgets/onboarding/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../services/providers.dart';
import 'onboarding_progress_bar.dart';
import 'icon_circle.dart';
import 'gradient_button.dart';
import 'language_screen.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class OTPScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String countryCode;

  const OTPScreen({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  final _otpController = TextEditingController();
  bool _isValid = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_validateOTP);
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _validateOTP() {
    setState(() {
      _isValid = _otpController.text.length >= 4;
    });
  }

  Future<void> _verifyOTP() async {
    if (!_isValid) return;

    setState(() => _isLoading = true);

    // Simulate OTP verification delay
    await Future.delayed(const Duration(milliseconds: 800));

    // In a real app, you would verify the OTP with your backend here
    // For now, we accept any 4+ digit code
    final onboardingService = ref.read(onboardingServiceProvider);
    await onboardingService.savePhoneNumber(
        widget.phoneNumber, widget.countryCode);

    if (!mounted) return;

    setState(() => _isLoading = false);

    // Navigate to language screen
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LanguageScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            const OnboardingProgressBar(currentStep: 1),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const IconCircle(icon: Icons.phone_outlined),
                    const SizedBox(height: 32),
                    Text(
                      'Welcome',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: colors.headerText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enter the OTP sent to your phone',
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.placeholder,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Enter OTP',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8,
                        color: colors.bodyText,
                      ),
                      decoration: InputDecoration(
                        hintText: '0000',
                        hintStyle: TextStyle(
                          color: colors.placeholder.withValues(alpha: 0.5),
                          letterSpacing: 8,
                        ),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: colors.accent, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: colors.accent.withValues(alpha: 0.5),
                              width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: colors.accent, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      text: 'Verify & Continue',
                      icon: Icons.arrow_forward,
                      onPressed: _isValid ? _verifyOTP : null,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Back to Phone Number',
                        style: TextStyle(
                          fontSize: 15,
                          color: colors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
