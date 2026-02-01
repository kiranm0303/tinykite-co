import 'package:flutter_test/flutter_test.dart';
import 'package:auth_kit/auth_kit.dart';

void main() {
  group('AuthConfig', () {
    test('defaults are correct', () {
      const config = AuthConfig();
      expect(config.enablePhoneAuth, true);
      expect(config.enableEmailAuth, true);
      expect(config.socialProviders, isEmpty);
    });

    test('custom values are preserved', () {
      const config = AuthConfig(
        enablePhoneAuth: false,
        enableEmailAuth: false,
        socialProviders: [SocialProvider.google],
        googleClientId: 'client-id',
      );
      expect(config.enablePhoneAuth, false);
      expect(config.enableEmailAuth, false);
      expect(config.socialProviders, contains(SocialProvider.google));
      expect(config.googleClientId, 'client-id');
    });
  });
}
