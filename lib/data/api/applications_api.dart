import 'package:http/http.dart' as http;
import '../../core/http/api_client.dart';
import 'api_paths.dart';

class ApplicationsApi {
  final ApiClient _api;
  ApplicationsApi(this._api);

  /// يقدم على فرصة:
  /// required: job_id
  /// optional: user_id (إن احتاج الباك ذلك)، cv_url، cover_letter
  Future<Map<String, dynamic>> apply({
    required int jobId,
    int? userId,
    String? cvUrl,
    String? coverLetter,
  }) async {
    final body = {
      'job_id': jobId,
      if (userId != null) 'user_id': userId,
      if (cvUrl != null && cvUrl.isNotEmpty) 'cv_url': cvUrl,
      if (coverLetter != null && coverLetter.isNotEmpty)
        'cover_letter': coverLetter,
    };

    final http.Response res = await _api.post(
      ApiPath.applications,
      body: body,
      jsonBody: true,
    );

    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  Future<Map<String, dynamic>> list({
    required int userId,
    int page = 1,
  }) async {
    final res = await _api.get(ApiPath.applications, query: {
      'user_id': userId.toString(),
      'page': page.toString(),
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// تفاصيل طلب واحد بما فيها التاريخ/الخط الزمني للحالات (إن توفّر)
  Future<Map<String, dynamic>> details(int id) async {
    final res = await _api.get('${ApiPath.applications}/$id');
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  Future<Map<String, dynamic>> listForJob({
    required int jobId,
    int page = 1,
    String? q, // بحث باسم/بريد المتقدم
  }) async {
    print(jobId);
    final res = await _api.get(ApiPath.employerJobApplicants(jobId));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    print(map);
    return map;
  }

  // تحديث حالة الطلب
  Future<Map<String, dynamic>> updateStatus({
    required int applicationId,
    required String status, // pending|review|interview|accepted|rejected
    String? note,
  }) async {
    final res = await _api.post(
      ApiPath.applicationStatus(applicationId),
      body: {
        'status': status,
        if (note != null && note.isNotEmpty) 'note': note
      },
      jsonBody: true,
    );
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
}
