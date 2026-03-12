import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import '../../core/utils/image_utils.dart';
import '../../providers/document_provider.dart';
import '../../widgets/app_dialog.dart';
import '../../widgets/loading_overlay.dart';
import '../pdf_preview/pdf_preview_screen.dart';

class PageReviewScreen extends ConsumerStatefulWidget {
  final List<String> originalPaths;
  final List<String> processedPaths;
  final FilterType filterType;

  const PageReviewScreen({
    super.key,
    required this.originalPaths,
    required this.processedPaths,
    required this.filterType,
  });

  @override
  ConsumerState<PageReviewScreen> createState() => _PageReviewScreenState();
}

class _PageReviewScreenState extends ConsumerState<PageReviewScreen> {
  late List<String> _pages;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _pages = List.from(widget.processedPaths);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LoadingOverlay(
      isLoading: _isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.pages),
          actions: [
            TextButton(
              onPressed: _saveDocument,
              child: Text(l10n.save, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        body: _pages.isEmpty
            ? Center(child: Text(l10n.noPages))
            : ReorderableListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _pages.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex--;
                    final item = _pages.removeAt(oldIndex);
                    _pages.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  return Card(
                    key: ValueKey(_pages[index]),
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.file(
                          File(_pages[index]),
                          width: 50,
                          height: 65,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text('${l10n.pages} ${index + 1}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() => _pages.removeAt(index));
                            },
                          ),
                          const Icon(Icons.drag_handle),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _saveDocument() async {
    if (_pages.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    final name = await AppDialog.showInputDialog(
      context,
      title: l10n.documentName,
      initialValue: 'Doc_${DateTime.now().millisecondsSinceEpoch}',
    );

    if (name == null || name.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(documentNotifierProvider.notifier);
      final doc = await notifier.createDocument(name, _pages);

      await notifier.generatePdf(doc.id);

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => PdfPreviewScreen(documentId: doc.id),
          ),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }
}
