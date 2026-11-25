import 'dart:async';
import 'package:flutter/material.dart';
import '../resources/catalog.dart';
import '../services/game_store.dart';

enum Screen { home, map, challenge, game, shop, settings, guide }

class Realm extends InheritedNotifier<GameStore> {
  final void Function(Screen) go;
  final Future<void> Function(bool, int, {bool reset}) start;
  final void Function(String) sound;
  final bool run;
  const Realm({
    super.key,
    required GameStore store,
    required this.go,
    required this.start,
    required this.sound,
    required this.run,
    required super.child,
  }) : super(notifier: store);
  GameStore get store => notifier!;
  Texts get tr => store.text;
  ArtDirection get art => store.art;
  static Realm of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<Realm>()!;
}

OverlayEntry? _notice;
Timer? _dismissNotice;
void clearNotice() {
  _dismissNotice?.cancel();
  _notice?.remove();
  _notice?.dispose();
  _notice = null;
}

void announce(BuildContext c, String key) {
  clearNotice();
  final r = Realm.of(c), message = r.tr(key), color = r.art.color('panel');
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 16,
      right: 16,
      bottom: MediaQuery.paddingOf(ctx).bottom + 66,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: color,
            elevation: 4,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(message, textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  _notice = entry;
  Overlay.of(c).insert(entry);
  _dismissNotice = Timer(const Duration(seconds: 2), clearNotice);
}
