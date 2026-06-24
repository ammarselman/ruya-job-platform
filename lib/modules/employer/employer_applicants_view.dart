import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'employer_applicants_controller.dart';

class EmployerApplicantsView extends StatelessWidget {
  const EmployerApplicantsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(EmployerApplicantsController());

    return Scaffold(
      appBar: AppBar(title: const Text('المتقدمون')),
      body: Obx(() {
        if (c.items.isEmpty && c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.refreshList,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: _SearchBar(controller: c),
                ),
                const SizedBox(height: 120),
                const Icon(Icons.group_outlined, size: 56, color: Colors.grey),
                const SizedBox(height: 8),
                const Center(child: Text('لا يوجد متقدمون بعد')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refreshList,
          child: ListView.builder(
            controller: c.scroll,
            itemCount: c.items.length + 2, // رأس + عناصر + ذيل
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _SearchBar(controller: c), // لا تستخدم const هنا
                );
              }
              if (i == c.items.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('تم عرض كل المتقدمين'),
                  ),
                );
              }

              final m = c.items[i - 1];
              final id = int.tryParse('${m['id']}') ?? 0;
              final name = (m['applicant_name'] ?? m['name'] ?? '').toString();
              final email = (m['email'] ?? '').toString();
              final date =
                  (m['created_at'] ?? m['applied_at'] ?? '').toString();
              final status = m['status'];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () => c.openDetails(m),
                  title: Text(name.isEmpty ? '—' : name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (email.isNotEmpty) Text(email),
                      if (date.isNotEmpty)
                        Text('تاريخ التقديم: $date',
                            style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _StatusPill(
                          label: c.statusLabel(status),
                          color: c.statusColor(status)),
                      IconButton(
                        tooltip: 'تغيير الحالة',
                        onPressed: () => c.changeStatus(m),
                        icon: const Icon(Icons.edit_note_outlined),
                      ),
                    ],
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

class _SearchBar extends StatelessWidget {
  final EmployerApplicantsController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.q,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => controller.fetch(reset: true),
            decoration: InputDecoration(
              hintText: 'ابحث باسم/بريد المتقدم…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IntrinsicWidth(
          // يجعل الزر بعرض محتواه
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => controller.fetch(reset: true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('بحث'),
            ),
          ),
        ),
      ],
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
