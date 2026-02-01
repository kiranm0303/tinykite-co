# Agent Guidelines for Mobile Platform

This document outlines the architectural and stylistic rules that ALL AI agents (Antigravity, Cursor, Claude, etc.) must follow when working on this repository.

## 1. Design System (`packages/flutter/design_system`)

### Naming Convention
- **Prefix**: All public widgets, classes, and enums MUST be prefixed with `TinyKite`.
    - `TinyKiteButton`, `TinyKiteScaffold`, `TinyKiteTheme`, etc.
- **Files**: File names must match the class name in snake_case.
    - `tiny_kite_button.dart`, `tiny_kite_theme.dart`.

### Platform Agnosticism
- **No Direct Framework Dependencies**: Feature packages (like `auth_kit`) MUST NOT depend directly on `Material` or `Cupertino` widgets for their UI.
- **Abstraction**: Always use `TinyKite*` widgets from `design_system`.
    - Use `TinyKiteScaffold` instead of `Scaffold`.
    - Use `TinyKiteButton` instead of `ElevatedButton`.
    - Use `TinyKiteTextField` instead of `TextField`.
- **Adaptive Logic**: The `design_system` is responsible for platform-specific rendering (iOS vs. Android).

### Theming
- **Global Scope**: The app is wrapped in `TinyKiteThemeScope`.
- **Access**: Access the theme via `TinyKiteTheme.of(context)`.
    - `final colors = TinyKiteTheme.of(context).colors;`
- **Overrides**: The theme supports overrides for `colors` and `typography`.
    - Use `TinyKiteColors.copyWith` to modify specific colors.
    - Pass overrides to `DefaultTinyKiteTheme` constructor.

## 2. Package Architecture

### `auth_kit`
- **Pure Dart Logic**: Core logic (`AuthProvider`, `AuthConfig`) should be separate from UI.
- **UI Layer**: `LoginScreen` and other widgets must use `TinyKite` components.
- **Configuration**: Use `AuthConfig` to toggle features (e.g., `enablePhoneAuth`).

## 3. Testing
- **Widget Tests**: Verify that `TinyKite` widgets render the correct platform-specific underlying widget (e.g., `Scaffold` on Android, `CupertinoPageScaffold` on iOS).
- **Unit Tests**: Test logic independent of UI.

## 4. General Coding Standards
- **Lints**: Follow the project's analysis options (zero warnings).
- **Imports**: Use relative imports within packages, and package imports across packages.
