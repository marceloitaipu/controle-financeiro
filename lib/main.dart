// lib/main.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/observers/app_provider_observer.dart';
import 'core/services/crashlytics_service.dart';
import 'core/utils/app_logger.dart';
import 'features/notifications/data/services/local_notification_service.dart';
import 'firebase_options.dart';
import 'shared/providers/shared_preferences_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase ─────────────────────────────────────────────────────────────
  // Sem Firebase o app não funciona: em caso de falha, mostra o erro na tela
  // em vez de ficar travado na abertura.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.info('Firebase inicializado');
  } catch (e, st) {
    AppLogger.fatal('Falha ao inicializar o Firebase', e, st);
    runApp(_StartupErrorApp(error: e));
    return;
  }

  // Guarda os dados no aparelho. No celular isso já é o padrão; na web, sem
  // esta opção, o que foi lançado sem internet se perde ao fechar a aba.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    webPersistentTabManager: WebPersistentMultipleTabManager(),
  );

  // ── Crashlytics ───────────────────────────────────────────────────────────
  // Crashlytics não suporta web — ignorado nessa plataforma.
  if (!kIsWeb) {
    await _tryInit('Crashlytics', CrashlyticsService.instance.initialize);
  }

  // ── UI do sistema ────────────────────────────────────────────────────────
  await _tryInit('UI do sistema', () async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  });
  // Apenas cores transparentes — o brilho dos ícones é controlado reativamente
  // pelo App widget com base no tema atual (claro/escuro).
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // ── Preferências locais ──────────────────────────────────────────────────
  final sharedPreferences = await SharedPreferences.getInstance();

  // ── Notificações locais ──────────────────────────────────────────────────
  // flutter_local_notifications não suporta web — ignorado nessa plataforma.
  // Uma falha aqui só desliga os lembretes; o app continua abrindo.
  if (!kIsWeb) {
    await _tryInit(
      'Notificações',
      LocalNotificationService.instance.initialize,
    );
  }

  // ── Inicialização do app ─────────────────────────────────────────────────
  runApp(
    ProviderScope(
      observers: kDebugMode ? const [AppProviderObserver()] : const [],
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const App(),
    ),
  );
}

/// Executa uma etapa opcional da inicialização sem impedir o app de abrir.
Future<void> _tryInit(String name, Future<void> Function() init) async {
  try {
    await init();
  } catch (e, st) {
    AppLogger.error('Falha ao inicializar $name', e, st);
  }
}

/// Tela mostrada quando o app não consegue nem iniciar o Firebase.
class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Não foi possível iniciar o app.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                SelectableText('$error', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
