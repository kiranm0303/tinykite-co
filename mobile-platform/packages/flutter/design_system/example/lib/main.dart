import 'package:design_system/design_system.dart';

void main() {
  runApp(const DesignSystemExampleApp());
}

class DesignSystemExampleApp extends StatelessWidget {
  const DesignSystemExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return TinyKiteThemeProvider(
      child: Builder(
        builder: (context) {
          final theme = TinyKiteThemeScope.of(context);
          return MaterialApp(
            title: 'TinyKite Design System',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: theme.colors.primary,
              ),
              useMaterial3: true,
            ),
            home: const DesignSystemExampleHome(),
          );
        },
      ),
    );
  }
}

class DesignSystemExampleHome extends StatefulWidget {
  const DesignSystemExampleHome({super.key});

  @override
  State<DesignSystemExampleHome> createState() =>
      _DesignSystemExampleHomeState();
}

class _DesignSystemExampleHomeState extends State<DesignSystemExampleHome> {
  final TextEditingController _textController = TextEditingController();
  int _currentStep = 1;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TinyKiteThemeScope.of(context);

    return TinyKiteScaffold(
      appBar: TinyKiteAppBar(
        title: Text(
          'Design System Demo',
          style: theme.typography.textTheme.titleLarge?.copyWith(
            color: theme.colors.onPrimary,
          ),
        ),
        leading: TinyKiteIcon(
          Icons.menu,
          color: theme.colors.onPrimary,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Buttons Section
            Text(
              'Buttons',
              style: theme.typography.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            TinyKiteButton(
              text: 'Primary Button',
              onPressed: () {},
            ),
            const SizedBox(height: 12),
            TinyKiteGradientButton(
              text: 'Gradient Button',
              onPressed: () {},
            ),
            const SizedBox(height: 24),

            // Text Fields Section
            TinyKiteDivider(),
            const SizedBox(height: 24),
            Text(
              'Text Fields',
              style: theme.typography.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            TinyKiteTextField(
              controller: _textController,
              labelText: 'Enter text',
              hintText: 'Type something...',
            ),
            const SizedBox(height: 24),

            // Icons Section
            TinyKiteDivider(),
            const SizedBox(height: 24),
            Text(
              'Icons',
              style: theme.typography.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TinyKiteIconCircle(
                  icon: Icons.favorite,
                ),
                TinyKiteIconCircle(
                  icon: Icons.star,
                ),
                TinyKiteIconCircle(
                  icon: Icons.settings,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Progress Bar Section
            TinyKiteDivider(),
            const SizedBox(height: 24),
            Text(
              'Progress Bar',
              style: theme.typography.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            TinyKiteProgressBar(
              currentStep: _currentStep,
              totalSteps: 5,
              onStepTapped: (step) {
                setState(() {
                  _currentStep = step;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TinyKiteButton(
                  text: 'Previous',
                  onPressed: () {
                    setState(() {
                      if (_currentStep > 1) _currentStep--;
                    });
                  },
                ),
                const SizedBox(width: 16),
                TinyKiteButton(
                  text: 'Next',
                  onPressed: () {
                    setState(() {
                      if (_currentStep < 5) _currentStep++;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Typography Section
            TinyKiteDivider(),
            const SizedBox(height: 24),
            Text(
              'Typography',
              style: theme.typography.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Display Large',
              style: theme.typography.textTheme.displayLarge,
            ),
            Text(
              'Headline Medium',
              style: theme.typography.textTheme.headlineMedium,
            ),
            Text(
              'Body Large',
              style: theme.typography.textTheme.bodyLarge,
            ),
            Text(
              'Body Medium',
              style: theme.typography.textTheme.bodyMedium,
            ),
            Text(
              'Label Small',
              style: theme.typography.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
