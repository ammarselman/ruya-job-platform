import 'package:get/get.dart';
import '../../data/api/admin_api.dart';
import '../../data/api/applications_api.dart';
import '../../data/api/auth_api.dart';
import '../../data/api/employer_jobs_api.dart';
import '../../data/api/jobs_api.dart';
import '../../data/api/privacy_api.dart';
import '../../data/api/profile_api.dart';
import '../http/api_client.dart';
import '../session/session_service.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<SessionService>(SessionService(), permanent: true);
    Get.put<ApiClient>(ApiClient(), permanent: true);
    Get.put<AuthApi>(AuthApi(Get.find<ApiClient>()),
        permanent: true); // مهم للّوجين
    Get.put<ApplicationsApi>(ApplicationsApi(Get.find<ApiClient>()),
        permanent: true);
    Get.put<ProfileApi>(ProfileApi(Get.find<ApiClient>()), permanent: true);
    Get.put<EmployerJobsApi>(EmployerJobsApi(Get.find<ApiClient>()),
        permanent: true);
    Get.put<AdminApi>(AdminApi(Get.find<ApiClient>()), permanent: true);
    Get.put<PrivacyApi>(PrivacyApi(Get.find<ApiClient>()), permanent: true);
    Get.lazyPut(() => JobsApi(Get.find()));
  }
}
