import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import '../../data/models/document.dart';
import '../../providers/document_provider.dart';
import '../../providers/folder_provider.dart';
import '../../services/share_service.dart';
import '../../widgets/app_dialog.dart';
import '../pdf_preview/pdf_preview_screen.dart';

class FolderScreen extends ConsumerStatefulWidget {
  final String folderId;

  const FolderScreen({super.key, required this.folderId});

  @override
  ConsumerState<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends ConsumerState<FolderScreen> {
  final Set<String> _selectedIds = {};
  bool _isSelectionMode = false;

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _isSelectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folderAsync = ref.watch(folderProvider(widget.folderId));
    final docsAsync = ref.watch(documentsByFolderProvider(widget.folderId));

    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              ),
              title: Text('${_selectedIds.length}'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share),
                  tooltip: l10n.share,
                  onPressed:
                      _selectedIds.isEmpty ? null : () => _shareSelected(l10n),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: l10n.delete,
                  onPressed: _selectedIds.isEmpty
                      ? null
                      : () => _deleteSelected(l10n),
                ),
              ],
            )
          : AppBar(
              title: folderAsync.when(
                data: (f) => Text(f?.name ?? ''),
                loading: () => const Text('...'),
                error: (e, st) => const Text(''),
              ),
              actions: [
                PopupMenuButton<String>(
                  onSelected: (value) => _onFolderAction(value, l10n),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
              ],
            ),
      body: docsAsync.when(
        data: (docs) {
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_open, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(l10n.noDocuments,
                      style:
                          TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, index) =>
                _buildDocumentCard(docs[index], l10n),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }

  Widget _buildDocumentCard(Document doc, AppLocalizations l10n) {
    final isSelected = _selectedIds.contains(doc.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: isSelected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
          : null,
      child: ListTile(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isSelectionMode)
              Checkbox(
                value: isSelected,
                onChanged: (_) => _toggleSelection(doc.id),
              ),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: doc.thumbnailPath != null
                  ? Image.file(
                      File(doc.thumbnailPath!),
                      width: 50,
                      height: 65,
                      fit: BoxFit.cover,
                      errorBuilder: (_, e, st) => Container(
                        width: 50,
                        height: 65,
                        color: Colors.grey[300],
                        child: const Icon(Icons.description),
                      ),
                    )
                  : Container(
                      width: 50,
                      height: 65,
                      color: Colors.grey[300],
                      child: const Icon(Icons.description),
                    ),
            ),
          ],
        ),
        title: Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(l10n.pageCount(doc.pageCount)),
        onTap: _isSelectionMode
            ? () => _toggleSelection(doc.id)
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfPreviewScreen(documentId: doc.id),
                  ),
                ),
        onLongPress: () {
          if (!_isSelectionMode) {
            setState(() {
              _isSelectionMode = true;
              _selectedIds.add(doc.id);
            });
          }
        },
      ),
    );
  }

  Future<void> _deleteSelected(AppLocalizations l10n) async {
    final confirmed = await AppDialog.showConfirmDialog(
      context,
      title: l10n.deleteConfirmTitle,
      message: l10n.deleteConfirmMessage,
    );
    if (confirmed != true) return;

    final notifier = ref.read(documentNotifierProvider.notifier);
    for (final id in _selectedIds) {
      await notifier.deleteDocument(id);
    }
    _clearSelection();
  }

  Future<void> _shareSelected(AppLocalizations l10n) async {
    final notifier = ref.read(documentNotifierProvider.notifier);
    final shareService = ShareService();

    for (final id in _selectedIds) {
      try {
        final pdfPath = await notifier.generatePdf(id);
        await shareService.sharePdf(pdfPath);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }
    _clearSelection();
  }

  Future<void> _onFolderAction(String action, AppLocalizations l10n) async {
    switch (action) {
      case 'rename':
        final folderRepo = ref.read(folderRepositoryProvider);
        final folder = await folderRepo.getFolder(widget.folderId);
        if (folder == null || !mounted) return;
        final name = await AppDialog.showInputDialog(
          context,
          title: l10n.rename,
          initialValue: folder.name,
        );
        if (name != null && name.isNotEmpty) {
          await ref
              .read(folderNotifierProvider.notifier)
              .renameFolder(widget.folderId, name);
        }
      case 'delete':
        final confirmed = await AppDialog.showConfirmDialog(
          context,
          title: l10n.deleteConfirmTitle,
          message: l10n.deleteConfirmMessage,
        );
        if (confirmed == true) {
          await ref
              .read(folderNotifierProvider.notifier)
              .deleteFolder(widget.folderId);
          if (mounted) Navigator.pop(context);
        }
    }
  }
}
