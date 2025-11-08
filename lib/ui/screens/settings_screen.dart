import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/app_state.dart';
import '../../services/csv_service.dart';
import '../../models/transaction.dart';
import '../../models/category.dart';
import 'paywall_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final CsvService _csvService = CsvService();

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final t = appState.localizations.t;
    final settings = appState.settings;

    if (settings == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t('settings')),
      ),
      body: ListView(
        children: [
          // General Section
          _buildSectionHeader(t('general')),
          _buildLanguageTile(appState, t),
          _buildCurrencyTile(appState, t),
          const Divider(),

          // Appearance Section
          _buildSectionHeader(t('appearance')),
          _buildThemeTile(appState, t),
          _buildLargeFontTile(appState, t),
          const Divider(),

          // Security Section
          _buildSectionHeader(t('security')),
          _buildBiometricTile(appState, t),
          const Divider(),

          // Notifications Section
          _buildSectionHeader(t('notifications')),
          _buildNotificationsTile(appState, t),
          if (settings.notificationsEnabled)
            _buildReminderTimeTile(appState, t),
          const Divider(),

          // Data Management
          _buildSectionHeader(t('data_management')),
          _buildImportDataTile(t),
          _buildExportDataTile(t),
          const Divider(),

          // Premium Section
          _buildSectionHeader(t('premium')),
          _buildPremiumStatusTile(appState, t),
          const Divider(),

          // About Section
          _buildSectionHeader(t('about')),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(t('version')),
            subtitle: const Text('1.0.0'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade700,
        ),
      ),
    );
  }

  Widget _buildLanguageTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(t('language')),
      subtitle: Text(appState.locale == 'tr' ? 'Türkçe' : 'English'),
      onTap: () async {
        final selected = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(t('language')),
            children: [
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop('tr'),
                child: const Text('Türkçe'),
              ),
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop('en'),
                child: const Text('English'),
              ),
            ],
          ),
        );

        if (selected != null) {
          await appState.setLanguage(selected);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('settings_saved'))),
          );
        }
      },
    );
  }

  Widget _buildCurrencyTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    final currencyMap = {
      'TRY': '₺ Turkish Lira',
      'USD': '\$ US Dollar',
      'EUR': '€ Euro',
      'GBP': '£ British Pound',
    };

    return ListTile(
      leading: const Icon(Icons.attach_money),
      title: Text(t('currency')),
      subtitle: Text(currencyMap[appState.settings?.currencyCode] ?? 'TRY'),
      onTap: () async {
        final selected = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(t('currency')),
            children: currencyMap.entries.map((entry) {
              return SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(entry.key),
                child: Text(entry.value),
              );
            }).toList(),
          ),
        );

        if (selected != null) {
          await appState.setCurrency(selected);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('settings_saved'))),
          );
        }
      },
    );
  }

  Widget _buildThemeTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    final themeMap = {
      'light': t('light'),
      'dark': t('dark'),
      'system': t('system'),
    };

    return ListTile(
      leading: const Icon(Icons.palette),
      title: Text(t('theme')),
      subtitle: Text(themeMap[appState.settings?.themeMode] ?? t('system')),
      onTap: () async {
        final selected = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(t('theme')),
            children: themeMap.entries.map((entry) {
              return SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(entry.key),
                child: Text(entry.value),
              );
            }).toList(),
          ),
        );

        if (selected != null) {
          await appState.setTheme(selected);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('settings_saved'))),
          );
        }
      },
    );
  }

  Widget _buildLargeFontTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return SwitchListTile(
      secondary: const Icon(Icons.text_fields),
      title: Text(t('large_font')),
      value: appState.settings?.largeFontMode ?? false,
      onChanged: (value) async {
        if (appState.settings != null) {
          final updated = appState.settings!.copyWith(largeFontMode: value);
          await appState.updateSettings(updated);
        }
      },
    );
  }

  Widget _buildBiometricTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: Text(t('biometric_lock')),
      subtitle: Text(t('enable_biometric')),
      value: appState.settings?.biometricEnabled ?? false,
      onChanged: (value) async {
        if (value) {
          // Check if biometric is available
          final available = await _localAuth.canCheckBiometrics;
          if (!available) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(t('error_biometric_not_available'))),
            );
            return;
          }

          // Authenticate
          try {
            final authenticated = await _localAuth.authenticate(
              localizedReason: t('enable_biometric'),
              options: const AuthenticationOptions(
                stickyAuth: true,
                biometricOnly: true,
              ),
            );

            if (!authenticated) return;
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${t('error')}: $e')),
            );
            return;
          }
        }

        if (appState.settings != null) {
          final updated = appState.settings!.copyWith(biometricEnabled: value);
          await appState.updateSettings(updated);
        }
      },
    );
  }

  Widget _buildNotificationsTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    return SwitchListTile(
      secondary: const Icon(Icons.notifications),
      title: Text(t('notifications')),
      subtitle: Text(t('enable_notifications')),
      value: appState.settings?.notificationsEnabled ?? true,
      onChanged: (value) async {
        if (appState.settings != null) {
          final updated = appState.settings!.copyWith(notificationsEnabled: value);
          await appState.updateSettings(updated);
        }
      },
    );
  }

  Widget _buildReminderTimeTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    final settings = appState.settings;
    final timeText = settings?.reminderHour != null && settings?.reminderMinute != null
        ? '${settings!.reminderHour!.toString().padLeft(2, '0')}:${settings.reminderMinute!.toString().padLeft(2, '0')}'
        : t('set_reminder');

    return ListTile(
      leading: const Icon(Icons.alarm),
      title: Text(t('reminder_time')),
      subtitle: Text(timeText),
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: settings?.reminderHour != null && settings?.reminderMinute != null
              ? TimeOfDay(hour: settings!.reminderHour!, minute: settings.reminderMinute!)
              : const TimeOfDay(hour: 20, minute: 0),
        );

        if (time != null && settings != null) {
          final updated = settings.copyWith(
            reminderHour: time.hour,
            reminderMinute: time.minute,
          );
          await appState.updateSettings(updated);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('settings_saved'))),
          );
        }
      },
    );
  }

  Widget _buildImportDataTile(String Function(String, {Map<String, dynamic>? params}) t) {
    return ListTile(
      leading: const Icon(Icons.upload_file),
      title: Text(t('import_data')),
      subtitle: const Text('CSV dosyasından veri içe aktar'),
      onTap: () => _handleImportCsv(t),
    );
  }

  Widget _buildExportDataTile(String Function(String, {Map<String, dynamic>? params}) t) {
    return ListTile(
      leading: const Icon(Icons.download),
      title: Text(t('export_data')),
      subtitle: const Text('Tüm verileri CSV olarak dışa aktar'),
      onTap: () => _handleExportCsv(t),
    );
  }

  Future<void> _handleImportCsv(String Function(String, {Map<String, dynamic>? params}) t) async {
    try {
      // Pick CSV file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.path == null) return;

      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Import data
      final csvFile = await _csvService.importTransactions(
        await Future.value(file.path).then((path) => File(path!)),
      );

      // Process imported data
      final appState = Provider.of<AppState>(context, listen: false);
      int imported = 0;
      
      for (var data in csvFile) {
        // Find category by name
        final categoryName = data['categoryName'] as String;
        final category = appState.categories.firstWhere(
          (c) => c.name == categoryName,
          orElse: () => appState.categories.first,
        );

        final transaction = Transaction(
          date: data['date'] as DateTime,
          amount: data['amount'] as double,
          type: data['type'] as TxType,
          categoryId: category.id,
          note: data['note'] as String?,
          isRecurring: data['isRecurring'] as bool,
        );

        await appState.addTransaction(transaction);
        imported++;
      }

      Navigator.of(context).pop(); // Close loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ $imported işlem içe aktarıldı'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loading if open
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${t('error')}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleExportCsv(String Function(String, {Map<String, dynamic>? params}) t) async {
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final categories = <int, Category>{};
      for (var tx in appState.transactions) {
        final cat = appState.getCategoryById(tx.categoryId);
        if (cat != null) {
          categories[tx.categoryId] = cat;
        }
      }

      final csvFile = await _csvService.exportTransactions(
        transactions: appState.transactions,
        categories: categories,
      );

      Navigator.of(context).pop(); // Close loading

      // Share file
      await Share.shareXFiles([XFile(csvFile.path)], text: 'Tüm İşlemler');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('export_success')),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loading if open
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${t('error')}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPremiumStatusTile(
    AppState appState,
    String Function(String, {Map<String, dynamic>? params}) t,
  ) {
    final isPremium = appState.isPremium;

    return Card(
      margin: const EdgeInsets.all(16),
      color: isPremium ? Colors.amber.shade50 : null,
      child: ListTile(
        leading: Icon(
          isPremium ? Icons.star : Icons.star_border,
          color: isPremium ? Colors.amber : null,
          size: 32,
        ),
        title: Text(
          isPremium ? t('premium_plan') : t('free_plan'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: isPremium
            ? Text(t('premium_status'))
            : Text(t('upgrade_to_premium')),
        trailing: !isPremium
            ? ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PaywallScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
                child: Text(t('go_premium')),
              )
            : null,
      ),
    );
  }
}
