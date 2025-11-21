import 'dart:io';

import 'package:failures/failures.dart';
import 'package:oxidized/oxidized.dart';
import 'package:test_integration/features/api/auth_api.dart';

class AuthRepository {
  AuthRepository({
    AuthApi? authApi,
  }) : _authApi = authApi ?? AuthApi();

  final AuthApi _authApi;

  Future<Result<Unit, Failure>> login({
    required String username,
    required String password,
  }) async {
    try {
      await _authApi.login(
        username: username,
        password: password,
      );
      return const Result.ok(unit);
    } on RequestException {
      return Result.err(RequestFailure());
    } on SocketException {
      return Result.err(SocketFailure());
    } on DatabaseException {
      return Result.err(DatabaseFailure());
    } on ResultException catch (e) {
      return Result.err(ResultFailure(e.message));
    }
  }
}
