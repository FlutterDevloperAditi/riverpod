// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'NeoShop';

  @override
  String get loginTitle => 'Willkommen zurück';

  @override
  String get loginSubtitle => 'Melden Sie sich an, um fortzufahren';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get emailRequired => 'Bitte geben Sie Ihre E-Mail ein';

  @override
  String get emailInvalid => 'Bitte geben Sie eine gültige E-Mail-Adresse ein';

  @override
  String get passwordRequired => 'Bitte geben Sie Ihr Passwort ein';

  @override
  String get passwordMinLength =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get loginButton => 'Anmelden';

  @override
  String get logoutButton => 'Abmelden';

  @override
  String get homeTitle => 'Start';

  @override
  String get productsTitle => 'Produkte';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get offline => 'Offline. Warte auf Verbindung…';

  @override
  String get loading => 'Lädt…';

  @override
  String get empty => 'Noch nichts hier';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Sprache';

  @override
  String get welcome => 'Willkommen';

  @override
  String get pullToRefresh => 'Zum Aktualisieren ziehen';

  @override
  String get errorLoading => 'Fehler beim Laden';

  @override
  String get tryAgain => 'Nochmals versuchen';

  @override
  String get loginError =>
      'Anmeldung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get signingIn => 'Wird angemeldet...';

  @override
  String get registerTitle => 'Konto erstellen';

  @override
  String get registerSubtitle => 'Registrieren Sie sich, um zu beginnen';

  @override
  String get nameLabel => 'Vollständiger Name';

  @override
  String get nameRequired => 'Bitte geben Sie Ihren Namen ein';

  @override
  String get registerButton => 'Registrieren';

  @override
  String get registering => 'Konto wird erstellt...';

  @override
  String get registerError =>
      'Registrierung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get registerSuccess =>
      'Konto erfolgreich erstellt! Bitte melden Sie sich an.';

  @override
  String get alreadyHaveAccount => 'Haben Sie bereits ein Konto?';

  @override
  String get dontHaveAccount => 'Haben Sie kein Konto?';

  @override
  String get signUp => 'Registrieren';

  @override
  String get signIn => 'Anmelden';

  @override
  String get userExists => 'Ein Benutzer mit dieser E-Mail existiert bereits';
}
