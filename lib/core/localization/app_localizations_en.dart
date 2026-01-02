// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NeoShop';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Please enter a valid email address';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get loginButton => 'Sign In';

  @override
  String get logoutButton => 'Logout';

  @override
  String get homeTitle => 'Home';

  @override
  String get productsTitle => 'Products';

  @override
  String get retry => 'Retry';

  @override
  String get offline => 'Offline. Waiting to reconnect…';

  @override
  String get loading => 'Loading…';

  @override
  String get empty => 'Nothing here yet';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get welcome => 'Welcome';

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get errorLoading => 'Error while loading data';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loginError => 'Login failed. Please try again.';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle => 'Sign up to get started';

  @override
  String get nameLabel => 'Full Name';

  @override
  String get nameRequired => 'Please enter your name';

  @override
  String get registerButton => 'Sign Up';

  @override
  String get registering => 'Creating account...';

  @override
  String get registerError => 'Registration failed. Please try again.';

  @override
  String get registerSuccess => 'Account created successfully! Please login.';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signIn => 'Sign In';

  @override
  String get userExists => 'User with this email already exists';
}
