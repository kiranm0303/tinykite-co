# Mobile Platform

Framework-agnostic shared packages for mobile development across multiple technology stacks.

## Overview

This repository hosts shared, reusable packages that can be consumed by applications built with different frameworks including Flutter, React Native, native iOS/Android, and web.

## Repository Structure

```
mobile-platform/
├── packages/
│   ├── flutter/          # Flutter-specific packages
│   ├── react-native/     # React Native packages (coming soon)
│   ├── native-ios/       # Native iOS packages (coming soon)
│   ├── native-android/   # Native Android packages (coming soon)
│   └── web/              # Web packages (coming soon)
└── README.md
```

## Flutter Packages

### Epic 1: Core Design System and UX
- **design_system** - Colors, typography, spacing, components and branding
- **navigation_kit** - Navigation patterns and routing helpers
- **auth_kit** - Reusable login and auth flows with pluggable backends
- **forms_kit** - Form handling, validation and error presentation
- **localization_kit** - Shared localization mechanism
- **accessibility_kit** - Accessibility helpers and enforcement rules

### Epic 2: Networking and Data Platform
- **http_common** - Low-level HTTP utilities and abstractions
- **api_client_kit** - Higher-level API client patterns
- **storage_kit** - Secure and non-secure key-value storage abstraction
- **database_kit** - Unified interface for local databases and migrations
- **config_kit** - Runtime configuration and feature flags
- **serialization_kit** - JSON and data serialization utilities

### Epic 3: State, Domain and Error Handling
- **state_management_kit** - State management patterns and utilities
- **domain_models** - Shared domain models and entities
- **error_handling_kit** - Error handling patterns and utilities
- **logging_kit** - Consistent logging infrastructure

### Epic 4: Product Integrations and Features
- **analytics_kit** - Unified analytics interface with pluggable backends
- **crash_reporting_kit** - Crash reporting and error tracking
- **notifications_kit** - Push and local notification support
- **payments_kit** - Payment processing integration
- **media_kit** - Media handling (image, video, audio) utilities
- **maps_kit** - Maps and location services integration

### Epic 5: Performance, Testing and Quality
- **perf_monitoring_kit** - Performance monitoring and profiling tools
- **testing_kit** - Comprehensive testing utilities including UI helpers

### Epic 6: Build, CI and App Scaffolding
- **build_config_kit** - Standardized build configuration
- **ci_cd_kit** - CI/CD pipeline templates and utilities
- **app_template_kit** - App scaffolding templates and generators

### Epic 7: Security and Identity
- **security_kit** - Security utilities and cryptography helpers
- **permissions_kit** - Permissions handling across platforms
- **identity_kit** - Identity and user profile management

## Package Consumption

All packages expose clean, versioned APIs and are consumable via git tags.

### Using Packages in Your App

Each package can be consumed independently via git tags. To add a package to your Flutter app:

```yaml
dependencies:
  design_system:
    git:
      url: https://github.com/tinykite-co/mobile-platform.git
      ref: design_system-v1.0.0
      path: packages/flutter/design_system
```

## Versioning

Each package is versioned independently using git tags with the format:
```
{package_name}-v{version}
```

For example:
- `design_system-v1.0.0`
- `auth_kit-v2.1.0`
- `navigation_kit-v1.5.2`

See [VERSIONING.md](VERSIONING.md) for detailed versioning guidelines.

## Package Development

### Guidelines

1. **Framework Independence**: Packages must not depend on other framework-specific packages
2. **Clean APIs**: Each package must expose a clear, well-documented public API
3. **Versioning**: Use semantic versioning for all packages
4. **Documentation**: Include comprehensive documentation and usage examples
5. **Testing**: All packages must include unit and integration tests

### Creating a New Package

1. Create the package directory structure under the appropriate framework folder
2. Implement the package with clear interfaces and documentation
3. Add tests and examples
4. Create a git tag when ready to release
5. Update the main README with package information

## Contributing

See each package's README for specific contribution guidelines.

## License

See individual package licenses.
