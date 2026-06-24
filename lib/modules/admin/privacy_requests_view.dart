import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'privacy_requests_controller.dart';

class AdminPrivacyRequestsView extends StatelessWidget {
  const AdminPrivacyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(AdminPrivacyRequestsController());

    return Scaffold(
      appBar: AppBar(title: const Text('طلبات الخصوصية')),
      body: Obx(() {
        if (c.items.isEmpty && c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () async => c.fetch(reset: true),
          child: ListView.builder(
            controller: c.scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: (c.items.isEmpty ? 1 : c.items.length + 2),
            itemBuilder: (_, i) {
              // شريط الفلاتر دائمًا في الأعلى
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _FiltersBar(c: c),
                );
              }

              if (c.items.isEmpty) {
                return const Column(
                  children: [
                    SizedBox(height: 120),
                    Icon(Icons.shield_rounded, size: 56, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('لا توجد طلبات'),
                  ],
                );
              }

              if (i == c.items.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('— نهاية —'),
                  ),
                );
              }

              final m = c.items[i - 1];
              final id = int.tryParse('${m['id']}') ?? 0;
              final type = (m['type'] ?? '').toString(); // export | delete
              final status = (m['status'] ?? '')
                  .toString(); // open|approved|denied|completed
              final userName = (m['user_name'] ?? m['name'] ?? '').toString();
              final createdAt = (m['created_at'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(
                    (type == 'delete' ? 'حذف حساب' : 'تصدير بيانات') +
                        (userName.isNotEmpty ? ' — $userName' : ''),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (createdAt.isNotEmpty)
                        Text('التاريخ: $createdAt',
                            style: const TextStyle(color: Colors.black54)),
                      Text('الحالة: $status'),
                    ],
                  ),
                  trailing: IconButton(
                    tooltip: 'إجراء',
                    onPressed: () => c.doAction(m),
                    icon: const Icon(Icons.rule_folder_outlined),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  final AdminPrivacyRequestsController c;
  const _FiltersBar({required this.c});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // النوع
        Flexible(
          fit: FlexFit.tight,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.type.value,
              hint: const Text('النوع'),
              isExpanded: false,
              items: const [
                DropdownMenuItem(value: 'export', child: Text('تصدير')),
                DropdownMenuItem(value: 'delete', child: Text('حذف')),
              ],
              onChanged: (v) => c.type.value = v,
            ),
          ),
        ),

        // الحالة
        Flexible(
          fit: FlexFit.tight,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.status.value,
              hint: const Text('الحالة'),
              isExpanded: false,
              items: const [
                DropdownMenuItem(value: 'open', child: Text('قيد المعالجة')),
                DropdownMenuItem(value: 'approved', child: Text('مقبول')),
                DropdownMenuItem(value: 'denied', child: Text('مرفوض')),
                DropdownMenuItem(value: 'completed', child: Text('مكتمل')),
              ],
              onChanged: (v) => c.status.value = v,
            ),
          ),
        ),
        // البحث
        Expanded(
          child: TextField(
            controller: c.q,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => c.fetch(reset: true),
            decoration: InputDecoration(
              hintText: 'بحث باسم المستخدم/البريد…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),

        // زر تطبيق: امنعه من طلب عرض لا نهائي
        IntrinsicWidth(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => c.fetch(reset: true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('تطبيق'),
            ),
          ),
        ),
      ],
    );
  }
}
