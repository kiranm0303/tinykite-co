import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart' show Icons; // Only for IconData
import 'package:design_system/design_system.dart';
import '../auth_config.dart';
import '../auth_provider.dart';

class LoginScreen extends StatefulWidget {
  final AuthConfig config;
  final AuthProvider authProvider;
  final ValueChanged<AuthUser>? onLoginSuccess;

  const LoginScreen({
    super.key,
    this.config = const AuthConfig(),
    required this.authProvider,
    this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}



class _LoginScreenState extends State<LoginScreen> {
  late TinyKiteTheme _theme;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController(); // New field
  final _phoneController = TextEditingController();
  final _smsCodeController = TextEditingController();
  
  bool _isLoading = false;
  String? _error;
  bool _isPhoneAuthMode = false;
  bool _isSignUpMode = false; // Toggle for Sign Up
  String? _verificationId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = TinyKiteTheme.of(context);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailAuth() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      if (_isSignUpMode) {
        if (_passwordController.text != _confirmPasswordController.text) {
          throw Exception('Passwords do not match');
        }
        await widget.authProvider.signUpWithEmailAndPassword(
          _emailController.text,
          _passwordController.text,
        );
      } else {
        await widget.authProvider.signInWithEmailAndPassword(
          _emailController.text,
          _passwordController.text,
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSendSmsCode() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authProvider.verifyPhoneNumber(
        _phoneController.text,
        onCodeSent: (verificationId) {
          if (mounted) {
            setState(() {
              _verificationId = verificationId;
              _isLoading = false;
            });
          }
        },
        onVerificationFailed: (e) {
          if (mounted) {
            setState(() {
              _error = e.toString();
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleVerifySmsCode() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authProvider.signInWithPhone(
        _phoneController.text,
        _smsCodeController.text,
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSocialSignIn(SocialProvider provider) async {
     setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authProvider.signInWithSocial(provider.name);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _theme.colors;
    final typography = _theme.typography;

    return TinyKiteScaffold(
      backgroundColor: colors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isSignUpMode ? 'Create Account' : 'Welcome Back',
                  style: typography.textTheme.headlineMedium?.copyWith(
                    color: colors.onBackground,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _error!,
                      style: typography.textTheme.bodyMedium?.copyWith(color: colors.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                if (widget.config.enableEmailAuth && !_isPhoneAuthMode) ...[
                  TinyKiteTextField(
                    controller: _emailController,
                    labelText: 'Email',
                    prefixIcon: TinyKiteIcon(Icons.email_outlined, color: colors.onSurface.withValues(alpha: 0.7)),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  TinyKiteTextField(
                    controller: _passwordController,
                    labelText: 'Password',
                    prefixIcon: TinyKiteIcon(Icons.lock_outline, color: colors.onSurface.withValues(alpha: 0.7)),
                    obscureText: true,
                  ),
                  if (_isSignUpMode) ...[
                    const SizedBox(height: 16),
                    TinyKiteTextField(
                      controller: _confirmPasswordController,
                      labelText: 'Confirm Password',
                      prefixIcon: TinyKiteIcon(Icons.lock_outline, color: colors.onSurface.withValues(alpha: 0.7)),
                      obscureText: true,
                    ),
                  ],
                  const SizedBox(height: 24),
                  TinyKiteButton(
                    onPressed: _isLoading ? null : _handleEmailAuth,
                    text: _isSignUpMode ? 'Sign Up' : 'Sign In',
                    isLoading: _isLoading,
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  const SizedBox(height: 16),
                  TinyKiteButton(
                    onPressed: () {
                      setState(() {
                        _isSignUpMode = !_isSignUpMode;
                        _error = null;
                      });
                    },
                    text: _isSignUpMode ? 'Already have an account? Sign In' : 'Don\'t have an account? Sign Up',
                    variant: TinyKiteButtonVariant.text,
                  ),
                ],

                if (widget.config.enablePhoneAuth && _isPhoneAuthMode) ...[
                   if (_verificationId == null) ...[
                      TinyKiteTextField(
                        controller: _phoneController,
                        labelText: 'Phone Number',
                        hintText: '+1 555 010 9999',
                        prefixIcon: TinyKiteIcon(Icons.phone_outlined, color: colors.onSurface.withValues(alpha: 0.7)),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 24),
                      TinyKiteButton(
                        onPressed: _isLoading ? null : _handleSendSmsCode,
                        text: 'Send Code',
                        isLoading: _isLoading,
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                      ),
                   ] else ...[
                      TinyKiteTextField(
                        controller: _smsCodeController,
                        labelText: 'SMS Code',
                        prefixIcon: TinyKiteIcon(Icons.sms_outlined, color: colors.onSurface.withValues(alpha: 0.7)),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),
                      TinyKiteButton(
                        onPressed: _isLoading ? null : _handleVerifySmsCode,
                        text: 'Verify',
                        isLoading: _isLoading,
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                      ),
                      TinyKiteButton(
                        onPressed: () => setState(() => _verificationId = null),
                        text: 'Change Phone Number',
                        variant: TinyKiteButtonVariant.text,
                      ),
                   ],
                ],

                if (widget.config.enableEmailAuth && widget.config.enablePhoneAuth) ...[
                  const SizedBox(height: 16),
                  TinyKiteButton(
                    onPressed: () {
                      setState(() {
                        _isPhoneAuthMode = !_isPhoneAuthMode;
                        _verificationId = null;
                        _error = null;
                      });
                    },
                    text: _isPhoneAuthMode ? 'Use Email instead' : 'Use Phone Number instead',
                    variant: TinyKiteButtonVariant.text,
                  ),
                ],

                if (widget.config.socialProviders.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(child: TinyKiteDivider(color: colors.onBackground.withValues(alpha: 0.2))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Or continue with',
                          style: typography.textTheme.bodyMedium?.copyWith(
                            color: colors.onBackground.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(child: TinyKiteDivider(color: colors.onBackground.withValues(alpha: 0.2))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...widget.config.socialProviders
                    .where((provider) {
                      // Hide Apple Sign In on Android
                      if (provider == SocialProvider.apple && defaultTargetPlatform == TargetPlatform.android) {
                        return false;
                      }
                      return true;
                    })
                    .map((provider) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TinyKiteButton(
                      onPressed: _isLoading ? null : () => _handleSocialSignIn(provider),
                      text: 'Sign in with ${_getSocialName(provider)}',
                      icon: TinyKiteIcon(_getSocialIcon(provider)),
                      variant: TinyKiteButtonVariant.outline,
                      foregroundColor: colors.onBackground,
                    ),
                  )),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getSocialIcon(SocialProvider provider) {
    switch (provider) {
      case SocialProvider.google: return Icons.g_mobiledata; // Placeholder
      case SocialProvider.apple: return Icons.apple;
      case SocialProvider.facebook: return Icons.facebook;
      case SocialProvider.github: return Icons.code;
    }
  }

  String _getSocialName(SocialProvider provider) {
    switch (provider) {
      case SocialProvider.google: return 'Google';
      case SocialProvider.apple: return 'Apple';
      case SocialProvider.facebook: return 'Facebook';
      case SocialProvider.github: return 'GitHub';
    }
  }
}
