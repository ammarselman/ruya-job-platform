import 'package:get/get.dart';
import '../../core/http/api_client.dart';
import '../../core/session/session_service.dart';
import '../../data/api/admin_api.dart';
import '../../data/api/applications_api.dart';
import '../../data/api/auth_api.dart';
import '../../data/api/employer_jobs_api.dart';
import '../../data/api/jobs_api.dart';
import '../../data/api/privacy_api.dart';
import '../../data/api/profile_api.dart';

class AuthBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<SessionService>(SessionService(), permanent: true);
    Get.put<ApiClient>(ApiClient(), permanent: true);
    Get.put<AuthApi>(AuthApi(Get.find<ApiClient>()),
        permanent: true); // مهم للّوجين
  }
}
