import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../core/http/api_client.dart';
import '../../core/session/session_service.dart';
import 'api_paths.dart';

class EmployerJobsApi {
  final ApiClient _api;
  EmployerJobsApi(this._api);
  final SessionService session = Get.find<SessionService>();
  // قائمة الإعلانات مع بحث/صفحة
  Future<Map<String, dynamic>> list({String? q, int page = 1}) async {
    final userId = session.current.value?['id'] is int
        ? session.current.value!['id'] as int
        : int.tryParse('${session.current.value?['id']}');
    final res = await _api.get("${ApiPath.employerJobs}?user_id=$userId");
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    print(map);
    return map;
  }

  // إنشاء إعلان
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final http.Response res =
        await _api.post(ApiPath.employerJobs, body: body, jsonBody: true);
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  // جلب إعلان واحد
  Future<Map<String, dynamic>> getById(int id) async {
    final http.Response res = await _api.get(ApiPath.employerJobById(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  // تعديل إعلان
  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> body) async {
    final http.Response res =
        await _api.put(ApiPath.employerJobById(id), body: body);
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    print(map);
    return map;
  }

  // حذف إعلان
  Future<Map<String, dynamic>> delete(int id) async {
    final http.Response res = await _api.delete(ApiPath.employerJobById(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  // تغيير حالة النشر (نشر/إلغاء نشر)
  Future<Map<String, dynamic>> togglePublish(int id,
      {required bool publish}) async {
    final http.Response res = await _api.post(
      '${ApiPath.employerJobById(id)}/publish',
      body: {'publish': publish},
      jsonBody: true,
    );
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
}
