import 'package:http/http.dart' as http;
import '../../core/http/api_client.dart';
import 'api_paths.dart';

class JobsApi {
  final ApiClient _api;
  JobsApi(this._api);

  /// q: بحث نصي
  /// page: رقم الصفحة
  /// filters: remote(bool), paid(bool), type('internship'|'entry')
  Future<Map<String, dynamic>> list({
    String? q,
    int page = 1,
    Map<String, dynamic>? filters,
  }) async {
    final query = <String, dynamic>{
      if (q != null && q.isNotEmpty) 'q': q,
      'page': page,
      if (filters != null) ...filters.map((k, v) => MapEntry(k, v?.toString())),
    };
    final http.Response res = await _api.get(ApiPath.jobsList, query: query);
    final map = ApiClient.decode(res);
    map['status'] = res.statusCode;
    return map;
  }

  // تفاصيل فرصة
  Future<Map<String, dynamic>> details(int id) async {
    final http.Response res = await _api.get(ApiPath.jobDetails(id));
    final map = ApiClient.decode(res)..['status'] = res.statusCode;
    return map;
  }
}
