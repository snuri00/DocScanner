import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/signature.dart';
import '../data/repositories/signature_repository.dart';
import '../providers/document_provider.dart';

final signatureRepositoryProvider = Provider((ref) => SignatureRepository());

final signaturesProvider = FutureProvider<List<Signature>>((ref) async {
  final repo = ref.watch(signatureRepositoryProvider);
  return repo.getAllSignatures();
});

class SignatureNotifier extends StateNotifier<AsyncValue<void>> {
  final SignatureRepository _repo;
  final Ref _ref;

  SignatureNotifier(this._repo, this._ref)
      : super(const AsyncValue.data(null));

  Future<Signature> saveSignature(String tempImagePath) async {
    const uuid = Uuid();
    final id = uuid.v4();
    final fileService = _ref.read(fileManagementServiceProvider);
    final savedPath = await fileService.saveSignature(tempImagePath, id);

    final signature = Signature(
      id: id,
      imagePath: savedPath,
      createdAt: DateTime.now(),
    );

    await _repo.insertSignature(signature);
    _ref.invalidate(signaturesProvider);
    return signature;
  }

  Future<void> deleteSignature(String id, String imagePath) async {
    final fileService = _ref.read(fileManagementServiceProvider);
    await _repo.deleteSignature(id);
    await fileService.deleteSignatureFile(imagePath);
    _ref.invalidate(signaturesProvider);
  }
}

final signatureNotifierProvider =
    StateNotifierProvider<SignatureNotifier, AsyncValue<void>>((ref) {
  return SignatureNotifier(
    ref.watch(signatureRepositoryProvider),
    ref,
  );
});
