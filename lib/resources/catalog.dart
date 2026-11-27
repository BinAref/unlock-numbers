import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../game/model.dart';

Future<Json> readJson(String path) async =>
    jsonDecode(await rootBundle.loadString(path)) as Json;

class Choice {
  final String id, label, file;
  Choice(this.id, this.label, this.file);
}

class Texts {
  final String locale;
  final Map<String, String> entries;
  Texts(this.locale, this.entries);
  String number(num value) => NumberFormat.decimalPattern(locale).format(value);
  String call(String key, [Map<String, Object> params = const {}]) {
    var text = entries[key]!;
    for (final entry in params.entries) {
      final v = entry.value;
      text = text.replaceAll(
        '{${entry.key}}',
        v is num ? number(v) : v.toString(),
      );
    }
    return text;
  }
}

class ArtDirection {
  final Json _values;
  ArtDirection(this._values);
  Color _parse(String hex) =>
      Color(int.parse(hex.length == 6 ? 'ff$hex' : hex, radix: 16));
  Color color(String key) => _parse(_values['colors'][key]);
  Color pigment(int i) => _parse(_values['tileColors'][i]);
  String image(String key) => _values['assets'][key];
  Rect sceneRect(String scene, String region) {
    final v = _values['scenes'][scene]['boxes'][region] as List;
    return Rect.fromLTRB(
      v[0].toDouble(),
      v[1].toDouble(),
      v[2].toDouble(),
      v[3].toDouble(),
    );
  }

  Size sceneSize(String scene) {
    final v = _values['scenes'][scene]['size'] as List;
    return Size(v[0].toDouble(), v[1].toDouble());
  }

  late final ColorFilter illumination = ColorFilter.matrix(
    (_values['illumination'] as List)
        .cast<num>()
        .map((v) => v.toDouble())
        .toList(),
  );
  String boardFrame(int size) {
    final frames = _values['boardFrames'] as List;
    return image(frames[(size - 2).clamp(0, frames.length - 1)]);
  }

  double metric(String key) => (_values['metrics'][key] as num).toDouble();
  Duration motion(String key) => Duration(milliseconds: _values['motion'][key]);
  ThemeData material() {
    final colors =
        ColorScheme.fromSeed(
          seedColor: color('gold'),
          brightness: Brightness.values.byName(_values['brightness']),
        ).copyWith(
          primary: color('gold'),
          secondary: color('accent'),
          surface: color('panel'),
          onSurface: color('text'),
          onPrimary: color('ink'),
          outline: color('border'),
          surfaceTint: color('transparent'),
        );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: color('base'),
      useMaterial3: true,
      dialogTheme: DialogThemeData(
        backgroundColor: color('panel'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(metric('panelRadius')),
          side: BorderSide(color: color('border')),
        ),
      ),
    );
  }
}

class Catalog {
  final Json registry, economy, audio;
  final Map<String, Texts> languages;
  final Map<String, ArtDirection> themes;
  Catalog(this.registry, this.economy, this.audio, this.languages, this.themes);
  String get defaultLang => registry['defaultLocale'];
  String get defaultTheme => registry['defaultTheme'];
  bool get endlessAvailable => registry['modes']['endless']['enabled'] == true;
  Iterable<Choice> get localeOptions => (registry['locales'] as List).map(
    (e) => Choice(e['id'], e['name'], e['file']),
  );
  Iterable<Choice> get themeOptions => (registry['themes'] as List).map(
    (e) => Choice(e['id'], e['nameKey'], e['file']),
  );
  static Future<Catalog> load() async {
    final r = await readJson('assets/config/registry.json'),
        base = await readJson(r['appearance']);
    final artwork = await readJson(r['scenes']);
    base['scenes'] = artwork['scenes'];
    base['assets'] = <String, dynamic>{...base['assets'], ...artwork['art']};
    final langs = <String, Texts>{}, themes = <String, ArtDirection>{};
    for (final e in r['locales']) {
      langs[e['id']] = Texts(
        e['id'],
        Map<String, String>.from(await readJson(e['file'])),
      );
    }
    for (final e in r['themes']) {
      final changes = await readJson(e['file']), merged = {...base};
      for (final entry in changes.entries) {
        merged[entry.key] = entry.value is Map
            ? <String, dynamic>{
                ...base[entry.key] as Map,
                ...entry.value as Map,
              }
            : entry.value;
      }
      themes[e['id']] = ArtDirection(merged);
    }
    return Catalog(
      r,
      await readJson(r['economy']),
      await readJson(r['audio']),
      langs,
      themes,
    );
  }
}
