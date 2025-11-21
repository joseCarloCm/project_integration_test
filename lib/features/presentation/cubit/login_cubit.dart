import 'package:equatable/equatable.dart';
import 'package:failures/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_integration/features/repository/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required this.authRepository,
  }) : super(const LoginState());

  final AuthRepository authRepository;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(state.copyWith(status: LoginStatus.loading));

    final result =
        await authRepository.login(username: username, password: password);

    result.when(ok: (success) {
      emit(state.copyWith(status: LoginStatus.success));
    }, err: (failure) {
      if (failure is ResultFailure) {
        emit(state.copyWith(
          status: LoginStatus.failure,
          message: failure.message,
        ));
      } else {
        emit(state.copyWith(
          status: LoginStatus.failure,
          message: 'Ocurrio un error inesperado',
        ));
      }
    });
  }
}
