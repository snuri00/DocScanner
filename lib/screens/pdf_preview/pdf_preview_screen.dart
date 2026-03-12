import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import '../../data/models/document_page.dart';
import '../../providers/document_provider.dart';
import '../../services/share_service.dart';
import '../../widgets/loading_overlay.dart';
import '../signature/signature_screen.dart';

class PdfPreviewScreen extends ConsumerStatefulWidget {
  final String documentId;

  const PdfPreviewScreen({super.key, required this.documentId});

  @override
  ConsumerState<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends ConsumerState<PdfPreviewScreen> {
  bool _isLoading = false;
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final docAsync = ref.watch(documentProvider(widget.documentId));
    final pagesAsync = ref.watch(documentPagesProvider(widget.documentId));

    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: docAsync.when(
            data: (doc) => Text(doc?.name ?? ''),
            loading: () => const Text('...'),
            error: (e, st) => const Text(''),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: l10n.signature,
              onPressed: () => _addSignature(context),
            ),
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: l10n.share,
              onPressed: () => _sharePdf(),
            ),
          ],
        ),
        body: pagesAsync.when(
          data: (pages) {
            if (pages.isEmpty) {
              return Center(child: Text(l10n.noPages));
            }
            return Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    itemCount: pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      return _buildPageItem(pages[index]);
                    },
                  ),
                ),
                if (pages.length > 1)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '${_currentPage + 1} / ${pages.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
        ),
      ),
    );
  }

  Widget _buildPageItem(DocumentPage page) {
    final imageFile = File(page.displayImagePath);

    return FutureBuilder<Size>(
      future: _getImageSize(imageFile),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final imgSize = snapshot.data!;

        return LayoutBuilder(
          builder: (context, constraints) {
            final areaW = constraints.maxWidth;
            final areaH = constraints.maxHeight;

            final scale = (areaW / imgSize.width) < (areaH / imgSize.height)
                ? areaW / imgSize.width
                : areaH / imgSize.height;
            final renderedW = imgSize.width * scale;
            final renderedH = imgSize.height * scale;

            return InteractiveViewer(
              maxScale: 5.0,
              child: Center(
                child: SizedBox(
                  width: renderedW,
                  height: renderedH,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.file(
                          imageFile,
                          fit: BoxFit.fill,
                        ),
                      ),
                      if (page.signaturePath != null)
                        Positioned(
                          left: (page.signatureX ?? 0) * renderedW,
                          top: (page.signatureY ?? 0) * renderedH,
                          width: (page.signatureWidth ?? 0.2) * renderedW,
                          height: (page.signatureHeight ?? 0.1) * renderedH,
                          child: IgnorePointer(
                            child: Image.file(
                              File(page.signaturePath!),
                              fit: BoxFit.contain,
                              errorBuilder: (_, e, st) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<Size> _getImageSize(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final size = Size(
      frame.image.width.toDouble(),
      frame.image.height.toDouble(),
    );
    frame.image.dispose();
    return size;
  }

  Future<void> _addSignature(BuildContext context) async {
    final pagesAsync = ref.read(documentPagesProvider(widget.documentId));
    final pages = pagesAsync.valueOrNull;
    if (pages == null || pages.isEmpty) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignatureScreen(
          documentId: widget.documentId,
          page: pages[_currentPage],
        ),
      ),
    );
  }

  Future<void> _sharePdf() async {
    setState(() => _isLoading = true);
    try {
      final notifier = ref.read(documentNotifierProvider.notifier);
      final pdfPath = await notifier.generatePdf(widget.documentId);
      await ShareService().sharePdf(pdfPath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }
}
