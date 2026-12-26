// lib/features/categories/presentation/widgets/subcategory_error.dart

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;

/// Mensagem para quando as subcategorias não puderam ser lidas.
String subcategoryErrorText(Object? error) =>
    error is FirebaseException && error.code == 'permission-denied'
        ? 'O servidor recusou a leitura das subcategorias. Publique as regras '
            'novas do Firestore no console do Firebase e recarregue o app.'
        : 'Não foi possível carregar as subcategorias. Confira a internet e '
            'recarregue o app.';
