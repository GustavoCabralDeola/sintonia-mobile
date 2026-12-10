import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/login/models/user.dart';

class LoginService {
  LoginService({required this.dio});

  final Dio dio;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      'auth/login',
      data: {'email': email, 'password': password},
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('A resposta do login está vazia.');
    }

    return AuthResponse.fromJson(data);
  }
}
