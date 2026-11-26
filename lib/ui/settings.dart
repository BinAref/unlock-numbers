import 'package:flutter/material.dart';
import 'realm.dart';
import 'components.dart';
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
    final icons = {
      'music': Icons.music_note_outlined,
      'sound': Icons.volume_up_outlined,
      'vibrate': Icons.vibration,
      'reduce': Icons.motion_photos_off_outlined,
    };
    return PageFrame(
      'settings',
      Container(
        decoration: frame(r.art),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            const InstallOption(),
            for (final e in icons.entries)
              SwitchListTile(
                secondary: Icon(e.value),
                title: Text(r.tr(e.key)),
                value: a.prefs[e.key]!,
                onChanged: (v) => s.edit((d) => d.prefs[e.key] = v),
              ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(r.tr('language')),
              trailing: Text(
                s.catalog.localeOptions.firstWhere((e) => e.id == a.lang).label,
              ),
              onTap: () => choose(
                c,
                r.tr('language'),
                s.catalog.localeOptions.toList(),
                a.lang,
                locale: true,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(r.tr('theme')),
              trailing: Text(
                r.tr(
                  s.catalog.themeOptions
                      .firstWhere((e) => e.id == a.theme)
                      .label,
                ),
              ),
              onTap: () => choose(
                c,
                r.tr('theme'),
                s.catalog.themeOptions.toList(),
                a.theme,
              ),
            ),
            for (final e in [
              ('profile', Icons.person_outline),
              ('help', Icons.help_outline),
              ('about', Icons.info_outline),
              ('privacy', Icons.shield_outlined),
            ])
              ListTile(
                leading: Icon(e.$2),
                title: Text(r.tr(e.$1)),
                onTap: () {
                  if (e.$1 == 'profile') {
                    editProfile(c);
                  } else if (e.$1 == 'help') {
                    r.go(Screen.guide);
                  } else {
                    showDialog<void>(
                      context: c,
                      builder: (ctx) => AlertDialog(
                        title: Text(r.tr(e.$1)),
                        content: Text(r.tr('${e.$1}Text')),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(r.tr('close')),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
