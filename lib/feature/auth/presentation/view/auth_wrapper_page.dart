import 'package:auto_route/auto_route.dart';
import 'package:bloc_chat_app/core/router/app_router.gr.dart';
import 'package:bloc_chat_app/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class AuthWrapperPage extends StatelessWidget {
  const AuthWrapperPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case AuthStatus.authenticated:
            context.router.replaceAll([const HomeRoute()]);
            break;
          case AuthStatus.emailNotVerified:
            context.router.replaceAll([const EmailVerificationRoute()]);
            break;
          case AuthStatus.unauthenticated:
            context.router.replaceAll([const LoginRoute()]);
            break;
          case AuthStatus.loading:
          case AuthStatus.unknown:
            break;
        }
      },
      child: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
