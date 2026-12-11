import '../patterns/result.dart';

/// Porta de autenticação agnóstica de provedor (DIP).
///
/// Mantém o núcleo e os controllers desacoplados de SDKs concretos como
/// Supabase Auth ou Firebase Auth.
abstract interface class IAuthPort {
  /// Identificador do usuário autenticado atual, ou `null` se deslogado.
  String? get currentUserId;

  /// Emite o `userId` (ou `null`) sempre que o estado de autenticação muda.
  Stream<String?> get onAuthStateChanged;

  /// Autentica com [email] e [password], retornando o `userId` ou [IFailure].
  Future<IResult<String, IFailure>> signIn({
    required String email,
    required String password,
  });

  /// Cria conta com [email] e [password], retornando o `userId` ou [IFailure].
  Future<IResult<String, IFailure>> signUp({
    required String email,
    required String password,
  });

  /// Encerra a sessão atual.
  Future<void> signOut();
}
