// lib/features/auth/data/datasources/auth_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/app_user_model.dart';

/// DataSource que se comunica diretamente com Firebase Auth e Firestore.
abstract interface class AuthRemoteDataSource {
  Stream<AppUserModel?> get authStateChanges;
  AppUserModel? get currentUser;

  Future<AppUserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AppUserModel> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });

  Future<AppUserModel> signInWithGoogle();
  Future<void> sendPasswordResetEmail({required String email});
  Future<void> signOut();

  Future<AppUserModel> updateProfile({
    String? displayName,
    String? photoUrl,
  });

  Future<void> deleteAccount();
}

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
    required this.googleSignIn,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final GoogleSignIn googleSignIn;

  /// google_sign_in 7 exige uma chamada única a `initialize` antes do uso.
  Future<void>? _googleInit;
  Future<void> _ensureGoogleInitialized() =>
      _googleInit ??= googleSignIn.initialize();

  // ── Helpers ───────────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      firestore.collection('users');

  /// Salva ou atualiza o perfil do usuário no Firestore.
  Future<AppUserModel> _upsertUserProfile(AppUserModel model) async {
    await _usersCollection.doc(model.id).set(
          model.toFirestore(),
          SetOptions(merge: true),
        );
    return model;
  }

  /// Mapeia [FirebaseAuthException] para [AppException].
  AppException _mapFirebaseAuthException(FirebaseAuthException e) {
    if (kDebugMode) AppLogger.warning('FirebaseAuthException: ${e.code} — ${e.message}');
    return switch (e.code) {
      'user-not-found' => const AuthException('Usuário não encontrado.'),
      'wrong-password' => const AuthException('Senha incorreta.'),
      'invalid-credential' =>
        const AuthException('E-mail ou senha incorretos.'),
      'email-already-in-use' =>
        const AuthException('Este e-mail já está em uso.'),
      'weak-password' => const AuthException(
          'Senha fraca. Use ao menos 8 caracteres com letras e números.'),
      'user-disabled' => const AuthException('Esta conta foi desativada.'),
      'too-many-requests' => const AuthException(
          'Muitas tentativas. Aguarde alguns minutos e tente novamente.'),
      'network-request-failed' =>
        const NetworkException('Sem conexão com a internet.'),
      'invalid-email' => const ValidationException('E-mail inválido.'),
      _ => UnexpectedException('Erro de autenticação: ${e.message}'),
    };
  }

  /// Subcoleções de `users/{uid}`; apagar o documento não as apaga.
  static const _userCollections = [
    'accounts',
    'transactions',
    'subcategories',
    'categories',
    'budgets',
    'goals',
    'fixed_bills',
    'credit_cards',
    'settings',
  ];

  Future<void> _deleteAll(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    final docs = (await collection.get()).docs;
    // O Firestore aceita até 500 operações por lote.
    for (var i = 0; i < docs.length; i += 400) {
      final batch = firestore.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }

  // ── Implementações ────────────────────────────────────────────────────────

  @override
  Stream<AppUserModel?> get authStateChanges {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      // Tenta buscar perfil completo do Firestore
      try {
        final doc = await _usersCollection.doc(user.uid).get();
        if (doc.exists) return AppUserModel.fromFirestore(doc);
      } catch (e, st) {
        AppLogger.warning('authStateChanges: falha ao buscar perfil do Firestore', e, st);
      }
      return AppUserModel.fromFirebaseUser(user);
    });
  }

  @override
  AppUserModel? get currentUser {
    final user = firebaseAuth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebaseUser(user);
  }

  @override
  Future<AppUserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final model = AppUserModel.fromFirebaseUser(credential.user!);
      return model;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro inesperado no login', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<AppUserModel> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(displayName.trim());
      await credential.user!.reload();

      final model = AppUserModel.fromFirebaseUser(
        firebaseAuth.currentUser!,
      ).copyWith(displayName: displayName.trim());

      return await _upsertUserProfile(model);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro inesperado no cadastro', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<AppUserModel> signInWithGoogle() async {
    try {
      final UserCredential userCredential;
      if (kIsWeb) {
        // Na web o google_sign_in 7 não tem authenticate(); usa o popup
        // do próprio Firebase Auth.
        userCredential =
            await firebaseAuth.signInWithPopup(GoogleAuthProvider());
      } else {
        await _ensureGoogleInitialized();
        final googleUser = await googleSignIn.authenticate();
        final credential = GoogleAuthProvider.credential(
          idToken: googleUser.authentication.idToken,
        );
        userCredential = await firebaseAuth.signInWithCredential(credential);
      }
      final model =
          AppUserModel.fromFirebaseUser(userCredential.user!);
      return await _upsertUserProfile(model);
    } on CancelledException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const CancelledException();
      }
      AppLogger.error('Erro no login com Google', e);
      throw const UnexpectedException();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        throw const CancelledException();
      }
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro no login com Google', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro ao enviar reset de senha', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
      if (!kIsWeb) {
        // Esquece a conta Google escolhida; falha aqui não impede o logout.
        try {
          await _ensureGoogleInitialized();
          await googleSignIn.signOut();
        } catch (e) {
          AppLogger.warning('Falha ao sair da conta Google: $e');
        }
      }
    } catch (e, st) {
      AppLogger.error('Erro no logout', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<AppUserModel> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final user = firebaseAuth.currentUser!;
      if (displayName != null) await user.updateDisplayName(displayName);
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);
      await user.reload();

      final model = AppUserModel.fromFirebaseUser(firebaseAuth.currentUser!);
      return await _upsertUserProfile(model);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro ao atualizar perfil', e, st);
      throw const UnexpectedException();
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final user = firebaseAuth.currentUser!;
      // O Firebase só apaga o usuário com login recente. Confere antes de
      // apagar os dados, para não sobrar um login vazio.
      final lastSignIn = user.metadata.lastSignInTime;
      if (lastSignIn == null ||
          DateTime.now().difference(lastSignIn) > const Duration(minutes: 4)) {
        throw const AuthException(
          'Para excluir a conta, saia, entre de novo e repita em seguida.',
        );
      }
      final doc = _usersCollection.doc(user.uid);
      final cards = await doc.collection('credit_cards').get();
      for (final card in cards.docs) {
        await _deleteAll(card.reference.collection('invoices'));
      }
      for (final name in _userCollections) {
        await _deleteAll(doc.collection(name));
      }
      await doc.delete();
      await user.delete();
    } on AppException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw const AuthException(
          'Para deletar a conta, faça login novamente primeiro.',
        );
      }
      throw _mapFirebaseAuthException(e);
    } catch (e, st) {
      AppLogger.error('Erro ao deletar conta', e, st);
      throw const UnexpectedException();
    }
  }
}
