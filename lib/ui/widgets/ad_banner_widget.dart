import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/ad_service.dart';

/// Ad Banner Widget
/// Shows banner ad at bottom of screen for Free users only
/// Premium users never see this widget
class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  final AdService _adService = AdService();
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  Future<void> _loadAd() async {
    final appState = Provider.of<AppState>(context, listen: false);
    
    // Don't show ads for Premium users
    if (appState.settings.value?.isPremium ?? false) {
      return;
    }

    final ad = await _adService.loadBannerAd();
    if (ad != null && mounted) {
      setState(() {
        _bannerAd = ad;
        _isLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _adService.disposeBanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    // Premium users don't see ads
    if (appState.settings.value?.isPremium ?? false) {
      return const SizedBox.shrink();
    }

    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Column(
        children: [
          // "Remove Ads" hint
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed('/paywall');
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 2),
              color: Colors.blue.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, size: 12, color: Colors.blue.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Reklamları kaldırmak ister misin? Premium\'a geç →',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Ad banner
          Expanded(
            child: AdWidget(ad: _bannerAd!),
          ),
        ],
      ),
    );
  }
}

