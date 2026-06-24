import '../../core/http/api_client.dart';
import 'api_paths.dart';

class AdminApi {
  final ApiClient _api;
  AdminApi(this._api);

  // ===== Verification Queue =====
  Future<Map<String, dynamic>> queue({int page = 1, String? q}) async {
    final res = await _api.get(ApiPath.adminVerifyQueue, query: {
      'page': page.toString(),
      if (q != null && q.isNotEmpty) 'q': q,
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  Future<Map<String, dynamic>> jobById(int id) async {
    final res = await _api.get(ApiPath.adminVerifyJob(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// action: approve | reject
  Future<Map<String, dynamic>> verifyAction({
    required int id,
    required String action,
    String? note,
  }) async {
    final res = await _api.post(
      ApiPath.adminVerifyAction(id),
      body: {
        'action': action,
        if (note != null && note.isNotEmpty) 'note': note
      },
      jsonBody: true,
    );
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  // ===== Reports/Flags =====
  Future<Map<String, dynamic>> reports(
      {int page = 1, String? status, String? q}) async {
    final res = await _api.get(ApiPath.adminReports, query: {
      'page': page.toString(),
      if (status != null && status.isNotEmpty) 'status': status, // open|closed
      if (q != null && q.isNotEmpty) 'q': q,
    });
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  Future<Map<String, dynamic>> reportById(int id) async {
    final res = await _api.get(ApiPath.adminReportById(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }

  /// action: resolve | dismiss | remove_content
  Future<Map<String, dynamic>> reportAction({
    required int id,
    required String action,
    String? note,
  }) async {
    final res = await _api.post(
      ApiPath.adminReportAction(id),
      body: {
        'action': action,
        if (note != null && note.isNotEmpty) 'note': note
      },
      jsonBody: true,
    );
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
}
