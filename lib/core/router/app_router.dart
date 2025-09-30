import 'package:auto_route/auto_route.dart';
import 'package:bloc_chat_app/core/router/app_router.gr.dart';
import 'package:bloc_chat_app/core/router/auth_guar.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  AppRouter({required this.authGuard});
  final AuthGuard authGuard;

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: AuthWrapperRoute.page, path: '/', initial: true),

    AutoRoute(page: LoginRoute.page, path: '/login'),
    AutoRoute(page: RegisterRoute.page, path: '/register'),

    AutoRoute(page: EmailVerificationRoute.page, path: '/verify-email'),

    AutoRoute(page: HomeRoute.page, path: '/home', guards: [authGuard]),

    AutoRoute(page: NotFoundRoute.page, path: '/404'),
    RedirectRoute(path: '*', redirectTo: '/404'),
  ];
}
