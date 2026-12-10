import 'package:dio/dio.dart';

class SignService {
  SignService({required this.dio});

  final Dio dio;

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await dio.post(
      'auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
  }
}
