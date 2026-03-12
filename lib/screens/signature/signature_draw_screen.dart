import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hand_signature/signature.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:doc_scanner/l10n/app_localizations.dart';

class SignatureDrawScreen extends StatefulWidget {
  const SignatureDrawScreen({super.key});

  @override
  State<SignatureDrawScreen> createState() => _SignatureDrawScreenState();
}

class _SignatureDrawScreenState extends State<SignatureDrawScreen> {
  final HandSignatureControl _control = HandSignatureControl();
  bool _isSaving = false;
  bool _hasDrawn = false;

  @override
  void initState() {
    super.initState();
    _control.addListener(_onControlChanged);
  }

  void _onControlChanged() {
    final drawn = _control.paths.isNotEmpty;
    if (drawn != _hasDrawn) {
      setState(() => _hasDrawn = drawn);
    }
  }

  @override
  void dispose() {
    _control.removeListener(_onControlChanged);
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l10n.drawSignature),
        actions: [
          TextButton(
            onPressed: (_isSaving || !_hasDrawn) ? null : _save,
            child: Text(
              l10n.done,
              style: TextStyle(
                color: !_hasDrawn ? Colors.white38 : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _GridPainter()),
                    ),
                    Positioned.fill(
                      child: HandSignature(
                        control: _control,
                        drawer: ShapeSignatureDrawer(
                          color: Colors.black,
                          width: 2.0,
                          maxWidth: 6.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _control.clear();
                        setState(() => _hasDrawn = false);
                      },
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.clearSignature),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed:
                          (_isSaving || !_hasDrawn) ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.saveSignature),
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

  Future<void> _save() async {
    if (_control.paths.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final imageData = await _control.toImage(
        color: Colors.black,
        background: Colors.transparent,
        fit: true,
        format: ImageByteFormat.png,
      );

      if (imageData == null) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }

      final bytes = imageData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final tempPath = p.join(
          tempDir.path, 'sig_${DateTime.now().millisecondsSinceEpoch}.png');
      await File(tempPath).writeAsBytes(bytes);

      if (mounted) Navigator.pop(context, tempPath);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 0.5;

    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final midPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      midPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
