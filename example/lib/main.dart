import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lens24f/lens24f.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  String _scanStatus = 'Not scanned';
  Uint8List? _cardImageBytes;
  final _lens24fPlugin = Lens24f();

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    try {
      // Evaluation: no license. After purchase:
      // await Lens24f.init(license: 'L24.1....');
      await Lens24f.init();
      platformVersion =
          await _lens24fPlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  Future<void> _scanCard() async {
    try {
      final result = await _lens24fPlugin.scan(
        options: CardScanOptions(
          scanExpirationDate: true,
          scanCardHolder: true,
          vibrationEnabled: true,
          saveCardImage: true,
          frameColor: Colors.lightBlueAccent,
          localization: CardScanLocalization(
            toolbarTitle: 'Scan card',
            scanHint: 'Align the card inside the frame',
            manualInputButtonText: 'Manual input',
            bottomHint: 'Scan the card or enter the card details manually',
          ),
        ),
      );
      if (!mounted) return;

      switch (result) {
        case CardScanSuccess(:final card):
          setState(() {
            _scanStatus =
                '${card.cardNumber}\n${card.cardHolderName ?? ''}\n${card.expirationDate ?? ''}';
            _cardImageBytes = _decodeCardImage(card.cardImageBase64);
          });
        case CardScanCancelled():
          setState(() {
            _scanStatus = 'Scan cancelled';
            _cardImageBytes = null;
          });
        case CardScanManualInput():
          setState(() {
            _scanStatus = 'Manual input selected';
            _cardImageBytes = null;
          });
        case CardScanFailure(:final message):
          setState(() {
            _scanStatus = message;
            _cardImageBytes = null;
          });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _scanStatus = '${e.code}: ${e.message}';
        _cardImageBytes = null;
      });
    }
  }

  Uint8List? _decodeCardImage(String? cardImageBase64) {
    if (cardImageBase64 == null || cardImageBase64.isEmpty) {
      return null;
    }
    try {
      return base64Decode(cardImageBase64);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('Running on: $_platformVersion'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _scanCard,
                    child: const Text('Scan card'),
                  ),
                  const SizedBox(height: 16),
                  Text(_scanStatus, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  if (_cardImageBytes != null) ...[
                    const Text('Scanned card image'),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: AspectRatio(
                        aspectRatio: 1.586,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            _cardImageBytes!,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
