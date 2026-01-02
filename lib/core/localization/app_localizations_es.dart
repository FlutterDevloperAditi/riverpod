// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'NeoShop';

  @override
  String get loginTitle => 'Bienvenido de nuevo';

  @override
  String get loginSubtitle => 'Inicia sesión para continuar';

  @override
  String get emailLabel => 'Correo';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get emailRequired => 'Por favor ingresa tu correo';

  @override
  String get emailInvalid => 'Por favor ingresa una dirección de correo válida';

  @override
  String get passwordRequired => 'Por favor ingresa tu contraseña';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get logoutButton => 'Cerrar sesión';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get productsTitle => 'Productos';

  @override
  String get retry => 'Reintentar';

  @override
  String get offline => 'Sin conexión. Esperando reconectar…';

  @override
  String get loading => 'Cargando…';

  @override
  String get empty => 'Nada aquí todavía';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get language => 'Idioma';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get pullToRefresh => 'Desliza para refrescar';

  @override
  String get errorLoading => 'Error al cargar datos';

  @override
  String get tryAgain => 'Inténtalo de nuevo';

  @override
  String get loginError =>
      'Error al iniciar sesión. Por favor intenta de nuevo.';

  @override
  String get signingIn => 'Iniciando sesión...';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerSubtitle => 'Regístrate para comenzar';

  @override
  String get nameLabel => 'Nombre completo';

  @override
  String get nameRequired => 'Por favor ingresa tu nombre';

  @override
  String get registerButton => 'Registrarse';

  @override
  String get registering => 'Creando cuenta...';

  @override
  String get registerError =>
      'Error en el registro. Por favor intenta de nuevo.';

  @override
  String get registerSuccess =>
      '¡Cuenta creada exitosamente! Por favor inicia sesión.';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get dontHaveAccount => '¿No tienes una cuenta?';

  @override
  String get signUp => 'Registrarse';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get userExists => 'Ya existe un usuario con este correo';
}
