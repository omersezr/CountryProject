import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/app_state.dart';
import '../../widgets/consent_dialog.dart';

/// Onboarding flow for new users (3 screens)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _skipOnboarding() {
    _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _finishOnboarding() async {
    final appState = Provider.of<AppState>(context, listen: false);
    
    // Show GDPR consent dialog
    final consent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ConsentDialog(),
    );

    if (consent == true) {
      // Mark onboarding as complete
      await appState.settings.put('onboardingComplete', true);
      
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Provider.of<AppState>(context).t;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            if (_currentPage < 2)
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(t('skip')),
                ),
              ),
            
            // Page view
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildWelcomePage(t),
                  _buildFeaturesPage(t),
                  _buildSetupPage(t),
                ],
              ),
            ),
            
            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            
            const SizedBox(height: 16),
            
            // Next button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _currentPage < 2 ? t('next') : t('get_started'),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage(Function t) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.account_balance_wallet,
            size: 120,
            color: Colors.blue,
          ),
          const SizedBox(height: 32),
          Text(
            '🎉 ${t('welcome_to_cuzdanim')}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            t('onboarding_welcome_subtitle'),
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesPage(Function t) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.auto_awesome,
            size: 100,
            color: Colors.amber,
          ),
          const SizedBox(height: 32),
          Text(
            '✨ ${t('features')}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          _buildFeatureItem(
            icon: Icons.bar_chart,
            title: t('onboarding_feature_charts'),
            subtitle: t('onboarding_feature_charts_desc'),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.smart_toy,
            title: t('onboarding_feature_ai'),
            subtitle: t('onboarding_feature_ai_desc'),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.mic,
            title: t('onboarding_feature_voice'),
            subtitle: t('onboarding_feature_voice_desc'),
          ),
          const SizedBox(height: 16),
          _buildFeatureItem(
            icon: Icons.notifications_active,
            title: t('onboarding_feature_reminders'),
            subtitle: t('onboarding_feature_reminders_desc'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.blue),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSetupPage(Function t) {
    final appState = Provider.of<AppState>(context);
    
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.rocket_launch,
            size: 100,
            color: Colors.green,
          ),
          const SizedBox(height: 32),
          Text(
            '🚀 ${t('lets_start')}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          
          // Currency selection
          Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money),
              title: Text(t('currency')),
              trailing: DropdownButton<String>(
                value: appState.settings.value?.currencyCode ?? 'TRY',
                items: const [
                  DropdownMenuItem(value: 'TRY', child: Text('🇹🇷 TRY')),
                  DropdownMenuItem(value: 'USD', child: Text('🇺🇸 USD')),
                  DropdownMenuItem(value: 'EUR', child: Text('🇪🇺 EUR')),
                  DropdownMenuItem(value: 'GBP', child: Text('🇬🇧 GBP')),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    await appState.updateCurrency(value);
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Language selection
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(t('language')),
              trailing: DropdownButton<String>(
                value: appState.settings.value?.locale ?? 'tr',
                items: const [
                  DropdownMenuItem(value: 'tr', child: Text('🇹🇷 Türkçe')),
                  DropdownMenuItem(value: 'en', child: Text('🇺🇸 English')),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    await appState.updateLocale(value);
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Notifications toggle
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications_active),
              title: Text(t('enable_reminders')),
              subtitle: Text(t('daily_budget_reminders')),
              value: appState.settings.value?.reminderTime != null,
              onChanged: (value) async {
                if (value) {
                  await appState.updateReminderTime(const TimeOfDay(hour: 20, minute: 0));
                } else {
                  await appState.updateReminderTime(null);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

