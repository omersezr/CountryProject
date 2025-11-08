import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('unlock_premium')),
        backgroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.amber.shade400, Colors.amber.shade100],
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.star, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    t('unlock_premium'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('start_trial'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Features List
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('premium_features'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildFeatureItem(
                    Icons.psychology,
                    t('unlimited_ai'),
                    'AI ile sınırsız bütçe analizi ve öneriler',
                  ),
                  _buildFeatureItem(
                    Icons.analytics,
                    t('advanced_reports'),
                    'Gelişmiş grafikler ve trend analizleri',
                  ),
                  _buildFeatureItem(
                    Icons.folder_special,
                    t('sub_budgets'),
                    'Alt kategoriler ile detaylı bütçe takibi',
                  ),
                  _buildFeatureItem(
                    Icons.flag,
                    t('smart_goals'),
                    'Akıllı hedef planlama ve öneriler',
                  ),
                  _buildFeatureItem(
                    Icons.picture_as_pdf,
                    t('pdf_export'),
                    'PDF formatında rapor dışa aktarma',
                  ),
                  _buildFeatureItem(
                    Icons.cloud_upload,
                    t('cloud_backup_feature'),
                    'Verilerinizi bulutta yedekleyin',
                  ),
                  _buildFeatureItem(
                    Icons.widgets,
                    t('custom_widgets'),
                    'Ana ekran widget desteği',
                  ),
                  _buildFeatureItem(
                    Icons.block,
                    t('no_ads'),
                    'Reklamsız deneyim',
                  ),
                  _buildFeatureItem(
                    Icons.support_agent,
                    t('priority_support'),
                    'Öncelikli müşteri desteği',
                  ),
                ],
              ),
            ),

            // Pricing (Mock)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildPricingCard(
                    'Aylık',
                    '₺49.99',
                    '/ay',
                    false,
                  ),
                  const SizedBox(height: 12),
                  _buildPricingCard(
                    'Yıllık',
                    '₺399.99',
                    '/yıl',
                    true,
                    savings: '33%',
                  ),
                ],
              ),
            ),

            // CTA Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _handleSubscribe(context, appState, t),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        t('start_trial'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      // TODO: Implement restore purchase
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(t('restore_purchase'))),
                      );
                    },
                    child: Text(t('restore_purchase')),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '7 gün ücretsiz deneme, sonrasında iptal edilebilir',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.amber.shade700),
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
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(
    String period,
    String price,
    String suffix,
    bool isPopular, {
    String? savings,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isPopular ? Colors.amber : Colors.grey.shade300,
          width: isPopular ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Row(
          children: [
            Text(
              period,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (savings != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Save $savings',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black),
            children: [
              TextSpan(
                text: price,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: suffix,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubscribe(
    BuildContext context,
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) async {
    // TODO: Implement actual subscription flow with RevenueCat
    // For now, just enable premium for 7 days trial
    
    await appState.setPremium(true);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 Premium aktif edildi! 7 günlük deneme başladı.'),
        backgroundColor: Colors.green,
      ),
    );
    
    Navigator.of(context).pop();
  }
}

