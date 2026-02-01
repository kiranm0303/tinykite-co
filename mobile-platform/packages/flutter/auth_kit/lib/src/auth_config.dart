

enum SocialProvider {
  google,
  apple,
  facebook,
  github,
}

class AuthConfig {
  final bool enablePhoneAuth;
  final bool enableEmailAuth;
  final List<SocialProvider> socialProviders;
  final String? googleClientId;
  final String? appleServiceId;
  
  // Add other configuration keys as needed for different providers (AWS, Firebase, etc.)
  final Map<String, dynamic> providerConfig;

  const AuthConfig({
    this.enablePhoneAuth = true,
    this.enableEmailAuth = true,
    this.socialProviders = const [],
    this.googleClientId,
    this.appleServiceId,
    this.providerConfig = const {},
  });
}
