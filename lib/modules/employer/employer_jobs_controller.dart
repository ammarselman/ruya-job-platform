import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/employer_jobs_api.dart';

class EmployerJobsController extends GetxController {
  final api = Get.find<EmployerJobsApi>();
  final session = Get.find<SessionService>();

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final refreshing = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  final q = TextEditingController();
  final scroll = ScrollController();

  bool get isEmployer =>
      (session.current.value?['role']?.toString() ?? '') == 'employer';

  @override
  void onInit() {
    super.onInit();
    // if (!isEmployer) {
    //   Get.snackbar('تنبيه', 'هذه الشاشة متاحة لأصحاب العمل فقط',
    //       snackPosition: SnackPosition.BOTTOM);
    //   Future.microtask(() => Get.back());
    //   return;
    // }
    fetch(reset: true);
    scroll.addListener(_onScroll);
  }

  @override
  void onClose() {
    scroll.removeListener(_onScroll);
    scroll.dispose();
    q.dispose();
    super.onClose();
  }

  Future<void> fetch({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      hasMore.value = true;
      items.clear();
    }
    if (!hasMore.value || loading.value) return;

    loading.value = true;
    try {
      final res = await api.list();
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['jobs'] ?? []) as List;
        print(data);
        items.addAll(data.cast<Map<String, dynamic>>());
        print(items);
        // تقدير hasMore
        final meta = res['meta'];
        if (meta is Map && meta.containsKey('hasMore')) {
          hasMore.value = meta['hasMore'] == true;
        } else {
          hasMore.value = data.length >= 10;
        }
        if (hasMore.value) page.value += 1;
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
      refreshing.value = false;
    }
  }

  Future<void> refreshList() async {
    refreshing.value = true;
    await fetch(reset: true);
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }

  Future<void> deleteJob(int id) async {
    final ok = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('حذف الإعلان'),
            content: const Text('هل أنت متأكد من حذف هذا الإعلان؟'),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('حذف')),
            ],
          ),
        ) ??
        false;

    if (!ok) return;
    try {
      final res = await api.delete(id);
      if (res['status'] == 200 || res['status'] == 204) {
        items.removeWhere((e) => '${e['id']}' == '$id');
        Get.snackbar('تم', 'تم حذف الإعلان',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('فشل الحذف', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> togglePublish(int id, bool publish) async {
    try {
      final res = await api.togglePublish(id, publish: publish);
      if (res['status'] == 200) {
        final i = items.indexWhere((e) => '${e['id']}' == '$id');
        if (i >= 0) items[i]['published'] = publish ? 1 : 0;
        Get.snackbar('تم', publish ? 'تم نشر الإعلان' : 'تم إلغاء نشر الإعلان',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar(
            'فشل العملية', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
