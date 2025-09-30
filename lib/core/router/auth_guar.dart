import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_router.gr.dart';

class AuthGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    final auth = FirebaseAuth.instance;

    await auth.currentUser?.reload();
    final u = auth.currentUser;

    if (u == null) {
      router.replaceAll([const LoginRoute()]);
      return;
    }

    if (!u.emailVerified &&
        resolver.route.name != EmailVerificationRoute.name) {
      router.replaceAll([const EmailVerificationRoute()]);
      return;
    }

    resolver.next(true);
  }
}
