// lib/features/categories/data/subcategory_setup.dart

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/default_subcategories.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../core/utils/firestore_helper.dart';
import '../../backup/domain/data_snapshot.dart';
import '../domain/entities/category.dart';
import '../domain/entities/subcategory.dart';
import 'models/category_model.dart';
import 'models/subcategory_model.dart';

/// O que [SubcategorySetup.apply] vai criar.
typedef SubcategoryPlan = ({
  /// Subcategorias a criar, por categoria.
  Map<Category, List<Subcategory>> toCreate,

  /// Sugestões que já existem (mesmo nome, na mesma categoria).
  int existing,

  /// Categorias sugeridas que o usuário não tem.
  List<String> missingCategories,
});

/// Adiciona as subcategorias sugeridas às categorias que já existem.
///
/// Só cria documentos em `subcategories` e o registro da versão em
/// `settings/subcategories`. Categorias, lançamentos e saldos não são
/// tocados. Repetir não duplica: os ids são sempre os mesmos, e depois de
/// concluída a versão fica registrada.
class SubcategorySetup {
  SubcategorySetup(this.firestore, this.userId);

  /// Aumente ao mudar a lista de sugestões, para ela ser oferecida de novo.
  static const int version = 1;

  final FirebaseFirestore firestore;
  final String userId;

  static const _server = GetOptions(source: Source.server);

  DocumentReference<Map<String, dynamic>> get _user =>
      firestore.collection('users').doc(userId);

  DocumentReference<Map<String, dynamic>> get _marker =>
      _user.collection('settings').doc('subcategories');

  static bool _isDone(DocumentSnapshot<Map<String, dynamic>> marker) =>
      ((marker.data()?['version'] as num?) ?? 0) >= version;

  Stream<bool> watchDone() => _marker.snapshots().map(_isDone);

  /// Lê o servidor e calcula o que falta criar, sem gravar nada.
  Future<SubcategoryPlan> plan() => onServer(() async {
        final categories = await _user.collection('categories').get(_server);
        final subs = await _user.collection('subcategories').get(_server);
        return planFor(
          userId: userId,
          categories: [
            for (final d in categories.docs)
              CategoryModel.fromFirestore(d).toEntity(),
          ],
          existing: subs.docs.map(SubcategoryModel.fromFirestore).toList(),
          now: DateTime.now(),
        );
      });

  static SubcategoryPlan planFor({
    required String userId,
    required List<Category> categories,
    required List<Subcategory> existing,
    required DateTime now,
  }) {
    final toCreate = <Category, List<Subcategory>>{};
    final missing = <String>[];
    var found = 0;

    for (final MapEntry(key: name, value: seeds)
        in kDefaultSubcategories.entries) {
      final matches = categories.where((c) =>
          c.type == CategoryType.expense &&
          c.name.normalized == name.normalized);
      // Com nomes repetidos, a categoria padrão vem primeiro.
      final category =
          matches.where((c) => c.isDefault).firstOrNull ?? matches.firstOrNull;
      if (category == null) {
        missing.add(name);
        continue;
      }
      final own = existing.where((s) => s.categoryId == category.id).toList();
      final names = {for (final s in own) s.name.normalized};
      final ids = {for (final s in own) s.id};
      var order = own.fold(
        0,
        (next, s) => (s.sortOrder ?? -1) >= next ? s.sortOrder! + 1 : next,
      );
      for (final seed in seeds) {
        final id = Subcategory.idFor(category.id, seed.key);
        if (ids.contains(id) || names.contains(seed.name.normalized)) {
          found++;
          continue;
        }
        (toCreate[category] ??= []).add(Subcategory(
          id: id,
          userId: userId,
          categoryId: category.id,
          name: seed.name,
          iconCodePoint: seed.icon.codePoint,
          sortOrder: order++,
          createdAt: now,
        ));
      }
    }
    return (toCreate: toCreate, existing: found, missingCategories: missing);
  }

  /// O que mudou entre [before] e [after] além do que [apply] cria. Vazio
  /// quando nenhum dado que já existia foi tocado.
  static SnapshotDiff unexpectedChanges(
    DataSnapshot before,
    DataSnapshot after,
  ) {
    const marker = 'settings/subcategories';
    final diff = before.diff(after);
    return (
      added: [
        for (final p in diff.added)
          if (p != marker && DataSnapshot.collectionOf(p) != 'subcategories') p,
      ],
      changed: [
        for (final p in diff.changed)
          if (p != marker) p
      ],
      removed: diff.removed,
    );
  }

  /// Cria o que falta e registra a versão. Retorna quantas criou.
  ///
  /// Se parar no meio, chamar de novo completa.
  Future<int> apply() async {
    if (_isDone(await onServer(() => _marker.get(_server)))) return 0;
    final pending = await plan();
    var created = 0;
    for (final subs in pending.toCreate.values) {
      // Relê dentro da transação: outro aparelho pode ter criado agora.
      created += await onServer(() => firestore.runTransaction((t) async {
            final missing = <Subcategory>[];
            for (final s in subs) {
              final doc =
                  await t.get(_user.collection('subcategories').doc(s.id));
              if (!doc.exists) missing.add(s);
            }
            for (final s in missing) {
              t.set(
                _user.collection('subcategories').doc(s.id),
                SubcategoryModel.toFirestore(s),
              );
            }
            return missing.length;
          }));
    }
    await onServer(() => _marker.set({
          'version': version,
          'created': created,
          'missingCategories': pending.missingCategories,
          'appliedAt': FieldValue.serverTimestamp(),
        }));
    return created;
  }
}
