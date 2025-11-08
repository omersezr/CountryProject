import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';

/// GDPR Consent Dialog
/// Shown on first app launch to comply with EU regulations
class ConsentDialog extends StatefulWidget {
  const ConsentDialog({super.key});

  @override
  State<ConsentDialog> createState() => _ConsentDialogState();
}

class _ConsentDialogState extends State<ConsentDialog> {
  bool _analyticsConsent = true;
  bool _personalizedAdsConsent = true;

  @override
  Widget build(BuildContext context) {
    final t = Provider.of<AppState>(context).t;
    final theme = Theme.of(context);
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.privacy_tip,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t('privacy_consent'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Description
              Text(
                t('consent_description'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Analytics consent
              CheckboxListTile(
                value: _analyticsConsent,
                onChanged: (value) {
                  setState(() {
                    _analyticsConsent = value ?? false;
                  });
                },
                title: Text(
                  t('analytics_consent_title'),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  t('analytics_consent_desc'),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              
              const Divider(),
              
              // Personalized ads consent (Free tier only)
              CheckboxListTile(
                value: _personalizedAdsConsent,
                onChanged: (value) {
                  setState(() {
                    _personalizedAdsConsent = value ?? false;
                  });
                },
                title: Text(
                  t('personalized_ads_title'),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  t('personalized_ads_desc'),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              
              const SizedBox(height: 16),
              
              // Privacy policy link
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  children: [
                    TextSpan(text: t('consent_agreement')),
                    const TextSpan(text: ' '),
                    TextSpan(
                      text: t('privacy_policy'),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = _openPrivacyPolicy,
                    ),
                    const TextSpan(text: ' ${t('and')} '),
                    TextSpan(
                      text: t('terms_of_service'),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = _openTermsOfService,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(t('reject')),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _saveConsent();
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                    child: Text(t('accept')),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Essential info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t('consent_essential_info'),
                        style: const TextStyle(fontSize: 11, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveConsent() {
    // TODO: Save consent preferences to settings
    // This should be integrated with your privacy management system
    print('Analytics consent: $_analyticsConsent');
    print('Personalized ads consent: $_personalizedAdsConsent');
  }

  void _openPrivacyPolicy() {
    // TODO: Open privacy policy URL
    // launch('https://cuzdanim.app/privacy');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Privacy Policy - Coming soon'),
      ),
    );
  }

  void _openTermsOfService() {
    // TODO: Open terms of service URL
    // launch('https://cuzdanim.app/terms');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terms of Service - Coming soon'),
      ),
    );
  }
}

