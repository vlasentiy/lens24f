import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lens24f/lens24f.dart';
import 'package:lens24f_example/integration/example_lens24.dart';
import 'package:lens24f_example/widgets/integration_checklist_section.dart';
import 'package:lens24f_example/widgets/license_section.dart';
import 'package:lens24f_example/widgets/scan_result_panel.dart';
import 'package:lens24f_example/widgets/section_header.dart';

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _lens24f = const Lens24f();

  bool _bootstrapping = true;
  Lens24Bootstrap? _bootstrap;

  bool _licenseSectionExpanded = false;
  bool _checklistExpanded = false;

  String? _resultHeadline;
  String? _resultDetail;
  Uint8List? _cardImageBytes;

  @override
  void initState() {
    super.initState();
    _startBootstrap();
  }

  Future<void> _startBootstrap() async {
    final result = await bootstrapLens24(_lens24f);
    if (!mounted) return;
    setState(() {
      _bootstrapping = false;
      _bootstrap = result;
      if (result.initError != null) {
        _licenseSectionExpanded = true;
      }
    });
  }

  Future<void> _scanCard() async {
    setState(() {
      _resultHeadline = null;
      _resultDetail = null;
      _cardImageBytes = null;
    });

    try {
      final result = await _lens24f.scan(options: exampleCardScanOptions());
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

  bool get _canScan => !_bootstrapping && (_bootstrap?.isReady ?? false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bootstrap = _bootstrap;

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
                    'Use a physical iOS or Android device with a camera.',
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
                              child: _bootstrapping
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
                                _bootstrapping ? 'Preparing…' : 'Scan a card',
                                key: ValueKey(
                                  _bootstrapping ? 'preparing' : 'ready',
                                ),
                              ),
                            ),
                          ),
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
                  const SectionHeader(label: 'Setup'),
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
                          usingLicenseKey: bootstrap?.usingLicenseKey ?? false,
                          bootstrapping: _bootstrapping,
                          initError: bootstrap?.initError,
                        ),
                        const Divider(height: 1),
                        IntegrationChecklistSection(
                          expanded: _checklistExpanded,
                          onExpandedChanged: (value) {
                            setState(() => _checklistExpanded = value);
                          },
                        ),
                      ],
                    ),
                  ),
                  if (bootstrap?.nativePluginVersion != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Native plugin ${bootstrap!.nativePluginVersion}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
