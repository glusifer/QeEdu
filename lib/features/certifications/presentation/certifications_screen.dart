import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

class CertificationsScreen extends ConsumerWidget {
  const CertificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certsAsync = ref.watch(certificationsStreamProvider);

    return Scaffold(
      appBar: const QeAppBar(title: 'Certifications'),
      body: certsAsync.when(
        data: (certs) {
          if (certs.isEmpty) {
            return const Center(
              child: QeEmptyState(
                icon: Icons.school,
                title: 'No Certifications Yet',
                hint:
                    'Track an exam date and link packs to it so Library and Home can show your progress.',
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: certs.length,
            itemBuilder: (context, index) {
              final c = certs[index];
              final daysLeft = c.examDate == null
                  ? null
                  : DateTime.fromMillisecondsSinceEpoch(
                      c.examDate!,
                    ).difference(DateTime.now()).inDays;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: const RoundedRectangleBorder(
                  borderRadius: QeBorderRadius.lg,
                ),
                child: ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(c.name),
                  subtitle: Text(
                    daysLeft == null
                        ? 'No exam date set • ${c.status}'
                        : daysLeft >= 0
                        ? '$daysLeft days to exam • ${c.status}'
                        : 'Exam date passed • ${c.status}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showManageSheet(context, ref, c),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _createDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    DateTime? examDate;

    final name = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: const Text('New Certification'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  examDate == null
                      ? 'No exam date'
                      : 'Exam: ${examDate!.toLocal().toString().split(' ').first}',
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: c,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => examDate = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, null),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, controller.text.trim()),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (name != null && name.isNotEmpty) {
      await ref
          .read(certificationsRepositoryProvider)
          .createCertification(name: name, examDate: examDate);
    }
  }

  void _showManageSheet(BuildContext context, WidgetRef ref, Certification c) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      builder: (context) => _ManageCertificationSheet(certification: c),
    );
  }
}

class _ManageCertificationSheet extends ConsumerWidget {
  final Certification certification;

  const _ManageCertificationSheet({required this.certification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packsAsync = ref.watch(packsStreamProvider);
    final linkedNamesAsync = ref.watch(
      _linkedPackIdsProvider(certification.id),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  certification.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: () async {
                  await ref
                      .read(certificationsRepositoryProvider)
                      .deleteCertification(certification.id);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Linked packs'),
          ),
        ),
        Flexible(
          child: packsAsync.when(
            data: (packs) {
              return linkedNamesAsync.when(
                data: (linkedIds) => ListView.builder(
                  shrinkWrap: true,
                  itemCount: packs.length,
                  itemBuilder: (context, index) {
                    final pack = packs[index];
                    final isLinked = linkedIds.contains(pack.id);
                    return CheckboxListTile(
                      title: Text(pack.title),
                      value: isLinked,
                      onChanged: (checked) async {
                        final repo = ref.read(certificationsRepositoryProvider);
                        if (checked ?? false) {
                          await repo.linkPack(certification.id, pack.id);
                        } else {
                          await repo.unlinkPack(certification.id, pack.id);
                        }
                        ref.invalidate(
                          _linkedPackIdsProvider(certification.id),
                        );
                      },
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

final _linkedPackIdsProvider = FutureProvider.family<Set<int>, int>((
  ref,
  certId,
) {
  return ref.read(certificationsRepositoryProvider).getLinkedPackIds(certId);
});
