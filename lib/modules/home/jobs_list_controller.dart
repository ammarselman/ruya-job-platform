import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/api/jobs_api.dart';

class JobsListController extends GetxController {
  final JobsApi api = Get.find<JobsApi>();

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final refreshing = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  // بحث + فلاتر
  final q = TextEditingController();
  final remote = RxnBool(null); // null = الكل
  final paid = RxnBool(null);
  final type = RxnString(null); // 'internship' | 'entry' | null

  final scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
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

  Map<String, dynamic> _filtersMap() {
    final m = <String, dynamic>{};
    if (remote.value != null) m['remote'] = remote.value == true ? 1 : 0;
    if (paid.value != null) m['paid'] = paid.value == true ? 1 : 0;
    if (type.value != null && type.value!.isNotEmpty) m['type'] = type.value!;
    return m;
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
      final res = await api.list(
        q: q.text.trim().isEmpty ? null : q.text.trim(),
        page: page.value,
        filters: _filtersMap().isEmpty ? null : _filtersMap(),
      );
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['jobs'] ?? []) as List;
        items.addAll(data.cast<Map<String, dynamic>>());
        // تقدير hasMore: إمّا من meta أو من طول الصفحة
        final meta = res['meta'];
        if (meta is Map && meta.containsKey('hasMore')) {
          hasMore.value = meta['hasMore'] == true;
        } else {
          // في حال عدم وجود meta: إذا الصفحة الحالية أقل من 10 عناصر نعتبرها الأخيرة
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

  void applyFilters({bool trigger = true}) {
    if (trigger) fetch(reset: true);
  }

  void clearFilters() {
    remote.value = null;
    paid.value = null;
    type.value = null;
    fetch(reset: true);
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }
}
