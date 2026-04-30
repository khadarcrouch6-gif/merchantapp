import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerWidget extends StatefulWidget {
  const BarcodeScannerWidget({super.key});

  @override
  State<BarcodeScannerWidget> createState() => _BarcodeScannerWidgetState();
}

class _BarcodeScannerWidgetState extends State<BarcodeScannerWidget> {
  bool isScanned = false;
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: controller,
            builder: (context, state, child) {
              return IconButton(
                icon: _getTorchIcon(state.torchState),
                onPressed: () => controller.toggleTorch(),
              );
            },
          ),
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: controller,
            builder: (context, state, child) {
              return IconButton(
                icon: _getCameraIcon(state.cameraDirection),
                onPressed: () => controller.switchCamera(),
              );
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          if (isScanned) return;
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              setState(() => isScanned = true);
              Navigator.pop(context, barcode.rawValue);
              break;
            }
          }
        },
      ),
    );
  }

  Widget _getTorchIcon(TorchState state) {
    switch (state) {
      case TorchState.off:
        return const Icon(Icons.flash_off, color: Colors.grey);
      case TorchState.on:
        return const Icon(Icons.flash_on, color: Colors.yellow);
      case TorchState.unavailable:
        return const Icon(Icons.flash_off, color: Colors.red);
      case TorchState.auto:
        return const Icon(Icons.flash_auto, color: Colors.blue);
    }
  }

  Widget _getCameraIcon(CameraFacing direction) {
    switch (direction) {
      case CameraFacing.front:
        return const Icon(Icons.camera_front);
      case CameraFacing.back:
        return const Icon(Icons.camera_rear);
    }
  }
}
