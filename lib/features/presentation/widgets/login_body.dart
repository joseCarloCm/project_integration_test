import 'package:elegant_notification/elegant_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/presentation/cubit/login_cubit.dart';

class LoginBody extends StatefulWidget {
  const LoginBody({super.key});

  @override
  State<LoginBody> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginBody> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final loginCubit = context.read<LoginCubit>();
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        final status = state.status;
        if (status == LoginStatus.success) {
          ElegantNotification.success(
                  description: const Text('Login successful'))
              .show(context);
          // Navegar a la pantalla de artículos después del login exitoso
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.of(context).pushReplacementNamed('/articles');
          });
        } else if (status == LoginStatus.failure) {
          ElegantNotification.error(description: Text(state.message))
              .show(context);
        }
      },
      builder: (context, state) {
        final status = state.status;

        return Stack(
          children: [
            Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Login',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      key: const ValueKey('usernameField'),
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'Username'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const ValueKey('passwordField'),
                      controller: passCtrl,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      key: const ValueKey('loginButton'),
                      onPressed: () {
                        loginCubit.login(
                          username: emailCtrl.text,
                          password: passCtrl.text,
                        );
                      },
                      child: const Text('Login'),
                    ),
                  ],
                ),
              ),
            ),
            if (status == LoginStatus.loading)
              Positioned.fill(
                  child: ColoredBox(
                color: Colors.black.withOpacity(0.5),
                child: const Center(child: CircularProgressIndicator()),
              ))
          ],
        );
      },
    );
  }
}
