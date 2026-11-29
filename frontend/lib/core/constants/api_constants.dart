class ApiConstants {
  // Base URLs:
  // - Physical Android Phone (Same Wi-Fi): 192.168.1.5:8000
  // - Android Emulator: 10.0.2.2:8000
  // - Web / Desktop: 127.0.0.1:8000
  // Production (Alwaysdata)
  static const String baseUrl = 'https://sounddeck.alwaysdata.net/api';
  static const String emulatorBaseUrl = 'https://sounddeck.alwaysdata.net/api';
  static const String desktopBaseUrl = 'https://sounddeck.alwaysdata.net/api';

  // Auth endpoints
  static const String register = '/register';
  static const String login = '/login';
  static const String googleLogin = '/auth/google';
  static const String logout = '/logout';
  static const String user = '/user';

  // Google OAuth Credentials
  static const String googleClientId = '250399897177-gjq42cdnisfulos3hudo2un7qnseahl2.apps.googleusercontent.com';

  // Dashboard & Categories
  static const String dashboardStats = '/dashboard/stats';
  static const String categories = '/categories';

  // Audio Files & Library
  static const String audios = '/audios';

  // Conversions
  static const String conversions = '/conversions';

  // Uploads
  static const String uploads = '/uploads';

  // Favorites & Activity
  static const String favorites = '/favorites';
  static const String activities = '/activities';
}
