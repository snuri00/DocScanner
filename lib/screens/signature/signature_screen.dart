import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/document_page.dart';
import '../../providers/document_provider.dart';
import '../../providers/signature_provider.dart';
import 'signature_draw_screen.dart';
import 'signature_placement_screen.dart';

class SignatureScreen extends ConsumerStatefulWidget {
  final String documentId;
  final DocumentPage page;

  const SignatureScreen({
    super.key,
    required this.documentId,
    required this.page,
  });

  @override
  ConsumerState<SignatureScreen> createState() => _SignatureScreenState();
}

class _SignatureScreenState extends ConsumerState<SignatureScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final signaturesAsync = ref.watch(signaturesProvider);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(l10n.signature),
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: l10n.drawSignature),
                Tab(text: l10n.savedSignatures),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildDrawTab(l10n),
              _buildSavedTab(l10n, signaturesAsync),
            ],
          ),
        ),
        if (_isProcessing)
          Container(
            color: Colors.black54,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildDrawTab(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.draw_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _openDrawScreen,
                icon: const Icon(Icons.edit, size: 24),
                label: Text(
                  l10n.drawSignature,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: _isProcessing ? null : _importSignatureFromGallery,
                icon: const Icon(Icons.image, size: 24),
                label: Text(
                  l10n.importFromGallery,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedTab(AppLocalizations l10n, AsyncValue signaturesAsync) {
    return signaturesAsync.when(
      data: (signatures) {
        if (signatures.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.draw_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  l10n.noSignatures,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: signatures.length,
          itemBuilder: (context, index) {
            final sig = signatures[index];
            return Card(
              child: InkWell(
                onTap: () => _openPlacement(sig.imagePath),
                onLongPress: () =>
                    _confirmDeleteSignature(sig.id, sig.imagePath, l10n),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.file(
                    File(sig.imagePath),
                    fit: BoxFit.contain,
                    errorBuilder: (_, e, st) => const Icon(
                      Icons.broken_image,
                      size: 48,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
    );
  }

  Future<void> _confirmDeleteSignature(
      String id, String imagePath, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(signatureNotifierProvider.notifier)
          .deleteSignature(id, imagePath);
    }
  }

  Future<void> _openDrawScreen() async {
    final tempPath = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const SignatureDrawScreen()),
    );
    if (tempPath == null || !mounted) return;

    setState(() => _isProcessing = true);
    try {
      final signature = await ref
          .read(signatureNotifierProvider.notifier)
          .saveSignature(tempPath);

      if (mounted) {
        setState(() => _isProcessing = false);
        await _openPlacement(signature.imagePath);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  Future<void> _importSignatureFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _isProcessing = true);
    try {
      final signature = await ref
          .read(signatureNotifierProvider.notifier)
          .saveSignature(picked.path);

      if (mounted) {
        setState(() => _isProcessing = false);
        await _openPlacement(signature.imagePath);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  Future<void> _openPlacement(String signaturePath) async {
    final result = await Navigator.push<SignaturePlacementResult>(
      context,
      MaterialPageRoute(
        builder: (_) => SignaturePlacementScreen(
          signaturePath: signaturePath,
          backgroundImagePath: widget.page.displayImagePath,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _isProcessing = true);
    try {
      await ref.read(documentNotifierProvider.notifier).addSignatureToPage(
            widget.page,
            signaturePath: signaturePath,
            x: result.x,
            y: result.y,
            width: result.width,
            height: result.height,
          );

      ref.invalidate(documentPagesProvider(widget.documentId));

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
    if (mounted) setState(() => _isProcessing = false);
  }
}
