import 'dart:io';
import 'package:flutter/material.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';

class SignaturePlacementResult {
  final double x;
  final double y;
  final double width;
  final double height;

  SignaturePlacementResult({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

class SignaturePlacementScreen extends StatefulWidget {
  final String signaturePath;
  final String backgroundImagePath;

  const SignaturePlacementScreen({
    super.key,
    required this.signaturePath,
    required this.backgroundImagePath,
  });

  @override
  State<SignaturePlacementScreen> createState() =>
      _SignaturePlacementScreenState();
}

class _SignaturePlacementScreenState extends State<SignaturePlacementScreen> {
  double _sigX = 0.3;
  double _sigY = 0.6;
  double _sigW = 0.35;
  double _sigH = 0.12;
  double _strokeScale = 1.0;

  static const double _baseW = 0.35;
  static const double _baseH = 0.12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(l10n.placeSignature),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _confirm,
            child: Text(
              l10n.done,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              l10n.pinchToResize,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final areaW = constraints.maxWidth;
                  final areaH = constraints.maxHeight;

                  final sigLeft = _sigX * areaW;
                  final sigTop = _sigY * areaH;
                  final sigWidth = _sigW * areaW;
                  final sigHeight = _sigH * areaH;

                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Image.file(
                          File(widget.backgroundImagePath),
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        left: sigLeft,
                        top: sigTop,
                        width: sigWidth,
                        height: sigHeight,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _sigX += details.delta.dx / areaW;
                              _sigY += details.delta.dy / areaH;
                              _sigX = _sigX.clamp(0.0, 1.0 - _sigW);
                              _sigY = _sigY.clamp(0.0, 1.0 - _sigH);
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: Colors.blue, width: 2),
                            ),
                            child: Image.file(
                              File(widget.signaturePath),
                              fit: BoxFit.contain,
                              errorBuilder: (_, e, st) => const Icon(
                                  Icons.broken_image,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: sigLeft + sigWidth - 18,
                        top: sigTop + sigHeight - 18,
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            setState(() {
                              _sigW += details.delta.dx / areaW;
                              _sigH += details.delta.dy / areaH;
                              _sigW = _sigW.clamp(0.06, 1.0 - _sigX);
                              _sigH = _sigH.clamp(0.04, 1.0 - _sigY);
                            });
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.open_in_full,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Container(
            color: Colors.grey[900],
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.line_weight, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.strokeWidth,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Expanded(
                  child: Slider(
                    value: _strokeScale,
                    min: 0.4,
                    max: 2.5,
                    divisions: 21,
                    onChanged: (val) {
                      setState(() {
                        _strokeScale = val;
                        _sigW = (_baseW * _strokeScale).clamp(0.06, 1.0 - _sigX);
                        _sigH = (_baseH * _strokeScale).clamp(0.04, 1.0 - _sigY);
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _confirm,
                      child: Text(l10n.done),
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

  void _confirm() {
    Navigator.pop(
      context,
      SignaturePlacementResult(
        x: _sigX,
        y: _sigY,
        width: _sigW,
        height: _sigH,
      ),
    );
  }
}
