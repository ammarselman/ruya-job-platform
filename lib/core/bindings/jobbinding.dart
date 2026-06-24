import 'package:get/get.dart';

import '../../data/api/jobs_api.dart';

class Jobbinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => JobsApi(Get.find()));
  }
}
