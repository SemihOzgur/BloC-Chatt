import 'package:bloc_chat_app/core/router/auth_guar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/web.dart';

import 'core/router/app_router.dart';
import 'feature/auth/data/datasource/iauth_remote_data_source.dart';
import 'feature/auth/data/repository/auth_repository.dart';
import 'feature/auth/presentation/bloc/auth_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuth.instance.signOut();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _logger = Logger();

  late final AppRouter _appRouter = AppRouter(authGuard: AuthGuard());

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRemoteDataSourceImpl>(
          create: (_) => AuthRemoteDataSourceImpl(FirebaseAuth.instance),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepository(
            dataSource: context.read<AuthRemoteDataSourceImpl>(),
            logger: _logger,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
              logger: _logger,
            )..add(AuthStatusRequested()),
          ),
        ],
        child: MaterialApp.router(
          title: 'Chat App',
          routerConfig: _appRouter.config(),
          debugShowCheckedModeBanner: false,
          theme: ThemeData(scaffoldBackgroundColor: Colors.grey[200]),
        ),
      ),
    );
  }
}
