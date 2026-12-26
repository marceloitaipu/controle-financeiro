// Migração das subcategorias sugeridas: só acrescenta, e repetir não duplica.

import 'package:controle_financeiro/core/constants/default_categories.dart';
import 'package:controle_financeiro/core/constants/default_subcategories.dart';
import 'package:controle_financeiro/core/extensions/string_extensions.dart';
import 'package:controle_financeiro/core/theme/icon_registry.dart';
import 'package:controle_financeiro/features/backup/domain/data_snapshot.dart';
import 'package:controle_financeiro/features/categories/data/subcategory_setup.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/categories/domain/entities/subcategory.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

final _suggested = kDefaultSubcategories.values.expand((s) => s).length;

void main() {
  late FakeFirebaseFirestore db;
  late DocumentReference<Map<String, dynamic>> user;
  late SubcategorySetup setup;

  Future<void> category(String id, String name, {String type = 'expense'}) =>
      user.collection('categories').doc(id).set({
        'userId': 'u',
        'name': name,
        'type': type,
        'iconCodePoint': 1,
        'colorHex': '#EF5350',
        'createdAt': Timestamp(1, 0),
      });

  Future<DataSnapshot> snapshot() async {
    final docs = <String, Map<String, dynamic>>{};
    for (final name in [
      'accounts',
      'categories',
      'subcategories',
      'transactions',
      'settings',
    ]) {
      for (final d in (await user.collection(name).get()).docs) {
        docs['$name/${d.id}'] = d.data();
      }
    }
    return DataSnapshot(docs);
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    user = db.collection('users').doc('u');
    setup = SubcategorySetup(db, 'u');
    for (final (i, name) in kDefaultSubcategories.keys.indexed) {
      await category('c$i', name);
    }
    await user.collection('accounts').doc('a').set({'balance': 1000});
    await user.collection('transactions').doc('t').set({
      'amount': 500,
      'categoryId': 'c0',
      'type': 'expense',
    });
  });

  test('toda sugestão tem categoria padrão, chave única e ícone conhecido', () {
    final expenseNames = {
      for (final c in DefaultCategories.build(
          userId: 'u', idGenerator: () => ''))
        if (c.type == CategoryType.expense) c.name.normalized,
    };
    for (final MapEntry(key: name, value: seeds)
        in kDefaultSubcategories.entries) {
      expect(expenseNames, contains(name.normalized));
      expect({for (final s in seeds) s.key}, hasLength(seeds.length));
      expect(
        {for (final s in seeds) s.name.normalized},
        hasLength(seeds.length),
      );
      for (final s in seeds) {
        expect(s.key, isNot(contains('/')));
        expect(IconRegistry.fromCodePoint(s.icon.codePoint), s.icon,
            reason: s.name);
      }
    }
  });

  test('cria as sugestões sem tocar no que já existia', () async {
    final before = await snapshot();
    expect(await setup.apply(), _suggested);
    final after = await snapshot();

    expect(after.counts['subcategories'], _suggested);
    expect(SubcategorySetup.unexpectedChanges(before, after).isEmpty, isTrue);
    expect(after.balances['a']!.balance, 1000);
    expect(after.document('transactions/t'), isNot(contains('subcategoryId')));
  });

  test('repetir não duplica, mesmo sem o registro da versão', () async {
    await setup.apply();
    final once = await snapshot();
    expect(await setup.apply(), 0);
    expect((await snapshot()).checksum, once.checksum);

    await user.collection('settings').doc('subcategories').delete();
    expect(await setup.apply(), 0);
    expect((await snapshot()).counts['subcategories'], _suggested);
  });

  test('interrompida no meio, completa na próxima vez', () async {
    await setup.apply();
    await user.collection('settings').doc('subcategories').delete();
    final docs = (await user.collection('subcategories').get()).docs;
    for (final d in docs.take(7)) {
      await d.reference.delete();
    }
    expect(await setup.apply(), 7);
    expect((await snapshot()).counts['subcategories'], _suggested);
  });

  test('não recria a que o usuário excluiu depois', () async {
    await setup.apply();
    final first = (await user.collection('subcategories').get()).docs.first;
    await first.reference.delete();
    expect(await setup.apply(), 0);
    expect((await snapshot()).counts['subcategories'], _suggested - 1);
  });

  test('respeita as personalizadas com o mesmo nome', () async {
    final (:key, :value) = (
      key: kDefaultSubcategories.keys.first,
      value: kDefaultSubcategories.values.first.first,
    );
    await user.collection('subcategories').doc('c0_minha').set({
      'userId': 'u',
      'categoryId': 'c0',
      'name': ' ${value.name.toUpperCase()} ',
      'iconCodePoint': 1,
      'colorHex': '#123456',
      'createdAt': Timestamp(1, 0),
    });
    final own = (await snapshot()).document('subcategories/c0_minha');
    final plan = await setup.plan();
    expect(plan.existing, 1, reason: key);
    expect(await setup.apply(), _suggested - 1);
    expect((await snapshot()).document('subcategories/c0_minha'), own);
  });

  test('categoria que falta é avisada, não criada', () async {
    await user.collection('categories').doc('c0').delete();
    final plan = await setup.plan();
    expect(plan.missingCategories, [kDefaultSubcategories.keys.first]);
    await setup.apply();
    expect(
      (await snapshot()).counts['categories'],
      kDefaultSubcategories.length - 1,
    );
  });

  test('mudança não prevista é apontada', () async {
    final before = await snapshot();
    await setup.apply();
    await user.collection('accounts').doc('a').update({'balance': 999});
    final diff =
        SubcategorySetup.unexpectedChanges(before, await snapshot());
    expect(diff.changed, ['accounts/a']);
  });

  test('subcategoria de outra categoria é descartada', () {
    expect(Subcategory.checked('c1_x', 'c1'), 'c1_x');
    expect(Subcategory.checked('c1_x', 'c2'), isNull);
    expect(Subcategory.checked('c12_x', 'c1'), isNull);
    expect(Subcategory.checked('c1_x', null), isNull);
    expect(Subcategory.checked(null, 'c1'), isNull);
  });
}
