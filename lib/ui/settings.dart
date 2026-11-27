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
    return PageFrame(
      'settings',
      Container(
        decoration: frame(r.art),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            const InstallOption(),
            for (final key in ['music', 'sound', 'vibrate', 'reduce'])
              SwitchListTile(
                secondary: key == 'reduce'
                    ? const Icon(Icons.motion_photos_off_outlined)
                    : Art('pref-$key', width: 32, height: 34),
                title: Text(r.tr(key)),
                value: a.prefs[key]!,
                onChanged: (v) => s.edit((d) => d.prefs[key] = v),
              ),
            ListTile(
              leading: const Art('pref-language', width: 32, height: 32),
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
              leading: const Art('pref-theme', width: 32, height: 32),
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
            for (final key in ['profile', 'help', 'about', 'privacy'])
              ListTile(
                leading: Art('pref-$key', width: 32, height: 32),
                title: Text(r.tr(key)),
                onTap: () {
                  if (key == 'profile') {
                    editProfile(c);
                  } else if (key == 'help') {
                    r.go(Screen.guide);
                  } else {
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
                },
              ),
          ],
        ),
      ),
    );
  }
}
