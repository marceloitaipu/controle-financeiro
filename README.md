# Controle Financeiro

App pessoal de controle financeiro, feito em Flutter com Firebase
(Auth, Firestore e Crashlytics, tudo no plano gratuito Spark). Uso pessoal, não comercial.

## Funções

- Contas, transações (receitas, despesas e transferências) e categorias
- Cartões de crédito com faturas e parcelamento
- Orçamentos, metas, relatórios e insights
- Contas fixas (previsto x pago), mês financeiro configurável (ex.: do dia 25
  ao 24), resumo anual e importação da planilha de gastos (.xlsx)
- Exportação em CSV e PDF
- Lembretes locais (diário, vencimento das contas, relatório semanal,
  alertas de orçamento)

Valores são guardados em centavos (`int`). Só transações concluídas
mexem no saldo da conta.

## Rodar localmente

1. Instale o Flutter (canal stable).
2. Gere `lib/firebase_options.dart` com `flutterfire configure` e coloque
   o `google-services.json` em `android/app/`. Os dois ficam fora do git.
3. `flutter pub get`
4. `flutter test` e `flutter run`

Código gerado (`*.g.dart`, Riverpod) é atualizado com
`dart run build_runner build`.

## Build no GitHub

O workflow `.github/workflows/build-apk.yml` gera o APK a cada push na
`main`. Ele monta os arquivos do Firebase a partir dos secrets
`GOOGLE_SERVICES_JSON` e `FIREBASE_OPTIONS_DART`.

Para o APK sair sempre com a mesma assinatura (necessário para o login
com Google e para atualizar sem desinstalar), cadastre também
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`, e registre o SHA-1 e o
SHA-256 da chave no app Android do Firebase.

## Versão web

O workflow `.github/workflows/deploy-web.yml` publica o app no GitHub
Pages a cada push na `main`:
https://marceloitaipu.github.io/controle-financeiro/

## Estrutura

`lib/core` tem tema, rotas, utilitários e widgets comuns.
`lib/features/<módulo>` segue `data` / `domain` / `presentation`.
