import 'dart:convert';
import 'package:cvapp/core/session/session_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../core/http/api_client.dart';
import 'api_paths.dart';

class ProfileApi {
  final ApiClient _api;
  ProfileApi(this._api);
  final SessionService session = Get.find<SessionService>();
  Future<Map<String, dynamic>> getProfile() async {
    final userId = session.current.value?['id'] is int
        ? session.current.value!['id'] as int
        : int.tryParse('${session.current.value?['id']}');
    print(userId);
    final res = await _api.get("${ApiPath.profile}/$userId");
    print('REQUESTED URL => ${res.request?.url}');
    print(res);
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async {
    final userId = session.current.value?['id'] is int
        ? session.current.value!['id'] as int
        : int.tryParse('${session.current.value?['id']}');
    final res = await _api.post("${ApiPath.profile}/$userId", body: body);
    print(res.body);
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// رفع CV بصيغة PDF. نتوقع أن الباك يرد بـ { cv_url: '...' }
  Future<Map<String, dynamic>> uploadCvPdf(String filePath) async {
    final userId = session.current.value?['id'] is int
        ? session.current.value!['id'] as int
        : int.tryParse('${session.current.value?['id']}');
    final streamed = await _api.uploadMultipart(
      "${ApiPath.profileCv}/$userId/cv",
      fileFieldName: 'file_field', // غيّر الاسم لو الباك يستخدم اسم حقل آخر
      file_field: filePath,
      contentType: 'application/pdf',
    );
    final res = await http.Response.fromStream(streamed);
    print(res.body);
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
  //توليد الcv

  // استدعاء توليد CV: POST أو GET حسب الباك عندك
  Future<Map<String, dynamic>> generateCv(int userId) async {
    // إن كان الباك يريد POST:
    final res = await _api.post('cv/generate/$userId', body: {});
    // لو كان GET بدلاً من POST: await _api.get('cv/generate/$userId');
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    print(map);
    return map;
  }

  // لبناء رابط التنزيل القياسي: cv/{userId}/download
  String buildDownloadUrl(int userId) {
    // إن كان ApiClient عنده baseUrl:
    final base = _api.baseUrl.endsWith('/') ? _api.baseUrl : '${_api.baseUrl}/';
    return '${base}cv/$userId/download';
  }
}
