/// Every address the app uses to reach the Food for Thought platform.
///
/// Change the server here (or with --dart-define) and the whole app
/// follows. Screens never write endpoint names themselves; they use the
/// constants below, e.g. `client.get(ApiConfig.mothers)`.
class ApiConfig {
  ApiConfig._();

  // ---------------------------------------------------------------------
  // Server
  // ---------------------------------------------------------------------

  /// Address of the platform API (the `api/` folder of the PHP site). Set it
  /// when building or running the app, for example:
  ///
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20/ffts_ivr/api
  ///
  /// The default, 10.0.2.2, is how the Android emulator reaches the
  /// computer it runs on. Use HTTPS for any deployment outside a trusted
  /// local network.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.92.29.160/ffts_ivr/api',
  );

  // ---------------------------------------------------------------------
  // Endpoints (relative to [baseUrl])
  // ---------------------------------------------------------------------

  /// GET — is the server reachable? Checked before any online screen opens.
  static const String ping = 'ping';

  /// POST {username, password} — guide sign-in with a platform account.
  static const String guideLogin = 'login';

  /// POST {code, phone} — mother sign-in with participant code + phone.
  static const String participantLogin = 'participant_login';

  /// POST — end the current sign-in.
  static const String logout = 'logout';

  /// GET ?q= (search) or ?id= (one mother) — guides only.
  static const String mothers = 'mothers';

  /// GET ?q=A|BC[&mother_id=] questionnaire (+ saved answers); POST to save.
  static const String baseline = 'baseline';

  /// GET [?mother_id=] check-in questions; POST to save a check-in.
  static const String monitoring = 'monitoring';

  /// Retired registration endpoint, only used by the unreachable
  /// registration screen.
  static const String registerUser = 'register.php';

  /// Full address of an endpoint, e.g. `url(ping)`.
  static String url(String endpoint, {String base = baseUrl}) =>
      '$base/$endpoint';

  static final String registerUserUrl = url(registerUser);

  // ---------------------------------------------------------------------
  // Timing
  // ---------------------------------------------------------------------

  /// How long to wait for the server before treating the phone as offline.
  static const Duration timeout = Duration(seconds: 15);
  static const Duration pingTimeout = Duration(seconds: 6);
}
