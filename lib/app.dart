// lib/app.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'features/fixed_bills/presentation/providers/auto_pay_provider.dart';
import 'shared/providers/connection_provider.dart';
import 'shared/providers/theme_provider.dart';

/// Widget raiz do aplicativo.
///
/// Responsabilidades:
/// - Monta o [MaterialApp.router] com tema, roteador e localização.
/// - Consome [appRouterProvider] (keepAlive, nunca recriado).
/// - Consome [themeModeProvider] para tema claro/escuro/sistema.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    // Lança o que o banco pagou sozinho; não redesenha o app.
    ref.listen(autoPayProvider, (_, __) {});

    // Determina se está em dark mode de fato (considera system theme).
    final platformBrightness =
        MediaQuery.maybeOf(context)?.platformBrightness ?? Brightness.light;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);

    // Ajusta brilho dos ícones da status bar e nav bar conforme o tema ativo.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    ));

    return MaterialApp.router(
      // ── Identidade ──────────────────────────────────────────────────────
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // ── Tema ────────────────────────────────────────────────────────────
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,

      // ── Roteamento ──────────────────────────────────────────────────────
      routerConfig: router,

      // ── Localização (pt-BR como primária) ────────────────────────────────
      // Habilita textos nativos do Material em português:
      // date pickers, tooltips, botões de diálogo ("CANCELAR", "OK"), etc.
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en'),
      ],
      locale: const Locale('pt', 'BR'),

      // ── Comportamento de scroll ──────────────────────────────────────────
      // MaterialScrollBehavior padroniza o comportamento entre plataformas.
      scrollBehavior: const MaterialScrollBehavior(),

      // ── Telas largas (versão web no computador) ──────────────────────────
      // O app foi desenhado para celular: em telas largas, centraliza o
      // conteúdo numa coluna de no máximo 600 px.
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _OfflineNotice(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

/// Faixa no rodapé enquanto o app está sem falar com o servidor.
class _OfflineNotice extends ConsumerWidget {
  const _OfflineNotice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(rejectedWritesProvider, (_, next) {
      if (!next.hasValue) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 12),
          content: Text(
            'O servidor recusou algo que você salvou sem conexão, e isso não '
            'foi gravado. Confira os últimos lançamentos.',
          ),
        ),
      );
    });
    final offline = ref.watch(serverOfflineProvider);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: offline,
            child: child,
          ),
        ),
        if (offline)
          Material(
            color: scheme.errorContainer,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Sem conexão com o servidor. Pode faltar algum '
                        'lançamento. O que você salvar será enviado depois.',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
