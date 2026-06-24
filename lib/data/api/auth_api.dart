import 'package:http/http.dart' as http;
import '../../core/http/api_client.dart';
import 'api_paths.dart';

class AuthApi {
  final ApiClient _api;
  AuthApi(this._api);

  // LOGIN (موجود مسبقاً)
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final http.Response res = await _api.post(
      ApiPath.login,
      body: {'email': email.trim(), 'password': password},
      jsonBody: true,
    );
    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }

  // SIGNUP (جديد) — بدون توكن: الباك يعيد بيانات المستخدم مباشرة
  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role, // student | employer
  }) async {
    final http.Response res = await _api.post(
      ApiPath.signup,
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'role': role,
      },
      jsonBody: true,
    );

    // لو الباك يطلب form-urlencoded، بدّل إلى:
    // final http.Response res = await _api.post(
    //   ApiPath.signup,
    //   jsonBody: false,
    //   body: {
    //     'name': name.trim(),
    //     'email': email.trim(),
    //     'password': password,
    //     'role': role,
    //   },
    // );

    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }

  // إرسال كود التحقق إلى البريد
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final http.Response res = await _api.post(
      ApiPath.forgot,
      body: {'email': email.trim()},
      jsonBody: true,
    );

    // لو الباك يطلب form-urlencoded بدّل إلى:
    // final http.Response res = await _api.post(
    //   ApiPath.forgot,
    //   jsonBody: false,
    //   body: {'email': email.trim()},
    // );

    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }

  // التحقق من الرمز (OTP)
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String code,
  }) async {
    final http.Response res = await _api.post(
      ApiPath.verifyOtp,
      body: {'email': email.trim(), 'code': code.trim()},
      jsonBody: true,
    );

    // لو الباك يستخدم form-urlencoded:
    // final http.Response res = await _api.post(
    //   ApiPath.verifyOtp,
    //   jsonBody: false,
    //   body: {'email': email.trim(), 'code': code.trim()},
    // );

    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }

  // إعادة تعيين كلمة المرور
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code, // أو otp
    required String newPassword,
    String? resetToken, // إن كان الباك يحتاجه
  }) async {
    final body = {
      'email': email.trim(),
      'code': code.trim(),
      'password': newPassword,
      if (resetToken != null) 'reset_token': resetToken,
    };

    final http.Response res = await _api.post(
      ApiPath.resetPassword,
      body: body,
      jsonBody: true,
    );

    // لو الباك يستخدم form-urlencoded:
    // final http.Response res = await _api.post(
    //   ApiPath.resetPassword,
    //   jsonBody: false,
    //   body: body,
    // );

    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }
}
