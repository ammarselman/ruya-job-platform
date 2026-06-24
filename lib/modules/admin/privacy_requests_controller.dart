import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/privacy_api.dart';

class AdminPrivacyRequestsController extends GetxController {
  final session = Get.find<SessionService>();
  final api = Get.find<PrivacyApi>();

  bool get isAdmin =>
      (session.current.value?['role']?.toString() ?? '') == 'admin';

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  final type = RxnString(null); // export|delete|null
  final status = RxnString(null); // open|approved|denied|completed|null
  final q = TextEditingController();
  final scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    if (!isAdmin) {
      Get.snackbar('تنبيه', 'هذه الشاشة للمشرفين فقط',
          snackPosition: SnackPosition.BOTTOM);
      Future.microtask(() => Get.back());
      return;
    }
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
      final res = await api.adminList(
        page: page.value,
        type: type.value,
        status: status.value,
        q: q.text.trim().isEmpty ? null : q.text.trim(),
      );
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['requests'] ?? []) as List;
        items.addAll(data.cast<Map<String, dynamic>>());
        hasMore.value = data.length >= 10;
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
    }
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }

  Future<void> doAction(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    String action = 'approve'; // approve | deny | complete
    final noteCtrl = TextEditingController();

    final ok = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('تنفيذ إجراء'),
            content: StatefulBuilder(
              builder: (_, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: action,
                    items: const [
                      DropdownMenuItem(value: 'approve', child: Text('قبول')),
                      DropdownMenuItem(value: 'deny', child: Text('رفض')),
                      DropdownMenuItem(
                          value: 'complete', child: Text('وضع مكتمل')),
                    ],
                    onChanged: (v) => setState(() => action = v ?? 'approve'),
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('تنفيذ')),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    try {
      final res = await api.adminAction(
          id: id, action: action, note: noteCtrl.text.trim());
      if (res['status'] == 200) {
        // تحديث بصري: غيّر الحالة محليًا أو أعد الجلب
        final idx = items.indexWhere((e) => '${e['id']}' == '$id');
        if (idx >= 0) {
          items[idx]['status'] = (action == 'deny')
              ? 'denied'
              : (action == 'complete' ? 'completed' : 'approved');
        }
        Get.snackbar('تم', 'تم تنفيذ الإجراء',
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
