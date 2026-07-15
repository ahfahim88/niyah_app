import 'package:flutter/material.dart';

import '../models/forum_post.dart';
import '../models/goal.dart';
import '../../features/auth/create_account_email_screen.dart';
import '../../features/auth/create_account_screen.dart';
import '../../features/auth/create_password_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_email_screen.dart';
import '../../features/auth/login_phone_screen.dart';
import '../../features/auth/success_screen.dart';
import '../../features/auth/verify_screen.dart';
import '../../features/forum/create_post_screen.dart';
import '../../features/forum/forum_screen.dart';
import '../../features/forum/post_comments_screen.dart';
import '../../features/home/home_empty_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/goals/add_goals_screen.dart';
import '../../features/goals/goal_details_screen.dart';
import '../../features/invite/invite_details_screen.dart';
import '../../features/invite/invite_people_screen.dart';
import '../../features/notification/notification_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/splash/splash_screen.dart';
import 'app_routes.dart';

/// Maps route names to screens. Unknown routes fall back to the splash.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case AppRoutes.splash:
        page = const SplashScreen();
        break;
      case AppRoutes.loginPhone:
        page = const LoginPhoneScreen();
        break;
      case AppRoutes.loginEmail:
        page = const LoginEmailScreen();
        break;
      case AppRoutes.createAccount:
        page = const CreateAccountScreen();
        break;
      case AppRoutes.createAccountEmail:
        page = const CreateAccountEmailScreen();
        break;
      case AppRoutes.createPassword:
        page = CreatePasswordScreen(
          args: settings.arguments as RegistrationArgs?,
        );
        break;
      case AppRoutes.forgotPasswordPhone:
        page = const ForgotPasswordScreen(byEmail: false);
        break;
      case AppRoutes.forgotPasswordEmail:
        page = const ForgotPasswordScreen(byEmail: true);
        break;
      case AppRoutes.verifyNumber:
        page = const VerifyScreen(byEmail: false);
        break;
      case AppRoutes.verifyEmail:
        page = const VerifyScreen(byEmail: true);
        break;
      case AppRoutes.success:
        final args = settings.arguments as SuccessArgs?;
        page = SuccessScreen(args: args);
        break;
      case AppRoutes.homeEmpty:
        page = const HomeEmptyScreen();
        break;
      case AppRoutes.home:
        page = const HomeScreen();
        break;
      case AppRoutes.forum:
        page = const ForumScreen();
        break;
      case AppRoutes.forumCreate:
        page = const CreatePostScreen();
        break;
      case AppRoutes.forumComments:
        page = PostCommentsScreen(post: settings.arguments as ForumPost?);
        break;
      case AppRoutes.notification:
        page = const NotificationScreen();
        break;
      case AppRoutes.addGoals:
        page = const AddGoalsScreen();
        break;
      case AppRoutes.goalDetails:
        page = GoalDetailsScreen(goalId: settings.arguments as String?);
        break;
      case AppRoutes.inviteDetails:
        page = InviteDetailsScreen(inviteId: settings.arguments as String?);
        break;
      case AppRoutes.invitePeople:
        page = InvitePeopleScreen(goal: settings.arguments as Goal?);
        break;
      case AppRoutes.profile:
        page = const ProfileScreen();
        break;
      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute<dynamic>(builder: (_) => page, settings: settings);
  }
}
