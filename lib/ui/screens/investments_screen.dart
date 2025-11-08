import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/currency_service.dart';

/// Investments tracking screen for forex, gold, and crypto
class InvestmentsScreen extends StatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  bool _isLoading = true;
  Map<String, double>? _exchangeRates;
  Map<String, double>? _cryptoPrices;
  double? _goldPrice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final rates = await CurrencyService.getExchangeRates(baseCurrency: 'TRY');
      final crypto = await CurrencyService.getCryptoPrices();
      final gold = await CurrencyService.getGoldPrice();

      setState(() {
        _exchangeRates = rates;
        _cryptoPrices = crypto;
        _goldPrice = gold;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yatırımlar & Döviz'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPrices,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Hata: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadPrices,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPrices,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildSectionHeader('💱 Döviz Kurları'),
                      _buildForexCard('USD', 'Amerikan Doları', _getRate('USD')),
                      _buildForexCard('EUR', 'Euro', _getRate('EUR')),
                      _buildForexCard('GBP', 'İngiliz Sterlini', _getRate('GBP')),
                      
                      const SizedBox(height: 24),
                      _buildSectionHeader('🪙 Altın'),
                      _buildGoldCard(),
                      
                      const SizedBox(height: 24),
                      _buildSectionHeader('₿ Kripto Para'),
                      _buildCryptoCard('BTC', 'Bitcoin', _cryptoPrices?['BTC']),
                      _buildCryptoCard('ETH', 'Ethereum', _cryptoPrices?['ETH']),
                      _buildCryptoCard('USDT', 'Tether', _cryptoPrices?['USDT']),
                      
                      const SizedBox(height: 24),
                      _buildInfoCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildForexCard(String code, String name, double? rate) {
    final currencyFormatter = NumberFormat('#,##0.00', 'tr_TR');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            code,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Text('1 $code'),
        trailing: rate != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₺${currencyFormatter.format(1 / rate)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'TRY',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              )
            : const Text('--'),
      ),
    );
  }

  Widget _buildGoldCard() {
    final currencyFormatter = NumberFormat('#,##0.00', 'tr_TR');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.amber.shade50,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.amber.shade200,
          child: const Icon(Icons.diamond, color: Colors.amber),
        ),
        title: const Text('Gram Altın'),
        subtitle: const Text('1 Gram'),
        trailing: _goldPrice != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₺${currencyFormatter.format(_goldPrice)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const Text(
                    'TRY',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              )
            : const Text('--'),
      ),
    );
  }

  Widget _buildCryptoCard(String symbol, String name, double? price) {
    final currencyFormatter = NumberFormat('#,##0.00', 'tr_TR');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange.shade100,
          child: Text(
            symbol[0],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Text(symbol),
        trailing: price != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₺${currencyFormatter.format(price)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'TRY',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              )
            : const Text('--'),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  'Bilgilendirme',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '• Kurlar anlık olarak güncellenmektedir\n'
              '• Veriler ücretsiz API\'lerden alınmaktadır\n'
              '• Yatırım tavsiyesi değildir\n'
              '• Premium üyelikte portföy takibi açılacak',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  double? _getRate(String currency) {
    final rate = _exchangeRates?[currency];
    return rate != null && rate > 0 ? rate : null;
  }
}

