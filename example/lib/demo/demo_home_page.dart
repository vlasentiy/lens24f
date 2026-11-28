import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lens24f/lens24f.dart';
import 'package:lens24f_example/integration/example_lens24.dart';
import 'package:lens24f_example/widgets/license_section.dart';
import 'package:lens24f_example/widgets/plugin_guide_section.dart';
import 'package:lens24f_example/widgets/scan_result_panel.dart';
import 'package:lens24f_example/widgets/section_header.dart';

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  bool _initializing = true;
  bool _usingLicenseKey = false;
  String? _initError;

  bool _licenseSectionExpanded = false;
  bool _guideSectionExpanded = false;

  String? _resultHeadline;
  String? _resultDetail;
  Uint8List? _cardImageBytes;

  @override
  void initState() {
    super.initState();
    _initLens24();
  }

  Future<void> _initLens24() async {
    final license = await resolveExampleLens24License();
    _usingLicenseKey = license != null;

    try {
      await Lens24f.init(license: license);
      if (!mounted) return;
      setState(() => _initializing = false);
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _initError = e.message ?? e.code;
        _licenseSectionExpanded = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _initError = e.toString();
        _licenseSectionExpanded = true;
      });
    }
  }

  Future<void> _scanCard() async {
    setState(() {
      _resultHeadline = null;
      _resultDetail = null;
      _cardImageBytes = null;
    });

    try {
      final result = await const Lens24f().scan(
        options: exampleCardScanOptions(),
      );
      if (!mounted) return;

      final presentation = presentScanResult(result);
      setState(() {
        _resultHeadline = presentation.headline;
        _resultDetail = presentation.detail;
        _cardImageBytes = presentation.cardImageBytes;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _resultHeadline = 'Plugin error';
        _resultDetail = '${e.code}: ${e.message}';
      });
    }
  }

  bool get _canScan => !_initializing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Lens24'),
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Card scanner demo',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Use a physical iPhone (iOS 15.6+) or Android phone with a '
                    'camera. Recognition is not available on the iOS Simulator.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton.icon(
                            onPressed: _canScan ? _scanCard : null,
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: _initializing
                                  ? SizedBox(
                                      key: const ValueKey('preparing'),
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colorScheme.onPrimary,
                                      ),
                                    )
                                  : const Icon(
                                      key: ValueKey('scan'),
                                      Icons.document_scanner_outlined,
                                    ),
                            ),
                            label: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                _initializing ? 'Preparing…' : 'Scan a card',
                                key: ValueKey(
                                  _initializing ? 'preparing' : 'ready',
                                ),
                              ),
                            ),
                          ),
                          if (_initError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'License init failed, but you can still scan in '
                              'evaluation mode (native license gate applies at '
                              'scan time).',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          ScanResultPanel(
                            headline: _resultHeadline,
                            detail: _resultDetail,
                            cardImageBytes: _cardImageBytes,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(label: 'Documentation'),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        LicenseSection(
                          expanded: _licenseSectionExpanded,
                          onExpandedChanged: (value) {
                            setState(() => _licenseSectionExpanded = value);
                          },
                          usingLicenseKey: _usingLicenseKey,
                          bootstrapping: _initializing,
                          initError: _initError,
                        ),
                        const Divider(height: 1),
                        PluginGuideSection(
                          expanded: _guideSectionExpanded,
                          onExpandedChanged: (value) {
                            setState(() => _guideSectionExpanded = value);
                          },
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
