// Library for the TinyKite Design System
library design_system;

export 'src/theme/tiny_kite_theme.dart';
export 'src/theme/tiny_kite_colors.dart';
export 'src/theme/tiny_kite_typography.dart';
export 'src/theme/tiny_kite_theme_scope.dart';
export 'src/theme/tiny_kite_theme_provider.dart';
export 'src/widgets/tiny_kite_scaffold.dart';
export 'src/widgets/tiny_kite_app_bar.dart';
export 'src/widgets/tiny_kite_avatar.dart';
export 'src/widgets/tiny_kite_button.dart';
export 'src/widgets/tiny_kite_card.dart';
export 'src/widgets/tiny_kite_empty_state.dart';
export 'src/widgets/tiny_kite_settings_tile.dart';
export 'src/widgets/tiny_kite_tag.dart';
export 'src/widgets/tiny_kite_text_field.dart';
export 'src/widgets/tiny_kite_divider.dart';
export 'src/widgets/tiny_kite_gradient_button.dart';
export 'src/widgets/tiny_kite_icon_circle.dart';
export 'src/widgets/tiny_kite_progress_bar.dart';

// Exporting Material library but hiding Scaffold and AppBar to enforce Design System usage
export 'package:flutter/material.dart' hide Scaffold, AppBar;
