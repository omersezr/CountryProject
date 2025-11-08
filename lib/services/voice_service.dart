import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

/// Voice service for speech-to-text and text-to-speech
class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  bool _isInitialized = false;
  bool _isListening = false;

  bool get isListening => _isListening;

  /// Initialize speech recognition
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      _isInitialized = await _speech.initialize(
        onError: (error) => print('Speech recognition error: $error'),
        onStatus: (status) => print('Speech status: $status'),
      );
      
      // Configure TTS
      await _tts.setLanguage('tr-TR');
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      
      return _isInitialized;
    } catch (e) {
      print('Error initializing voice service: $e');
      return false;
    }
  }

  /// Start listening for voice input
  Future<void> startListening({
    required Function(String) onResult,
    String locale = 'tr-TR',
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return;
    }

    if (_isListening) return;

    try {
      _isListening = true;
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            onResult(result.recognizedWords);
          }
        },
        localeId: locale,
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
      );
    } catch (e) {
      print('Error starting voice recognition: $e');
      _isListening = false;
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }
  }

  /// Parse voice input to transaction data
  /// Example: "Today 120 TL market expense" or "Bugün 120 TL market harcaması"
  Map<String, dynamic>? parseVoiceInput(String input, String locale) {
    final inputLower = input.toLowerCase();
    
    // Extract amount (look for numbers)
    final amountRegex = RegExp(r'(\d+(?:[.,]\d+)?)');
    final amountMatch = amountRegex.firstMatch(inputLower);
    
    if (amountMatch == null) return null;
    
    final amountStr = amountMatch.group(1)!.replaceAll(',', '.');
    final amount = double.tryParse(amountStr);
    
    if (amount == null || amount <= 0) return null;

    // Determine transaction type
    bool isExpense = true;
    if (locale == 'tr-TR' || locale == 'tr') {
      if (inputLower.contains('gelir') || inputLower.contains('kazanç') || inputLower.contains('maaş')) {
        isExpense = false;
      }
    } else {
      if (inputLower.contains('income') || inputLower.contains('salary') || inputLower.contains('earning')) {
        isExpense = false;
      }
    }

    // Extract category keywords
    String? categoryHint;
    if (locale == 'tr-TR' || locale == 'tr') {
      if (inputLower.contains('market') || inputLower.contains('yemek') || inputLower.contains('yiyecek')) {
        categoryHint = 'food';
      } else if (inputLower.contains('ulaşım') || inputLower.contains('taksi') || inputLower.contains('otobüs')) {
        categoryHint = 'transport';
      } else if (inputLower.contains('fatura') || inputLower.contains('elektrik') || inputLower.contains('su')) {
        categoryHint = 'bills';
      } else if (inputLower.contains('eğlence') || inputLower.contains('sinema') || inputLower.contains('film')) {
        categoryHint = 'entertainment';
      }
    } else {
      if (inputLower.contains('food') || inputLower.contains('restaurant') || inputLower.contains('market')) {
        categoryHint = 'food';
      } else if (inputLower.contains('transport') || inputLower.contains('taxi') || inputLower.contains('bus')) {
        categoryHint = 'transport';
      } else if (inputLower.contains('bill') || inputLower.contains('electricity') || inputLower.contains('water')) {
        categoryHint = 'bills';
      } else if (inputLower.contains('entertainment') || inputLower.contains('movie') || inputLower.contains('cinema')) {
        categoryHint = 'entertainment';
      }
    }

    // Extract date (today, yesterday, etc.)
    DateTime date = DateTime.now();
    if (locale == 'tr-TR' || locale == 'tr') {
      if (inputLower.contains('dün')) {
        date = DateTime.now().subtract(const Duration(days: 1));
      }
    } else {
      if (inputLower.contains('yesterday')) {
        date = DateTime.now().subtract(const Duration(days: 1));
      }
    }

    return {
      'amount': amount,
      'isExpense': isExpense,
      'categoryHint': categoryHint,
      'date': date,
      'note': input,
    };
  }

  /// Text-to-speech
  Future<void> speak(String text, {String locale = 'tr-TR'}) async {
    try {
      await _tts.setLanguage(locale);
      await _tts.speak(text);
    } catch (e) {
      print('Error in text-to-speech: $e');
    }
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  /// Check if speech recognition is available
  Future<bool> isAvailable() async {
    return await _speech.initialize();
  }

  /// Get available locales
  Future<List<String>> getAvailableLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    final locales = await _speech.locales();
    return locales.map((l) => l.localeId).toList();
  }

  void dispose() {
    _speech.stop();
    _tts.stop();
  }
}

