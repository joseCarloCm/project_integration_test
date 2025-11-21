import 'package:failures/failures.dart';

class AuthApi {
  Future<void> login({
    required String username,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    if (username.isEmpty || password.isEmpty) {
      throw const ResultException('Invalid username or password');
    }

    if (username == 'user' && password == '123456') {
      return;
    } else {
      throw const ResultException('Invalid username or password');
    }
  }
}
