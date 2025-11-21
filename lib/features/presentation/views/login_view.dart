import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/presentation/cubit/login_cubit.dart';
import 'package:test_integration/features/presentation/widgets/login_body.dart';
import 'package:test_integration/features/repository/auth_repository.dart';
import 'package:test_integration/injector.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(
        authRepository: sl<AuthRepository>(),
      ),
      child: const LoginBody(),
    );
  }
}
