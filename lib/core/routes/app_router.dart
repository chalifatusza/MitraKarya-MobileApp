import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/project_model.dart';

// Auth screens
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/register_form_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';

// UMKM screens
import '../../features/umkm/screens/umkm_home_screen.dart';
import '../../features/umkm/screens/post_project_screen.dart';

// Mahasiswa screens
import '../../features/mahasiswa/screens/mahasiswa_home_screen.dart';
import '../../features/mahasiswa/screens/project_detail_screen.dart';
import '../../features/mahasiswa/screens/e_statement_screen.dart';
import '../../features/mahasiswa/screens/portfolio_screen.dart';

// Masyarakat screens
import '../../features/masyarakat/screens/masyarakat_home_screen.dart';
import '../../features/masyarakat/screens/umkm_detail_screen.dart';

// Shared screens
import '../../features/chat/screens/chat_screens.dart';
import '../../features/chat/screens/new_chat_screen.dart';
import '../../features/friends/screens/friends_screen.dart';
import '../../features/notifications/screens/notification_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

class AppRouter {
  static const String portfolioRoute = '/mahasiswa/portfolio';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth
      case AppConstants.splashRoute:
        return _buildRoute(SplashScreen(), settings);
      case AppConstants.loginRoute:
        return _buildRoute(LoginScreen(), settings);
      case AppConstants.registerRoute:
        return _buildRoute(RegisterScreen(), settings);
      case AppConstants.registerFormRoute:
        return _buildRoute(RegisterFormScreen(), settings);
      case AppConstants.forgotPasswordRoute:
        return _buildRoute(ForgotPasswordScreen(), settings);

      // UMKM
      case AppConstants.umkmHomeRoute:
        return _buildRoute(UmkmHomeScreen(), settings);
      case AppConstants.umkmPostProjectRoute:
        return _buildRoute(PostProjectScreen(), settings);

      // Mahasiswa
      case AppConstants.mahasiswaHomeRoute:
        return _buildRoute(MahasiswaHomeScreen(), settings);
      case AppConstants.mahasiswaProjectDetailRoute:
        return _buildRoute(ProjectDetailScreen(), settings);
      case AppConstants.mahasiswaEStatementRoute:
        return _buildRoute(EStatementScreen(), settings);
      case portfolioRoute:
        return _buildRoute(PortfolioScreen(), settings);

      // Masyarakat
      case AppConstants.masyarakatHomeRoute:
        return _buildRoute(MasyarakatHomeScreen(), settings);
      case AppConstants.masyarakatUmkmDetailRoute:
        return _buildRoute(UmkmDetailScreen(), settings);

      // Shared
      case AppConstants.chatListRoute:
        return _buildRoute(ChatListScreen(), settings);
      case AppConstants.newChatRoute:
        return _buildRoute(NewChatScreen(), settings);
      case AppConstants.friendsRoute:
        return _buildRoute(FriendsScreen(), settings);
      case AppConstants.notificationsRoute:
        return _buildRoute(NotificationScreen(), settings);
      case AppConstants.settingsRoute:
        return _buildRoute(SettingsScreen(), settings);

      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget screen, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => screen,
      settings: settings,
    );
  }
}
