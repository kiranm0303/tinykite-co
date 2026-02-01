// lib/widgets/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/providers.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _selectedParity;
  DateTime? _selectedDate;
  bool _isLMD = false;
  String? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    final onboardingService = ref.read(onboardingServiceProvider);
    final profile = onboardingService.getProfile();
    _selectedParity = profile.parity;
    _selectedDate = profile.lmd ?? profile.dueDate;
    _isLMD = profile.lmd != null;
    _selectedLanguage = profile.language;
  }

  final List<String> _languages = [
    'English',
    'Telugu',
    'Tamil',
    'Hindi',
    'Kannada',
    'Malayalam',
  ];

  final List<Map<String, String>> _parityOptions = [
    {'value': 'first', 'label': 'First Child', 'emoji': '👶'},
    {'value': 'second', 'label': 'Second Child', 'emoji': '👶👶'},
    {'value': 'third', 'label': 'Third Child', 'emoji': '👶👶👶'},
    {'value': 'fourth_or_more', 'label': 'Fourth or More', 'emoji': '👶👶👶+'},
  ];

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = DateTime(now.year + 1);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        final colors = Theme.of(context).extension<AppThemeColors>()!;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colors.accent,
              onPrimary: Colors.white,
              surface: colors.surface,
              onSurface: colors.bodyText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveChanges() async {
    final onboardingService = ref.read(onboardingServiceProvider);

    if (_selectedDate != null) {
      if (_isLMD) {
        await onboardingService.updateLMD(_selectedDate!);
      } else {
        await onboardingService.updateDueDate(_selectedDate!);
      }
    }

    if (_selectedParity != null) {
      await onboardingService.updateParity(_selectedParity!);
    }

    if (_selectedLanguage != null) {
      await onboardingService.saveLanguage(_selectedLanguage!);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved successfully!')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;
    final onboardingService = ref.watch(onboardingServiceProvider);
    final profile = onboardingService.getProfile();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: colors.headerText,
          ),
        ),
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colors.headerText),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phone Number (Read-only)
              _buildSectionTitle('Phone Number', colors),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: profile.getFullPhoneNumber(),
                colors: colors,
              ),
              const SizedBox(height: 24),

              // Language (Editable)
              _buildSectionTitle('Language', colors),
              const SizedBox(height: 12),
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.tableBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          Icon(Icons.language, color: colors.accent, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: PopupMenuButton<String>(
                        offset: const Offset(0, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: colors.tableBorder),
                        ),
                        color: colors.surface,
                        elevation: 4,
                        constraints: const BoxConstraints(
                          minWidth: double.infinity,
                        ),
                        onSelected: (String value) {
                          setState(() => _selectedLanguage = value);
                        },
                        itemBuilder: (BuildContext context) {
                          return _languages.map((String language) {
                            return PopupMenuItem<String>(
                              value: language,
                              child: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  language,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: colors.bodyText,
                                    fontWeight: language == _selectedLanguage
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedLanguage ?? 'Select a language',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _selectedLanguage == null
                                      ? colors.placeholder
                                      : colors.bodyText,
                                  fontWeight: _selectedLanguage == null
                                      ? FontWeight.normal
                                      : FontWeight.w600,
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
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Due Date / LMD (Editable)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle(
                      _isLMD ? 'Last Menstrual Date' : 'Due Date', colors),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _isLMD = !_isLMD);
                    },
                    icon:
                        Icon(Icons.swap_horiz, size: 18, color: colors.accent),
                    label: Text(
                      'Switch to ${_isLMD ? "Due Date" : "LMD"}',
                      style: TextStyle(fontSize: 13, color: colors.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.tableBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.calendar_today,
                            color: colors.accent, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLMD ? 'Last Menstrual Date' : 'Due Date',
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.placeholder,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedDate != null
                                  ? DateFormat('MMMM dd, yyyy')
                                      .format(_selectedDate!)
                                  : 'Not set',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: colors.bodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit, color: colors.placeholder, size: 20),
                    ],
                  ),
                ),
              ),
              if (_isLMD && _selectedDate != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: colors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: colors.accent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Calculated Due Date: ${DateFormat('MMMM dd, yyyy').format(onboardingService.calculateDueDateFromLMD(_selectedDate!))}',
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.bodyText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Parity (Editable)
              _buildSectionTitle('Number of Children', colors),
              const SizedBox(height: 12),
              ..._parityOptions.map((option) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildParityCard(
                      option['value']!,
                      option['label']!,
                      option['emoji']!,
                      colors,
                    ),
                  )),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: colors.buttonGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, AppThemeColors colors) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: colors.headerText,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required AppThemeColors colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.tableBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: colors.accent, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.placeholder,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParityCard(
      String value, String label, String emoji, AppThemeColors colors) {
    final isSelected = _selectedParity == value;

    return InkWell(
      onTap: () => setState(() => _selectedParity = value),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.accent : colors.tableBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colors.accent : colors.tableBorder,
                  width: 2,
                ),
                gradient: isSelected ? colors.buttonGradient : null,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: colors.bodyText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
