import 'package:controle_financeiro/core/errors/app_exception.dart';
import 'package:controle_financeiro/features/categories/data/datasources/category_remote_datasource.dart';
import 'package:controle_financeiro/features/categories/data/datasources/subcategory_datasource.dart';
import 'package:controle_financeiro/features/categories/domain/entities/subcategory.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DocumentReference<Map<String, dynamic>> user;
  late SubcategoryDataSource ds;
  late CategoryRemoteDataSourceImpl categories;

  Subcategory sub(String name, {String id = '', String? colorHex}) =>
      Subcategory(
        id: id,
        userId: 'u',
        categoryId: 'c1',
        name: name,
        iconCodePoint: 1,
        colorHex: colorHex,
        createdAt: DateTime(2026),
      );

  setUp(() {
    final db = FakeFirebaseFirestore();
    user = db.collection('users').doc('u');
    ds = SubcategoryDataSource(db, 'u');
    categories = CategoryRemoteDataSourceImpl(firestore: db);
  });

  test('criar, editar, reordenar, arquivar e reativar', () async {
    await ds.save(sub('Aluguel', colorHex: '#EF5350'));
    await ds.save(sub('Energia'));
    var all = await ds.watchAll().first;
    expect(all.every((s) => s.id.startsWith('c1_')), isTrue);

    final [aluguel, energia] = all;
    await ds.reorder([energia.id, aluguel.id]);
    await ds.save(sub('Luz', id: energia.id));
    await ds.setArchived(aluguel.id, true);
    // Voltar à cor da categoria apaga a cor própria.
    await ds.save(sub('Aluguel', id: aluguel.id));

    all = await ds.watchAll().first;
    expect(all.map((s) => s.id), {energia.id, aluguel.id});
    expect(all.singleWhere((s) => s.id == energia.id).name, 'Luz');
    expect(all.singleWhere((s) => s.id == aluguel.id).colorHex, isNull);

    await ds.setArchived(aluguel.id, false);
    all = await ds.watchAll().first;
    expect(all.any((s) => s.isArchived), isFalse);
  });

  for (final used in ['transactions', 'budgets', 'fixed_bills']) {
    test('em uso em $used não pode ser excluída', () async {
      await ds.save(sub('Aluguel'));
      final id = (await ds.watchAll().first).single.id;
      final ref = user.collection(used).doc('x');
      await ref.set({'categoryId': 'c1', 'subcategoryId': id});
      await user.collection('categories').doc('c1').set({'name': 'Moradia'});

      await expectLater(ds.delete(id), throwsA(isA<ConflictException>()));
      await expectLater(
        categories.deleteCategory('u', 'c1'),
        throwsA(isA<ConflictException>()),
      );
      expect(await ds.watchAll().first, hasLength(1));
      expect((await user.collection('categories').doc('c1').get()).exists,
          isTrue);

      await ref.delete();
      await ds.delete(id);
      expect(await ds.watchAll().first, isEmpty);
      await categories.deleteCategory('u', 'c1');
      expect((await user.collection('categories').doc('c1').get()).exists,
          isFalse);
    });
  }
}
