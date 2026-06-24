import 'package:cvapp/core/session/session_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/api/applications_api.dart';

class ApplicationsController extends GetxController {
  final appsApi = Get.find<ApplicationsApi>();
  final session = Get.find<SessionService>();

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final refreshing = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  final scroll = ScrollController();

  int? get userId {
    final raw = session.current.value?['id'];
    if (raw == null) return null;
    if (raw is int) return raw;
    return int.tryParse('$raw');
  }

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
      final res = await appsApi.list(userId: userId!, page: page.value);
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['applications'] ?? []) as List;
        items.addAll(data.cast<Map<String, dynamic>>());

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

  String statusLabel(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'pending':
        return 'قيد المراجعة';
      case 'review':
        return 'تحت المراجعة';
      case 'interview':
        return 'مقابلة';
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return s.isEmpty ? 'غير محدد' : s;
    }
  }

  Color statusColor(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'pending':
      case 'review':
        return Colors.amber;
      case 'interview':
        return Colors.blue;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> openTimeline(Map<String, dynamic> item) async {
    try {
      // إن لم تكن التفاصيل موجودة مسبقاً، نجلبها
      final idRaw = item['id'];
      final id = (idRaw is int) ? idRaw : int.tryParse('$idRaw') ?? 0;
      if (id == 0) return;

      final res = await appsApi.details(id);
      if (res['status'] == 200) {
        final m =
            (res['data'] ?? res['application'] ?? res) as Map<String, dynamic>;
        final List history =
            (m['history'] ?? []) as List; // [{at, by, action, note}]
        _showTimelineDialog(history.cast<Map<String, dynamic>>());
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _showTimelineDialog(List<Map<String, dynamic>> history) {
    Get.dialog(
      AlertDialog(
        title: const Text('سجل الحالة'),
        content: SizedBox(
          width: 420,
          child: history.isEmpty
              ? const Text('لا يوجد سجل متاح.')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: history.map((h) {
                    final at = (h['at'] ?? '').toString();
                    final action = (h['action'] ?? '').toString();
                    final note = (h['note'] ?? '').toString();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.timeline),
                      title: Text(action.isEmpty ? '—' : action),
                      subtitle:
                          Text([at, if (note.isNotEmpty) note].join('\n')),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إغلاق')),
        ],
      ),
    );
  }
}
