// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'NeoShop';

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginSubtitle => 'Connectez-vous pour continuer';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get emailRequired => 'Veuillez entrer votre e-mail';

  @override
  String get emailInvalid => 'Veuillez entrer une adresse e-mail valide';

  @override
  String get passwordRequired => 'Veuillez entrer votre mot de passe';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get logoutButton => 'Déconnexion';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get productsTitle => 'Produits';

  @override
  String get retry => 'Réessayer';

  @override
  String get offline => 'Hors ligne. En attente de reconnexion…';

  @override
  String get loading => 'Chargement…';

  @override
  String get empty => 'Rien pour l\'instant';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get language => 'Langue';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get pullToRefresh => 'Tirer pour rafraîchir';

  @override
  String get errorLoading => 'Erreur lors du chargement';

  @override
  String get tryAgain => 'Essayer encore';

  @override
  String get loginError => 'Échec de la connexion. Veuillez réessayer.';

  @override
  String get signingIn => 'Connexion en cours...';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle => 'Inscrivez-vous pour commencer';

  @override
  String get nameLabel => 'Nom complet';

  @override
  String get nameRequired => 'Veuillez entrer votre nom';

  @override
  String get registerButton => 'S\'inscrire';

  @override
  String get registering => 'Création du compte...';

  @override
  String get registerError => 'L\'inscription a échoué. Veuillez réessayer.';

  @override
  String get registerSuccess =>
      'Compte créé avec succès! Veuillez vous connecter.';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte?';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte?';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get signIn => 'Se connecter';

  @override
  String get userExists => 'Un utilisateur avec cet e-mail existe déjà';
}
