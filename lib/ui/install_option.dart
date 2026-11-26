import 'package:flutter/material.dart';
import '../services/install.dart';
import 'realm.dart';

class InstallOption extends StatefulWidget {
  const InstallOption({super.key});
  @override
  State<InstallOption> createState() => _InstallOptionState();
}

class _InstallOptionState extends State<InstallOption> {
  bool _busy = false;
  Future<void> _install() async {
    setState(() => _busy = true);
    try {
      final result = await requestInstall();
      if (!mounted || result == 'accepted' || result == 'dismissed') return;
      final text = Realm.of(context).tr;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(text('installGame')),
          content: Text(text(result)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(text('close')),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!canOfferInstall) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.install_mobile_outlined),
      title: Text(Realm.of(context).tr('installGame')),
      onTap: _busy ? null : _install,
    );
  }
}
