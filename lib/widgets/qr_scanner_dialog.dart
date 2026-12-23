import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/app_theme.dart';

/// Reusable camera QR / Barcode scanner dialog optimized for
/// Samsung Galaxy Tab A6 (2016), phones, and Flutter Web.
class QrScannerDialog extends StatefulWidget {
  final String title;
  final String subtitle;

  const QrScannerDialog({
    super.key,
    this.title = 'مسح باركود الطالب',
    this.subtitle = 'وجّه كاميرا التابلت نحو الباركود',
  });

  static Future<String?> scan(
    BuildContext context, {
    String title = 'مسح باركود الطالب',
    String subtitle = 'وجّه كاميرا التابلت نحو الباركود',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => QrScannerDialog(title: title, subtitle: subtitle),
    );
  }

  @override
  State<QrScannerDialog> createState() => _QrScannerDialogState();
}

class _QrScannerDialogState extends State<QrScannerDialog> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.code93,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.codabar,
      BarcodeFormat.itf,
      BarcodeFormat.qrCode,
    ],
  );
  bool _handled = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.primary,
              child: Row(
                children: [
                  const Icon(Icons.qr_code_scanner, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _torchOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      _controller.toggleTorch();
                      setState(() => _torchOn = !_torchOn);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.cameraswitch_outlined,
                        color: Colors.white),
                    onPressed: _controller.switchCamera,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Camera viewport
            SizedBox(
              height: 330,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  MobileScanner(
                    controller: _controller,
                    errorBuilder: (context, error) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.videocam_off_outlined,
                                  size: 48, color: Colors.redAccent),
                              const SizedBox(height: 10),
                              Text(
                                'تعذر تشغيل الكاميرا (${error.errorCode.name})',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'تأكد من منح صلاحية الكاميرا للتطبيق أو أدخل رقم الـ ID يدوياً.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontFamily: 'Cairo', fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    onDetect: (capture) {
                      if (_handled) return;
                      for (final barcode in capture.barcodes) {
                        final raw = barcode.rawValue?.trim();
                        if (raw != null && raw.isNotEmpty) {
                          _handled = true;
                          Navigator.pop(context, raw);
                          break;
                        }
                      }
                    },
                  ),
                  // Wide rectangular 1D Barcode targeting reticle
                  IgnorePointer(
                    child: Container(
                      width: 280,
                      height: 115,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primaryLight,
                          width: 2.5,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          color: AppColors.red.withAlpha(200),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
