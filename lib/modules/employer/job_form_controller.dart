import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/api/employer_jobs_api.dart';
import 'package:cvapp/core/session/session_service.dart';

class JobFormController extends GetxController {
  final api = Get.find<EmployerJobsApi>();
  final SessionService session = Get.find<SessionService>();
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final description = TextEditingController();
  final location = TextEditingController();
  final company = TextEditingController();
  final type = RxnString(null); // internship | entry
  final paid = false.obs;
  final remote = false.obs;

  final saving = false.obs;
  int? jobId; // null = إنشاء

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['id'] != null) {
      jobId = int.tryParse('${args['id']}');
      if (jobId != null) _load(jobId!);
    }
  }

  Future<void> _load(int id) async {
    try {
      final res = await api.getById(id);
      if (res['status'] == 200) {
        final m = (res['data'] ?? res['job'] ?? res) as Map<String, dynamic>;
        title.text = (m['title'] ?? '').toString();
        description.text = (m['description'] ?? '').toString();
        location.text = (m['location'] ?? '').toString();
        type.value = (m['type'] ?? '').toString().isEmpty
            ? null
            : (m['type'] ?? '').toString();
        paid.value = m['paid'] == 1 || m['paid'] == true;
        remote.value = m['remote'] == 1 || m['remote'] == true;
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    saving.value = true;
    try {
      final userId = session.current.value?['id'] is int
          ? session.current.value!['id'] as int
          : int.tryParse('${session.current.value?['id']}');

      final body = {
        'employer_id': userId.toString(),
        'title': title.text.trim(),
        'description': description.text.trim(),
        'location': location.text.trim(),
        'company': company.text.trim(),
        'type': type.value, // internship | entry | null -> سيُتجاهل إن null
        'paid': paid.value ? 1 : 0,
        'remote': remote.value ? 1 : 0,
      };
      Map<String, dynamic> res;

      if (jobId == null) {
        res = await api.create(body);
        print("add$res");
        print(res);
      } else {
        res = await api.update(jobId!, body);
        print("update $res");
      }

      if (res['status'] == 201 || res['status'] == 200) {
        print("ok must");
        Get.back(result: true);
        Get.snackbar(
            'تم', jobId == null ? 'تم إنشاء الإعلان' : 'تم حفظ التعديلات',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar(
            'فشل الحفظ', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      saving.value = false;
    }
  }
}
