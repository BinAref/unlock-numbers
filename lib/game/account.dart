import 'model.dart';

class Account {
  int coins, next;
  String lang, theme, name;
  Map<String, bool> prefs;
  Map<String, int> cleared;
  List<String> receipts;
  Attempt? campaign, challenge;
  Account({
    required this.coins,
    required this.lang,
    required this.theme,
    this.next = 1,
    this.name = '',
    required this.prefs,
    required this.cleared,
    required this.receipts,
    this.campaign,
    this.challenge,
  });
  Attempt? attempt(bool run) => run ? challenge : campaign;
  void setAttempt(bool run, Attempt? a) {
    if (run) {
      challenge = a;
    } else {
      campaign = a;
    }
  }

  Json toJson() => {
    'version': 1,
    'coins': coins,
    'next': next,
    'lang': lang,
    'theme': theme,
    'name': name,
    'prefs': prefs,
    'cleared': cleared,
    'receipts': receipts,
    'campaign': campaign?.toJson(),
    'challenge': challenge?.toJson(),
  };
  factory Account.fromJson(Json j) => Account(
    coins: j['coins'],
    next: j['next'],
    lang: j['lang'],
    theme: j['theme'],
    name: j['name'],
    prefs: Map<String, bool>.from(j['prefs']),
    cleared: Map<String, int>.from(j['cleared']),
    receipts: List<String>.from(j['receipts']),
    campaign: j['campaign'] == null ? null : Attempt.fromJson(j['campaign']),
    challenge: j['challenge'] == null ? null : Attempt.fromJson(j['challenge']),
  );
}
