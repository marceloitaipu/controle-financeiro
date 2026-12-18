// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider da instância do [FirebaseAuth].

@ProviderFor(firebaseAuth)
final firebaseAuthProvider = FirebaseAuthProvider._();

/// Provider da instância do [FirebaseAuth].

final class FirebaseAuthProvider
    extends $FunctionalProvider<FirebaseAuth, FirebaseAuth, FirebaseAuth>
    with $Provider<FirebaseAuth> {
  /// Provider da instância do [FirebaseAuth].
  FirebaseAuthProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'firebaseAuthProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$firebaseAuthHash();

  @$internal
  @override
  $ProviderElement<FirebaseAuth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FirebaseAuth create(Ref ref) {
    return firebaseAuth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseAuth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseAuth>(value),
    );
  }
}

String _$firebaseAuthHash() => r'8c3e9d11b27110ca96130356b5ef4d5d34a5ffc2';

/// Provider da instância do [FirebaseFirestore].

@ProviderFor(firebaseFirestore)
final firebaseFirestoreProvider = FirebaseFirestoreProvider._();

/// Provider da instância do [FirebaseFirestore].

final class FirebaseFirestoreProvider extends $FunctionalProvider<
    FirebaseFirestore,
    FirebaseFirestore,
    FirebaseFirestore> with $Provider<FirebaseFirestore> {
  /// Provider da instância do [FirebaseFirestore].
  FirebaseFirestoreProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'firebaseFirestoreProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$firebaseFirestoreHash();

  @$internal
  @override
  $ProviderElement<FirebaseFirestore> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FirebaseFirestore create(Ref ref) {
    return firebaseFirestore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseFirestore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseFirestore>(value),
    );
  }
}

String _$firebaseFirestoreHash() => r'211c9d7cd91051da8adfacbf85a09b8bad1d41e8';

/// Provider do ID do usuário autenticado.
/// Retorna null se não houver usuário autenticado.
/// Prefira este provider para evitar crashes fora do contexto autenticado.

@ProviderFor(currentUserIdOrNull)
final currentUserIdOrNullProvider = CurrentUserIdOrNullProvider._();

/// Provider do ID do usuário autenticado.
/// Retorna null se não houver usuário autenticado.
/// Prefira este provider para evitar crashes fora do contexto autenticado.

final class CurrentUserIdOrNullProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Provider do ID do usuário autenticado.
  /// Retorna null se não houver usuário autenticado.
  /// Prefira este provider para evitar crashes fora do contexto autenticado.
  CurrentUserIdOrNullProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserIdOrNullProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdOrNullHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserIdOrNull(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdOrNullHash() =>
    r'9a816dbc20bf7e294fcdd3962cf743d5227d381f';

/// Usuário do Firebase Auth, atualizado a cada login e logout.

@ProviderFor(firebaseAuthUser)
final firebaseAuthUserProvider = FirebaseAuthUserProvider._();

/// Usuário do Firebase Auth, atualizado a cada login e logout.

final class FirebaseAuthUserProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  /// Usuário do Firebase Auth, atualizado a cada login e logout.
  FirebaseAuthUserProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'firebaseAuthUserProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$firebaseAuthUserHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return firebaseAuthUser(ref);
  }
}

String _$firebaseAuthUserHash() => r'ed1fc093f42f3f85c2d5cc78abaf612d80739e64';

/// Provider do ID do usuário autenticado.
/// Lança [StateError] apenas se chamado fora de uma rota autenticada
/// (o GoRouter garante que rotas protegidas só são acessíveis com login).

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

/// Provider do ID do usuário autenticado.
/// Lança [StateError] apenas se chamado fora de uma rota autenticada
/// (o GoRouter garante que rotas protegidas só são acessíveis com login).

final class CurrentUserIdProvider
    extends $FunctionalProvider<String, String, String> with $Provider<String> {
  /// Provider do ID do usuário autenticado.
  /// Lança [StateError] apenas se chamado fora de uma rota autenticada
  /// (o GoRouter garante que rotas protegidas só são acessíveis com login).
  CurrentUserIdProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserIdProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentUserIdHash() => r'090337059124a6b78af29c7534fac5a4b8ca6a8e';

/// Provider da referência Firestore do usuário atual.

@ProviderFor(currentUserRef)
final currentUserRefProvider = CurrentUserRefProvider._();

/// Provider da referência Firestore do usuário atual.

final class CurrentUserRefProvider extends $FunctionalProvider<
        DocumentReference<Map<String, dynamic>>,
        DocumentReference<Map<String, dynamic>>,
        DocumentReference<Map<String, dynamic>>>
    with $Provider<DocumentReference<Map<String, dynamic>>> {
  /// Provider da referência Firestore do usuário atual.
  CurrentUserRefProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserRefProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserRefHash();

  @$internal
  @override
  $ProviderElement<DocumentReference<Map<String, dynamic>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DocumentReference<Map<String, dynamic>> create(Ref ref) {
    return currentUserRef(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentReference<Map<String, dynamic>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<DocumentReference<Map<String, dynamic>>>(value),
    );
  }
}

String _$currentUserRefHash() => r'7659dad586c690d708050e44eebcd59e7dc4955d';

/// Provider da sub-coleção do usuário atual.
/// Uso: ref.watch(userCollectionProvider('transactions'))

@ProviderFor(userCollection)
final userCollectionProvider = UserCollectionFamily._();

/// Provider da sub-coleção do usuário atual.
/// Uso: ref.watch(userCollectionProvider('transactions'))

final class UserCollectionProvider extends $FunctionalProvider<
        CollectionReference<Map<String, dynamic>>,
        CollectionReference<Map<String, dynamic>>,
        CollectionReference<Map<String, dynamic>>>
    with $Provider<CollectionReference<Map<String, dynamic>>> {
  /// Provider da sub-coleção do usuário atual.
  /// Uso: ref.watch(userCollectionProvider('transactions'))
  UserCollectionProvider._(
      {required UserCollectionFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'userCollectionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$userCollectionHash();

  @override
  String toString() {
    return r'userCollectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<CollectionReference<Map<String, dynamic>>> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CollectionReference<Map<String, dynamic>> create(Ref ref) {
    final argument = this.argument as String;
    return userCollection(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CollectionReference<Map<String, dynamic>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<CollectionReference<Map<String, dynamic>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UserCollectionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userCollectionHash() => r'980f297aec76441a07d746035a29bd729f10af2a';

/// Provider da sub-coleção do usuário atual.
/// Uso: ref.watch(userCollectionProvider('transactions'))

final class UserCollectionFamily extends $Family
    with
        $FunctionalFamilyOverride<CollectionReference<Map<String, dynamic>>,
            String> {
  UserCollectionFamily._()
      : super(
          retry: null,
          name: r'userCollectionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Provider da sub-coleção do usuário atual.
  /// Uso: ref.watch(userCollectionProvider('transactions'))

  UserCollectionProvider call(
    String collectionName,
  ) =>
      UserCollectionProvider._(argument: collectionName, from: this);

  @override
  String toString() => r'userCollectionProvider';
}
