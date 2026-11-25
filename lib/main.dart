import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'resources/catalog.dart';
import 'services/audio.dart';
import 'services/game_store.dart';
import 'ui/realm.dart';
import 'ui/home.dart';
import 'ui/settings.dart';
import 'ui/destinations.dart';
import 'ui/game_page.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final catalog = await Catalog.load();
  final store = await GameStore.open(
    catalog,
    reduced: binding.platformDispatcher.accessibilityFeatures.disableAnimations,
  );
  runApp(KingdomApp(store));
}

class KingdomApp extends StatefulWidget {
  final GameStore store;
  final bool enableAudio;
  const KingdomApp(this.store, {super.key, this.enableAudio = true});
  @override
  State<KingdomApp> createState() => _KingdomAppState();
}

class _KingdomAppState extends State<KingdomApp> with WidgetsBindingObserver {
  Screen page = Screen.home;
  bool run = false, foreground = true, interacted = false;
  GlobalKey<GamePageState> gameKey = GlobalKey<GamePageState>();
  late final GameAudio? audio = widget.enableAudio
      ? GameAudio(widget.store.catalog.audio)
      : null;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(updated);
  }

  void updated() {
    if (mounted) {
      setState(() {});
      syncMusic();
    }
  }

  void syncMusic() {
    unawaited(
      audio?.music(
        interacted && foreground && widget.store.account.prefs['music']!,
      ),
    );
  }

  void sound(String name) {
    audio?.effect(
      name,
      sound: widget.store.account.prefs['sound']!,
      haptics: name == 'pick' && widget.store.account.prefs['vibrate']!,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    syncMusic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.store.removeListener(updated);
    unawaited(audio?.dispose());
    super.dispose();
  }

  void go(Screen dest) {
    clearNotice();
    sound('tap');
    setState(() => page = dest);
  }

  Future<void> start(bool challenge, int n, {bool reset = false}) async {
    final ok = await widget.store.start(challenge, n, reset: reset);
    if (!mounted || ok != true) return;
    sound('tap');
    setState(() {
      run = challenge;
      gameKey = GlobalKey<GamePageState>();
      page = Screen.game;
    });
  }

  @override
  Widget build(BuildContext c) {
    final s = widget.store;
    final child = switch (page) {
      Screen.home => const HomePage(),
      Screen.map => const MapPage(),
      Screen.settings => const SettingsPage(),
      Screen.shop => const ShopPage(),
      Screen.guide => const GuidePage(),
      Screen.challenge => const ChallengePage(),
      Screen.game => GamePage(key: gameKey),
    };
    return Realm(
      store: s,
      go: go,
      start: start,
      sound: sound,
      run: run,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: s.text('appName'),
        theme: s.art.material(),
        locale: Locale(s.account.lang),
        supportedLocales: s.catalog.localeOptions.map((o) => Locale(o.id)),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: PopScope(
          canPop: page == Screen.home,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (page == Screen.game) {
              gameKey.currentState?.pause();
            } else {
              go(Screen.home);
            }
          },
          child: Scaffold(
            body: Listener(
              onPointerDown: (_) {
                if (!interacted) {
                  interacted = true;
                  syncMusic();
                }
              },
              child: TweenAnimationBuilder<double>(
                key: ValueKey(page),
                duration: s.account.prefs['reduce']!
                    ? Duration.zero
                    : s.art.motion('page'),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, content) =>
                    Opacity(opacity: value, child: content),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
