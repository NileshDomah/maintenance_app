import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/machine.dart';

/// Shows a printable QR code for one machine. "Download" saves a PNG to
/// the device's documents folder; "Print" sends it straight to a printer
/// dialog via the `printing` package, useful for attaching the code to
/// the equipment on the spot.
class MachineQrScreen extends StatefulWidget {
  const MachineQrScreen({super.key, required this.machine});

  final Machine machine;

  @override
  State<MachineQrScreen> createState() => _MachineQrScreenState();
}

class _MachineQrScreenState extends State<MachineQrScreen> {
  final _qrKey = GlobalKey();

  Future<Uint8List> _captureQrPng() async {
    final boundary =
        _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 6);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _download() async {
    final bytes = await _captureQrPng();
    final dir = await getApplicationDocumentsDirectory();
    final safeAssetId =
        widget.machine.assetId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final file = File('${dir.path}/qr_$safeAssetId.png');
    await file.writeAsBytes(bytes);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Saved to ${file.path}')));
    }
  }

  Future<void> _print() async {
    final bytes = await _captureQrPng();
    await Printing.layoutPdf(onLayout: (format) async => bytes);
  }

  @override
  Widget build(BuildContext context) {
    final machine = widget.machine;
    return Scaffold(
      appBar: AppBar(title: Text('QR Code · ${machine.name}')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: _qrKey,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    QrImageView(data: machine.qrCodeData, size: 220),
                    const SizedBox(height: 12),
                    Text(machine.assetId,
                        style:
                            const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(machine.name),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download),
                  label: const Text('Download PNG'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _print,
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
