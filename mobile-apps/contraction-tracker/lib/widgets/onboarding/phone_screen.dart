// lib/widgets/onboarding/phone_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import 'onboarding_progress_bar.dart';
import 'icon_circle.dart';
import 'gradient_button.dart';
import 'otp_screen.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+91';
  bool _isValid = false;

  final List<Map<String, String>> _countryCodes = [
    {'code': '+1', 'country': 'US', 'length': '10'},
    {'code': '+91', 'country': 'IN', 'length': '10'},
    {'code': '+44', 'country': 'UK', 'length': '10'},
    {'code': '+61', 'country': 'AU', 'length': '9'},
    {'code': '+81', 'country': 'JP', 'length': '10'},
  ];

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_validatePhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _validatePhone() {
    final phone = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
    final selected = _countryCodes.firstWhere(
      (c) => c['code'] == _selectedCountryCode,
      orElse: () => {'length': '10'},
    );
    setState(() {
      _isValid = phone.length == int.parse(selected['length']!);
    });
  }

  void _sendOTP() {
    if (_isValid) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => OTPScreen(
            phoneNumber: _phoneController.text,
            countryCode: _selectedCountryCode,
          ),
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
                      'Enter your phone number to get started',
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
                        'Phone Number',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.bodyText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 120, // Fixed width to prevent layout shift
                          height: 56, // Fixed height to prevent layout shift
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.tableBorder),
                          ),
                          child: PopupMenuButton<String>(
                            offset: const Offset(0, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: colors.tableBorder),
                            ),
                            color: colors.surface,
                            elevation: 4,
                            constraints: const BoxConstraints(
                              minWidth: 120,
                            ),
                            onSelected: (String value) {
                              setState(() => _selectedCountryCode = value);
                              _validatePhone();
                            },
                            itemBuilder: (BuildContext context) {
                              return _countryCodes.map((country) {
                                return PopupMenuItem<String>(
                                  value: country['code'],
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      '${country['code']} ${country['country']}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: colors.bodyText,
                                        fontWeight: country['code'] ==
                                                _selectedCountryCode
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList();
                            },
                            child: Container(
                              width: double.infinity,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedCountryCode,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colors.bodyText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: colors.bodyText,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(
                                int.parse(_countryCodes.firstWhere(
                                  (c) => c['code'] == _selectedCountryCode,
                                  orElse: () => {'length': '15'},
                                )['length']!),
                              ),
                            ],
                            style: TextStyle(
                              fontSize: 16,
                              color: colors.bodyText,
                            ),
                            decoration: InputDecoration(
                              hintText: '(555) 000-0000',
                              hintStyle: TextStyle(color: colors.placeholder),
                              filled: true,
                              fillColor: colors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: colors.tableBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: colors.tableBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: colors.accent, width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      text: 'Send OTP',
                      icon: Icons.arrow_forward,
                      onPressed: _isValid ? _sendOTP : null,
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
