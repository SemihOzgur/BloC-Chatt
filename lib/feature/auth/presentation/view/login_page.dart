import 'package:auth_buttons/auth_buttons.dart';
import 'package:bloc_chat_app/core/router/app_router.gr.dart';
import 'package:bloc_chat_app/widgets/auth_button.dart';
import 'package:bloc_chat_app/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:auto_route/auto_route.dart';
import '../bloc/auth_bloc.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
            p.status != c.status ||
            p.successMessage != c.successMessage ||
            p.errorMessage != c.errorMessage,
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated) {
            context.router.replaceAll([const HomeRoute()]);
            return;
          }
          if (state.status == AuthStatus.emailNotVerified) {
            context.router.replaceAll([const EmailVerificationRoute()]);
            return;
          }

          if (state.status == AuthStatus.unauthenticated &&
              (state.successMessage?.isNotEmpty ?? false)) {
            final m = ScaffoldMessenger.of(context);
            m.hideCurrentSnackBar();
            m.showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
              ),
            );
          }

          if (state.errorMessage?.isNotEmpty == true) {
            final m = ScaffoldMessenger.of(context);
            m.hideCurrentSnackBar();
            m.showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 20.0,
            ),
            child: Column(
              children: [
                Image.asset('assets/WeStudio.png', scale: 0.8),

                Text(
                  'Basic Chat App',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 20),

                AuthTextField(
                  controller: _emailController,
                  hintText: 'Email Adresinizi Girin',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 10),

                AuthTextField(
                  controller: _passwordController,
                  hintText: 'Şifrenizi Girin',
                  icon: Icons.lock,
                  isPassword: true,
                ),

                Padding(
                  padding: const EdgeInsets.only(top: 5.0, bottom: 20.0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        _showPasswordResetDialog(context);
                      },
                      child: Text(
                        'Şifremi unuttum?',
                        style: GoogleFonts.montserrat(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return GoogleAuthButton(
                      onPressed: state.status == AuthStatus.loading
                          ? null
                          : () => _handleGoogleLogin(context),
                      text: 'Google ile Giriş Yapın',
                      style: AuthButtonStyle(
                        width: 300,
                        borderRadius: 12,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return AuthElevatedButton(
                      text: state.status == AuthStatus.loading
                          ? 'Giriş Yapılıyor...'
                          : 'Giriş Yapın',
                      onPressed: state.status == AuthStatus.loading
                          ? () {}
                          : () => _handleLogin(context),
                      width: 300,
                    );
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Hesabınız yok mu?',
                      style: GoogleFonts.montserrat(
                        color: Colors.grey.shade700,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.router.push(const RegisterRoute()),
                      child: Text(
                        'Kaydolun!',
                        style: GoogleFonts.montserrat(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin(BuildContext context) {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen email ve şifrenizi girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _handleGoogleLogin(BuildContext context) {
    context.read<AuthBloc>().add(AuthGoogleLoginRequested());
  }

  void _showPasswordResetDialog(BuildContext context) {
    final TextEditingController resetEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Şifremi Sıfırla',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'E-posta adresinizi girin, şifre sıfırlama linkini gönderelim.',
              style: GoogleFonts.montserrat(),
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: resetEmailController,
              hintText: 'E-posta adresiniz',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal', style: GoogleFonts.montserrat()),
          ),
          ElevatedButton(
            onPressed: () {
              if (resetEmailController.text.trim().isNotEmpty) {
                context.read<AuthBloc>().add(
                  AuthPasswordResetRequested(
                    email: resetEmailController.text.trim(),
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: Text('Gönder', style: GoogleFonts.montserrat()),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
