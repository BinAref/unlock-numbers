import 'package:flutter/material.dart';
import 'realm.dart';
import 'components.dart';
import 'reference_scene.dart';
import 'install_option.dart';

Future<void> editProfile(BuildContext c) async {
  final r = Realm.of(c);
  var name = r.store.account.name;
  final result = await showDialog<String>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(r.tr('profile')),
      content: TextFormField(
        initialValue: name,
        maxLength: 24,
        decoration: InputDecoration(labelText: r.tr('playerName')),
        onChanged: (v) => name = v,
        onFieldSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(r.tr('cancel')),
        ),
        GameButton(r.tr('save'), () => Navigator.pop(ctx, name), primary: true),
      ],
    ),
  );
  if (result != null) await r.store.edit((a) => a.name = result.trim());
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext c) {
    final r = Realm.of(c), s = r.store, a = s.account;
    void activate(String key) {
      if (key == 'profile') {
        editProfile(c);
        return;
      }
      if (key == 'help') {
        r.go(Screen.guide);
        return;
      }
      if (key == 'language' || key == 'theme') {
        final locale = key == 'language';
        choose(
          c,
          r.tr(key),
          (locale ? s.catalog.localeOptions : s.catalog.themeOptions).toList(),
          locale ? a.lang : a.theme,
          locale: locale,
        );
        return;
      }
      showDialog<void>(
        context: c,
        builder: (ctx) => AlertDialog(
          title: Text(r.tr(key)),
          content: Text(r.tr('${key}Text')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(r.tr('close')),
            ),
          ],
        ),
      );
    }

    return ReferenceScene(
      'settings',
      (l) => [
        l.label('title', r.tr('settings'), gold: true),
        for (final key in ['music', 'sound', 'vibrate']) ...[
          l.sprite(key, 'settings-$key'),
          l.label('${key}Label', r.tr(key)),
          l.sprite('${key}Switch', a.prefs[key]! ? 'switch-on' : 'switch-off'),
          l.place(
            key,
            Semantics(
              label: r.tr(key),
              toggled: a.prefs[key],
              onTap: () => s.edit((d) => d.prefs[key] = !d.prefs[key]!),
              child: ExcludeSemantics(
                child: InkWell(
                  onTap: () => s.edit((d) => d.prefs[key] = !d.prefs[key]!),
                ),
              ),
            ),
          ),
        ],
        for (final key in [
          'profile',
          'language',
          'theme',
          'help',
          'about',
          'privacy',
        ]) ...[
          l.sprite(key, 'settings-$key'),
          l.place(
            key,
            SceneAction(
              r.tr(key),
              () => activate(key),
              child: l.caption(key, '${key}Label', r.tr(key)),
            ),
          ),
        ],
        l.place(
          'extra',
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: TextButton.icon(
                  onPressed: () =>
                      s.edit((d) => d.prefs['reduce'] = !d.prefs['reduce']!),
                  icon: Icon(
                    a.prefs['reduce']!
                        ? Icons.check_circle
                        : Icons.motion_photos_off_outlined,
                    size: 15,
                  ),
                  label: FittedBox(child: Text(r.tr('reduce'))),
                ),
              ),
              const Flexible(child: InstallOption(compact: true)),
            ],
          ),
        ),
        l.place('home', homeMedallion(c)),
      ],
    );
  }
}
