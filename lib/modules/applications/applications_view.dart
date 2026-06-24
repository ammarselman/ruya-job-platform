import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'applications_controller.dart';

class ApplicationsView extends StatelessWidget {
  const ApplicationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ApplicationsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبات التقديم'),
      ),
      body: Obx(() {
        if (c.items.isEmpty && c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.refreshList,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
                SizedBox(height: 8),
                Center(child: Text('لا توجد طلبات بعد')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refreshList,
          child: ListView.builder(
            controller: c.scroll,
            itemCount: c.items.length + 1,
            itemBuilder: (_, i) {
              if (i == c.items.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('تم عرض كل الطلبات'),
                  ),
                );
              }
              final m = c.items[i];
              final title = (m['job_title'] ?? m['title'] ?? 'فرصة').toString();
              final company =
                  (m['company'] ?? m['employer_name'] ?? '').toString();
              final date =
                  (m['created_at'] ?? m['applied_at'] ?? '').toString();
              final status = m['status'];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () => c.openTimeline(m),
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (company.isNotEmpty) Text(company),
                      if (date.isNotEmpty)
                        Text('تاريخ التقديم: $date',
                            style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  trailing: _StatusPill(
                    label: c.statusLabel(status),
                    color: c.statusColor(status),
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

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        border: Border.all(color: color.withOpacity(.45)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}
