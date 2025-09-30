import 'dart:async';
import 'package:bloc_chat_app/core/router/app_router.gr.dart';
import 'package:bloc_chat_app/widgets/auth_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:auto_route/auto_route.dart';
import '../bloc/auth_bloc.dart';

@RoutePage()
class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  Timer? _verificationTimer;
  Timer? _resendTimer;
  bool _canResendEmail = false;
  int _resendCountdown = 60;

  @override
  void initState() {
    super.initState();
    _startVerificationCheck();
    _startResendCountdown();
  }

  void _startVerificationCheck() {
    _verificationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      context.read<AuthBloc>().add(AuthEmailVerificationChecked());
    });
  }

  void _startResendCountdown() {
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _canResendEmail = true;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) =>
            p.status != c.status ||
            p.successMessage != c.successMessage ||
            p.errorMessage != c.errorMessage,
        listener: (context, state) {
          // Yönlendirme
          if (state.status == AuthStatus.unauthenticated) {
            context.router.replaceAll([const LoginRoute()]);
            return;
          }
          if (state.status == AuthStatus.authenticated) {
            context.router.replaceAll([const HomeRoute()]);
            return;
          }

          // Mesajlar (önce mevcut snackbar'ı kapat)
          final messenger = ScaffoldMessenger.of(context);
          if (state.successMessage?.isNotEmpty == true) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state.errorMessage?.isNotEmpty == true) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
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
              vertical: 40.0,
              horizontal: 20.0,
            ),
            child: Column(
              children: [
                const SizedBox(height: 40),

                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(60),
                    border: Border.all(color: Colors.blue.shade100, width: 2),
                  ),
                  child: Icon(
                    Icons.email_outlined,
                    size: 60,
                    color: Colors.blue.shade400,
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  'E-posta Doğrulama',
                  style: GoogleFonts.montserrat(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '${state.user?.email ?? 'E-posta adresinize'} adresine '
                        'bir doğrulama linki gönderdik.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),

                Text(
                  'Lütfen e-posta kutunuzu kontrol edin ve\ndoğrulama linkine tıklayın.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 40),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state.status == AuthStatus.loading) {
                      return Column(
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            'Doğrulama kontrol ediliyor...',
                            style: GoogleFonts.montserrat(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: 30),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return AuthElevatedButton(
                      text: _canResendEmail
                          ? 'Doğrulama E-postasını Tekrar Gönder'
                          : 'Tekrar Gönder ($_resendCountdown s)',
                      onPressed:
                          _canResendEmail && state.status != AuthStatus.loading
                          ? () => _resendEmail(context)
                          : () {},
                      width: 320,
                    );
                  },
                ),

                const SizedBox(height: 15),

                AuthElevatedButton(
                  text: 'Doğrulamayı Kontrol Et',
                  onPressed: () {
                    context.read<AuthBloc>().add(
                      AuthEmailVerificationChecked(),
                    );
                  },
                  width: 320,
                  backgroundColor: Colors.grey.shade100,
                  textColor: Colors.black87,
                ),

                const SizedBox(height: 40),

                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.amber.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'E-posta gelmedi mi? Spam/Junk klasörünü kontrol edin.',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: Colors.amber.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Başka hesap kullanmak mı istiyorsunuz?',
                        style: GoogleFonts.montserrat(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),

                        overflow: TextOverflow.ellipsis,

                        textAlign: TextAlign.right,
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      },
                      child: Text(
                        'Çıkış Yap',
                        style: GoogleFonts.montserrat(
                          color: Colors.red.shade600,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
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

  void _resendEmail(BuildContext context) {
    context.read<AuthBloc>().add(AuthEmailVerificationRequested());
    setState(() {
      _canResendEmail = false;
      _resendCountdown = 60;
    });
    _startResendCountdown();
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }
}
