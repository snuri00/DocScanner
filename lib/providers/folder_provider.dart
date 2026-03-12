import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/folder.dart';
import '../data/repositories/folder_repository.dart';
import 'document_provider.dart';

final folderRepositoryProvider = Provider((ref) => FolderRepository());

final foldersProvider = FutureProvider<List<Folder>>((ref) async {
  final repo = ref.watch(folderRepositoryProvider);
  return repo.getAllFolders();
});

final folderProvider = FutureProvider.family<Folder?, String>((ref, id) async {
  final repo = ref.watch(folderRepositoryProvider);
  return repo.getFolder(id);
});

final folderDocumentCountProvider =
    FutureProvider.family<int, String>((ref, folderId) async {
  ref.watch(documentsProvider);
  final repo = ref.watch(folderRepositoryProvider);
  return repo.getDocumentCount(folderId);
});

class FolderNotifier extends StateNotifier<AsyncValue<void>> {
  final FolderRepository _repo;
  final Ref _ref;

  FolderNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<void> createFolder(String name) async {
    const uuid = Uuid();
    final folder = Folder(
      id: uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
    await _repo.insertFolder(folder);
    _ref.invalidate(foldersProvider);
  }

  Future<void> renameFolder(String id, String newName) async {
    final folder = await _repo.getFolder(id);
    if (folder == null) return;
    await _repo.updateFolder(folder.copyWith(name: newName));
    _ref.invalidate(foldersProvider);
  }

  Future<void> deleteFolder(String id) async {
    await _repo.deleteFolder(id);
    _ref.invalidate(foldersProvider);
  }
}

final folderNotifierProvider =
    StateNotifierProvider<FolderNotifier, AsyncValue<void>>((ref) {
  return FolderNotifier(
    ref.watch(folderRepositoryProvider),
    ref,
  );
});
