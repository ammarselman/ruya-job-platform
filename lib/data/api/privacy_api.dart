import '../../core/http/api_client.dart';
import 'api_paths.dart';

class PrivacyApi {
  final ApiClient _api;
  PrivacyApi(this._api);

  // ===== مستخدم عادي =====

  /// إنشاء طلب خصوصية: type = export | delete
  Future<Map<String, dynamic>> createRequest({
    required int userId,
    required String type, // 'export' | 'delete'
    String? note,
  }) async {
    final res = await _api.post(ApiPath.privacyRequests, jsonBody: true, body: {
      'user_id': userId,
      'type': type,
      if (note != null && note.isNotEmpty) 'note': note,
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// قائمة طلباتي
  Future<Map<String, dynamic>> myRequests(
      {required int userId, int page = 1}) async {
    final res = await _api.get(ApiPath.privacyRequests, query: {
      'user_id': userId.toString(),
      'page': page.toString(),
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// طلب واحد (للحالة)
  Future<Map<String, dynamic>> requestById(int id) async {
    final res = await _api.get(ApiPath.privacyRequestById(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// رابط تحميل التصدير (إن كان جاهزًا)
  String exportDownloadUrl(int requestId) {
    return _api.baseUrl + ApiPath.privacyExportDownload(requestId);
  }

  // ===== أدمن =====

  /// قائمة كل الطلبات مع فلاتر (type/status)
  Future<Map<String, dynamic>> adminList(
      {int page = 1, String? type, String? status, String? q}) async {
    final res = await _api.get(ApiPath.privacyRequests, query: {
      'page': '$page',
      if (type != null && type.isNotEmpty) 'type': type, // export|delete
      if (status != null && status.isNotEmpty)
        'status': status, // open|approved|denied|completed
      if (q != null && q.isNotEmpty) 'q': q,
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// إجراء أدمن: approve | deny | complete (مع ملاحظة اختيارية)
  Future<Map<String, dynamic>> adminAction({
    required int id,
    required String action, // approve|deny|complete
    String? note,
  }) async {
    final res = await _api
        .post(ApiPath.privacyRequestAction(id), jsonBody: true, body: {
      'action': action,
      if (note != null && note.isNotEmpty) 'note': note,
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
}
