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
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
            p.runtimeType != c.runtimeType ||
            p.status != c.status ||
            p.successMessage != c.successMessage ||
            p.errorMessage != c.errorMessage,
        listener: (context, state) {
          if (state is AuthEmailNotVerified ||
              state.status == AuthStatus.emailNotVerified) {
            context.router.replaceAll([const EmailVerificationRoute()]);
            return;
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                Image.asset('assets/gulen.gif', width: 220),

                Text(
                  'Hesap Oluşturun',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                Text(
                  'Chat uygulamasına katılın',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 30),

                AuthTextField(
                  controller: _nameController,
                  hintText: 'Adınızı Girin',
                  icon: Icons.person,
                  keyboardType: TextInputType.name,
                ),

                const SizedBox(height: 10),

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

                const SizedBox(height: 10),

                AuthTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Şifrenizi Tekrar Girin',
                  icon: Icons.lock_outline,
                  isPassword: true,
                ),

                const SizedBox(height: 20),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return GoogleAuthButton(
                      onPressed: state.status == AuthStatus.loading
                          ? null
                          : () => _handleGoogleRegister(context),
                      text: 'Google ile Kayıt Olun',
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
                          ? 'Kayıt Oluşturuluyor...'
                          : 'Kayıt Ol',
                      onPressed: state.status == AuthStatus.loading
                          ? () {}
                          : () => _handleRegister(context),
                      width: 300,
                    );
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Zaten hesabınız var mı?',
                      style: GoogleFonts.montserrat(
                        color: Colors.grey.shade700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.router.pop(),
                      child: Text(
                        'Giriş Yapın!',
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

  void _handleRegister(BuildContext context) {
    if (_nameController.text.trim().isEmpty) {
      _showError('Lütfen adınızı girin');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      _showError('Lütfen email adresinizi girin');
      return;
    }

    if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(_emailController.text.trim())) {
      _showError('Geçersiz email formatı');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showError('Şifre en az 6 karakter olmalı');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Şifreler uyuşmuyor');
      return;
    }

    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _handleGoogleRegister(BuildContext context) {
    context.read<AuthBloc>().add(AuthGoogleLoginRequested());
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
