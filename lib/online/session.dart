import 'package:flutter/foundation.dart';

import '../api_config.dart';
import 'api_client.dart';

enum SignInKind { guide, participant }

/// One of several enrolled mothers who share the same name.
class ParticipantChoice {
  final int id;
  final String label; // e.g. "Kireka · phone ending 221"
  const ParticipantChoice(this.id, this.label);
}

/// Who is signed in to the online programme features. Held in memory only
/// — closing the app signs the person out and leaves nothing on the phone.
class OnlineSession extends ChangeNotifier {
  OnlineSession({ApiClient? client}) : client = client ?? ApiClient();

  /// The app-wide session. Tests replace it with [OnlineSession.instance] =.
  static OnlineSession instance = OnlineSession();

  final ApiClient client;
  SignInKind? kind;
  String? displayName;
  String? detail;
  int? participantId;

  bool get isSignedIn => client.token != null;
  bool get isGuide => isSignedIn && kind == SignInKind.guide;
  bool get isParticipant => isSignedIn && kind == SignInKind.participant;

  Future<void> signInGuide(String username, String password) async {
    final data = await client.post(ApiConfig.guideLogin,
        {'username': username.trim(), 'password': password});
    final user = data['user'] as Map<String, dynamic>;
    _start(data['token'] as String, SignInKind.guide, user['name'] as String,
        user['role'] as String?);
  }

  /// Signs a mother in by her name. When several enrolled mothers share
  /// the name, nothing is signed in and the choices are returned instead;
  /// call again with the chosen [motherId].
  Future<List<ParticipantChoice>?> signInParticipant(String name,
      {int? motherId}) async {
    final data = await client.post(ApiConfig.participantLogin, {
      'name': name.trim(),
      if (motherId != null) 'mother_id': motherId,
    }) as Map<String, dynamic>;
    if (data['needs_choice'] == true) {
      return ((data['choices'] as List?) ?? const [])
          .map((c) =>
              ParticipantChoice((c as Map)['id'] as int, c['label'].toString()))
          .toList();
    }
    final p = data['participant'] as Map<String, dynamic>;
    participantId = p['id'] as int;
    _start(data['token'] as String, SignInKind.participant, p['name'] as String,
        null);
    return null;
  }

  void _start(String token, SignInKind k, String name, String? info) {
    client.token = token;
    kind = k;
    displayName = name;
    detail = info;
    notifyListeners();
  }

  /// Ends the session on the server when possible, and always on the phone.
  Future<void> signOut() async {
    if (client.token != null) {
      try {
        await client.post(ApiConfig.logout, const {});
      } on ApiException {
        // Offline or already expired: the token is forgotten below anyway.
      }
    }
    clear();
  }

  void clear() {
    client.token = null;
    kind = null;
    displayName = null;
    detail = null;
    participantId = null;
    notifyListeners();
  }
}
