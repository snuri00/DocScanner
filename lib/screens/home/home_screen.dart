import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import '../../data/models/document.dart';
import '../../providers/document_provider.dart';
import '../../providers/folder_provider.dart';
import '../../services/share_service.dart';
import '../../widgets/app_dialog.dart';
import '../../core/utils/permission_utils.dart';
import '../camera/camera_screen.dart';
import '../folder/folder_screen.dart';
import '../pdf_preview/pdf_preview_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentTab = 0;
  String _searchQuery = '';
  bool _isSearching = false;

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
                  onPressed: _selectedIds.isEmpty
                      ? null
                      : () => _shareSelected(l10n),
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
              title: _isSearching
                  ? TextField(
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: l10n.search,
                        hintStyle: const TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                      ),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                    )
                  : Text(l10n.appTitle),
              actions: [
                IconButton(
                  icon: Icon(_isSearching ? Icons.close : Icons.search),
                  onPressed: () {
                    setState(() {
                      _isSearching = !_isSearching;
                      if (!_isSearching) _searchQuery = '';
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
      body: _currentTab == 0
          ? _buildDocumentsList(l10n)
          : _buildFoldersList(l10n),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) {
          _clearSelection();
          setState(() => _currentTab = i);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.description),
            label: l10n.documents,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.folder),
            label: l10n.folders,
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton.extended(
              onPressed: _startScan,
              icon: const Icon(Icons.camera_alt),
              label: Text(l10n.scan),
            ),
    );
  }

  Widget _buildDocumentsList(AppLocalizations l10n) {
    final docsAsync = _searchQuery.isNotEmpty
        ? ref.watch(searchDocumentsProvider(_searchQuery))
        : ref.watch(documentsProvider);

    return docsAsync.when(
      data: (docs) {
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.description_outlined,
                    size: 80, color: Colors.grey[400]),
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
    );
  }

  Widget _buildDocumentCard(Document doc, AppLocalizations l10n) {
    final isSelected = _selectedIds.contains(doc.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: isSelected
          ? Theme.of(context)
              .colorScheme
              .primary
              .withValues(alpha: 0.15)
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
        trailing: _isSelectionMode
            ? null
            : PopupMenuButton<String>(
                onSelected: (value) =>
                    _onDocumentAction(value, doc, l10n),
                itemBuilder: (context) => [
                  PopupMenuItem(
                      value: 'share', child: Text(l10n.share)),
                  PopupMenuItem(
                      value: 'rename', child: Text(l10n.rename)),
                  PopupMenuItem(
                      value: 'move', child: Text(l10n.moveToFolder)),
                  PopupMenuItem(
                      value: 'delete', child: Text(l10n.delete)),
                ],
              ),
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

  Widget _buildFoldersList(AppLocalizations l10n) {
    final foldersAsync = ref.watch(foldersProvider);

    return foldersAsync.when(
      data: (folders) {
        if (folders.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.folder_outlined,
                    size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(l10n.noFolders,
                    style:
                        TextStyle(color: Colors.grey[600], fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _createFolder(l10n),
                  icon: const Icon(Icons.create_new_folder),
                  label: Text(l10n.newFolder),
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
            childAspectRatio: 1.2,
          ),
          itemCount: folders.length + 1,
          itemBuilder: (context, index) {
            if (index == folders.length) {
              return Card(
                child: InkWell(
                  onTap: () => _createFolder(l10n),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.create_new_folder,
                          size: 40, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text(l10n.newFolder,
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              );
            }

            final folder = folders[index];
            final countAsync =
                ref.watch(folderDocumentCountProvider(folder.id));

            return Card(
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FolderScreen(folderId: folder.id),
                  ),
                ),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder,
                          size: 48, color: Colors.amber),
                      const SizedBox(height: 8),
                      Text(
                        folder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      countAsync.when(
                        data: (count) => Text(
                          l10n.documentCount(count),
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 12),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (e, st) => const SizedBox.shrink(),
                      ),
                    ],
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

  Future<void> _startScan() async {
    final hasPermission = await PermissionUtils.requestCamera();
    if (!hasPermission && mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cameraPermissionMessage)),
      );
      return;
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
  }

  Future<void> _createFolder(AppLocalizations l10n) async {
    final name = await AppDialog.showInputDialog(
      context,
      title: l10n.newFolder,
      hintText: l10n.folderName,
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(folderNotifierProvider.notifier).createFolder(name);
    }
  }

  Future<void> _onDocumentAction(
      String action, Document doc, AppLocalizations l10n) async {
    switch (action) {
      case 'share':
        await _shareDocument(doc);
      case 'rename':
        final name = await AppDialog.showInputDialog(
          context,
          title: l10n.rename,
          initialValue: doc.name,
        );
        if (name != null && name.isNotEmpty) {
          await ref
              .read(documentNotifierProvider.notifier)
              .renameDocument(doc.id, name);
        }
      case 'move':
        await _showMoveToFolderDialog(doc, l10n);
      case 'delete':
        final confirmed = await AppDialog.showConfirmDialog(
          context,
          title: l10n.deleteConfirmTitle,
          message: l10n.deleteConfirmMessage,
        );
        if (confirmed == true) {
          await ref
              .read(documentNotifierProvider.notifier)
              .deleteDocument(doc.id);
        }
    }
  }

  Future<void> _shareDocument(Document doc) async {
    try {
      final notifier = ref.read(documentNotifierProvider.notifier);
      final pdfPath = await notifier.generatePdf(doc.id);
      await ShareService().sharePdf(pdfPath);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  Future<void> _showMoveToFolderDialog(
      Document doc, AppLocalizations l10n) async {
    final folderRepo = ref.read(folderRepositoryProvider);
    final folders = await folderRepo.getAllFolders();
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.moveToFolder),
        children: [
          SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref
                  .read(documentNotifierProvider.notifier)
                  .moveToFolder(doc.id, null);
            },
            child: Text(l10n.allDocuments),
          ),
          ...folders.map((f) => SimpleDialogOption(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await ref
                      .read(documentNotifierProvider.notifier)
                      .moveToFolder(doc.id, f.id);
                },
                child: Text(f.name),
              )),
        ],
      ),
    );
  }
}
