import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/scanner/presentation/scanned_hive_screen.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanHiveScreen extends StatefulWidget {
  const ScanHiveScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ScanHiveScreen> createState() => _ScanHiveScreenState();
}

class _ScanHiveScreenState extends State<ScanHiveScreen> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );

  bool _isResolving = false;
  String? _lastCode;
  final TextEditingController _manualCodeController = TextEditingController();

  @override
  void dispose() {
    _manualCodeController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qrScanner),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.48),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.58),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BrandTheme.night.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: BrandTheme.cyan.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.scanAHiveCode,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.alignHiveQr,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: BrandTheme.muted,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.scanningTip,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: BrandTheme.cyan,
                              ),
                        ),
                        if (_lastCode != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            l10n.scannedCodeLabel(_lastCode!),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: BrandTheme.text,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BrandTheme.night.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: BrandTheme.cyan.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _manualCodeController,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.hiveCode,
                            hintText: 'BV-01 / hive:12',
                          ),
                          onSubmitted: (_) => _submitManualCode(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isResolving ? null : _submitManualCode,
                            icon: const Icon(Icons.keyboard_outlined),
                            label: Text(l10n.enterCodeManually),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: BrandTheme.mint,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BrandTheme.mint.withValues(alpha: 0.18),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (_isResolving)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: BrandTheme.panelSoft.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                          const SizedBox(width: 12),
                          Text(l10n.searchingHive),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isResolving || capture.barcodes.isEmpty) return;

    final rawValue = capture.barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;
    await _resolveCode(rawValue);
  }

  Future<void> _resolveCode(String rawValue) async {
    setState(() {
      _isResolving = true;
      _lastCode = rawValue;
    });

    final hive = await _findHiveForCode(rawValue);
    if (!mounted) return;

    if (hive == null) {
      final messenger = ScaffoldMessenger.of(context);
      final message = _messageForCode(rawValue);
      await _controller.stop();
      messenger.showSnackBar(SnackBar(content: Text(message)));
      await Future<void>.delayed(const Duration(milliseconds: 700));
      await _controller.start();
      if (mounted) {
        setState(() {
          _isResolving = false;
        });
      }
      return;
    }

    await _controller.stop();
    if (!mounted) return;
    setState(() {
      _isResolving = false;
    });
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ScannedHiveScreen(
          appState: widget.appState,
          hive: hive,
          scannedCode: rawValue,
        ),
      ),
    );
  }

  Future<void> _submitManualCode() async {
    final code = _manualCodeController.text.trim();
    if (code.isEmpty || _isResolving) return;
    await _resolveCode(code);
  }

  Future<Hive?> _findHiveForCode(String rawValue) async {
    final normalized = rawValue.trim();
    final allHives = await widget.appState.fetchAllHives();

    final parsedId = _extractHiveId(normalized);
    if (parsedId != null) {
      for (final hive in allHives) {
        if (hive.id == parsedId) return hive;
      }
    }

    final normalizedCode = normalized.toLowerCase();
    for (final hive in allHives) {
      if (hive.name.toLowerCase() == normalizedCode) return hive;
    }

    return null;
  }

  int? _extractHiveId(String rawValue) {
    if (rawValue.startsWith('hive:')) {
      return int.tryParse(rawValue.substring(5));
    }
    return int.tryParse(rawValue);
  }

  String _messageForCode(String rawValue) {
    final l10n = context.l10n;
    final hasBeeActShape = rawValue.startsWith('hive:') || int.tryParse(rawValue) != null;
    return hasBeeActShape ? l10n.hiveNotFound : l10n.invalidQrCode;
  }
}
