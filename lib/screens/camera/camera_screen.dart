import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/camera_provider.dart';
import '../filter/filter_screen.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScanning());
  }

  Future<void> _startScanning() async {
    setState(() => _isLoading = true);
    try {
      final cameraService = ref.read(cameraServiceProvider);
      final images = await cameraService.scanDocument();

      if (images.isNotEmpty && mounted) {
        ref.read(scannedImagesProvider.notifier).state = images;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => FilterScreen(imagePaths: images),
          ),
        );
      } else if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _importFromGallery() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage();
    if (images.isNotEmpty && mounted) {
      final paths = images.map((e) => e.path).toList();
      ref.read(scannedImagesProvider.notifier).state = paths;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FilterScreen(imagePaths: paths),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l10n.scanDocument),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: _startScanning,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(l10n.camera),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _importFromGallery,
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                    icon: const Icon(Icons.photo_library),
                    label: Text(l10n.importFromGallery),
                  ),
                ],
              ),
      ),
    );
  }
}
