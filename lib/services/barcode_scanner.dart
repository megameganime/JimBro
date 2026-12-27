import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Reads barcodes with the camera of a phone. Elsewhere, the user types the number: there is no
/// scanner for Windows and Linux, and browsers would have to load one from another website.
class BarcodeScanner {
  static BarcodeScanner instance = BarcodeScanner();

  bool get isAvailable => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Shows what the camera sees, and [onError] when it can't be used.
  Widget build({required ValueChanged<String> onScan, required Widget Function(bool isForbidden) onError}) =>
      _Camera(onScan: onScan, onError: onError);
}

class _Camera extends StatefulWidget {
  final ValueChanged<String> onScan;
  final Widget Function(bool isForbidden) onError;

  const _Camera({required this.onScan, required this.onError});

  @override
  State<_Camera> createState() => _CameraState();
}

class _CameraState extends State<_Camera> {
  // the ones on packaged food
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE],
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileScanner(
        controller: _controller,
        errorBuilder: (context, error) => widget.onError(error.errorCode == MobileScannerErrorCode.permissionDenied),
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            if (barcode.rawValue case final value?) return widget.onScan(value);
          }
        },
      );
}
