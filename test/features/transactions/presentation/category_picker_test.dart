import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:controle_financeiro/core/theme/app_theme.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart';
import 'package:controle_financeiro/features/categories/domain/entities/subcategory.dart';
import 'package:controle_financeiro/features/categories/presentation/providers/category_providers.dart';
import 'package:controle_financeiro/features/transactions/presentation/widgets/category_picker_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Category _category(String id, String name, {bool archived = false}) => Category(
      id: id,
      userId: 'u',
      name: name,
      type: CategoryType.expense,
      iconCodePoint: 1,
      iconFontFamily: 'MaterialIcons',
      colorHex: '#EF5350',
      isArchived: archived,
      createdAt: DateTime(2026),
    );

Subcategory _sub(String key, String name, {bool archived = false}) =>
    Subcategory(
      id: 'm_$key',
      userId: 'u',
      categoryId: 'm',
      name: name,
      iconCodePoint: 1,
      isArchived: archived,
      createdAt: DateTime(2026),
    );

void main() {
  CategorySelection? result;

  Future<void> open(WidgetTester tester, ThemeData theme,
      {String? selectedSub, Object? error}) async {
    result = null;
    final categories = [
      _category('m', 'Moradia'),
      _category('l', 'Lazer'),
      _category('x', 'Antiga', archived: true),
    ];
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        watchCategoriesProvider
            .overrideWith((ref, type) => Stream.value(categories)),
        watchSubcategoriesProvider.overrideWith((ref) => error != null
            ? Stream.error(error)
            : Stream.value([
                _sub('aluguel', 'Aluguel'),
                _sub('gas', 'Gás', archived: true),
              ])),
      ],
      child: MaterialApp(
        theme: theme,
        home: Consumer(builder: (context, ref, _) {
          ref.watch(categoryLookupProvider);
          return TextButton(
            onPressed: () async => result = await showCategoryPicker(
              context: context,
              ref: ref,
              type: CategoryType.expense,
              selectedId: selectedSub == null ? null : 'm',
              selectedSubcategoryId: selectedSub,
            ),
            child: const Text('abrir'),
          );
        }),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  for (final (name, theme) in [
    ('claro', AppTheme.light),
    ('escuro', AppTheme.dark),
  ]) {
    testWidgets('categoria e depois subcategoria, no tema $name',
        (tester) async {
      await open(tester, theme);
      expect(find.text('Antiga'), findsNothing);
      await tester.tap(find.text('Moradia'));
      await tester.pumpAndSettle();
      expect(find.text('Sem subcategoria'), findsOneWidget);
      expect(find.text('Gás'), findsNothing);
      await tester.tap(find.text('Aluguel'));
      await tester.pumpAndSettle();
      expect(result?.category.id, 'm');
      expect(result?.subcategory?.id, 'm_aluguel');
    });
  }

  testWidgets('subcategoria é opcional', (tester) async {
    await open(tester, AppTheme.light);
    await tester.tap(find.text('Moradia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sem subcategoria'));
    await tester.pumpAndSettle();
    expect(result?.category.id, 'm');
    expect(result?.subcategory, isNull);
  });

  testWidgets('categoria sem subcategorias volta direto', (tester) async {
    await open(tester, AppTheme.light);
    await tester.tap(find.text('Lazer'));
    await tester.pumpAndSettle();
    expect(result?.category.id, 'l');
  });

  testWidgets('avisa quando o servidor recusa as subcategorias',
      (tester) async {
    await open(
      tester,
      AppTheme.dark,
      error: FirebaseException(plugin: 'x', code: 'permission-denied'),
    );
    expect(find.textContaining('Publique as regras'), findsOneWidget);
    await tester.tap(find.text('Moradia'));
    await tester.pumpAndSettle();
    expect(result?.category.id, 'm');
  });

  testWidgets('arquivada só aparece se já era a do lançamento',
      (tester) async {
    await open(tester, AppTheme.light, selectedSub: 'm_gas');
    await tester.tap(find.text('Moradia'));
    await tester.pumpAndSettle();
    expect(find.text('Gás'), findsOneWidget);
  });
}
