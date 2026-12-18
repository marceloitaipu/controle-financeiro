# Controle Financeiro

App pessoal de controle financeiro, feito em Flutter com Firebase
(Auth, Firestore, Storage e Crashlytics). Uso pessoal, não comercial.

## Funções

- Contas, transações (receitas, despesas e transferências) e categorias
- Cartões de crédito com faturas e parcelamento
- Orçamentos, metas, relatórios e insights
- Anexos de comprovantes (exige o plano Blaze do Firebase)
- Exportação em CSV e PDF
- Lembretes locais (diário, relatório semanal, alertas de orçamento)

Valores são guardados em centavos (`int`). Só transações concluídas
mexem no saldo da conta.

## Rodar localmente

1. Instale o Flutter (canal stable).
2. Gere `lib/firebase_options.dart` com `flutterfire configure` e coloque
   o `google-services.json` em `android/app/`. Os dois ficam fora do git.
3. `flutter pub get`
4. `flutter test` e `flutter run`

Código gerado (`*.g.dart`, Riverpod) é atualizado com
`dart run build_runner build --delete-conflicting-outputs`.

## Build no GitHub

O workflow `.github/workflows/build-apk.yml` gera o APK a cada push na
`main`. Ele monta os arquivos do Firebase a partir dos secrets
`GOOGLE_SERVICES_JSON` e `FIREBASE_OPTIONS_DART`.

## Estrutura

`lib/core` tem tema, rotas, utilitários e widgets comuns.
`lib/features/<módulo>` segue `data` / `domain` / `presentation`.
