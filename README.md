# Controle Financeiro

App pessoal de controle financeiro, feito em Flutter com Firebase
(Auth, Firestore e Crashlytics, tudo no plano gratuito Spark). Uso pessoal, não comercial.

## Funções

- Contas e transações (receitas, despesas e transferências)
- Categorias e subcategorias com ícone, cor, ordem e arquivamento
- Backup de todos os dados num arquivo e restauração conferida
- Cartões de crédito com faturas e parcelamento
- Orçamentos por categoria e subcategoria, metas, relatórios e insights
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

## Subcategorias

Ficam em `users/{uid}/subcategories`. O id começa com o id da categoria
(`<categoria>_<chave>`), e as regras do Firestore usam isso para recusar um
lançamento com subcategoria de outra categoria. `subcategoryId` é opcional em
transações, contas fixas e orçamentos.

As subcategorias sugeridas (`lib/core/constants/default_subcategories.dart`)
só entram quando o usuário pede, em Categorias > Adicionar subcategorias
sugeridas. Essa migração só cria documentos novos, pode ser repetida sem
duplicar e registra a versão em `settings/subcategories`. Ao mudar a lista,
aumente `SubcategorySetup.version`.

**Publique `firestore.rules` no console do Firebase antes do app.** As regras
novas aceitam o app antigo; o app novo com as regras antigas funciona, mas sem
subcategorias.

## Backup e recuperação

Em Configurações > Backup, o app lê tudo do servidor e grava um arquivo
`.json` com um código de conferência (SHA-256). Para voltar atrás:

1. Dados: Configurações > Backup > Escolher arquivo de backup. O app mostra o
   que vai mudar, guarda um backup do estado atual, restaura e compara com o
   arquivo. Se parar no meio, repita: ele termina o que falta.
2. Código: reverta o commit na `main`; o site e o APK são publicados de novo.
   As regras novas podem ficar, porque aceitam a versão antiga.

Uma nova coleção de dados precisa entrar em `BackupService`.

## Estrutura

`lib/core` tem tema, rotas, utilitários e widgets comuns.
`lib/features/<módulo>` segue `data` / `domain` / `presentation`.
