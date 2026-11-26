import 'dart:js_interop';

@JS('unlockInstallAvailable')
external JSBoolean _available();
@JS('unlockInstall')
external JSPromise<JSString> _prompt();
bool get canOfferInstall => _available().toDart;
Future<String> requestInstall() async => (await _prompt().toDart).toDart;
