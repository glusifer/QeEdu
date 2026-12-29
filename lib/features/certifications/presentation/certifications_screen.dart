import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';
import 'package:qe_edu/features/library/data/library_repository.dart';

class CertificationsScreen extends ConsumerWidget {
  const CertificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certsAsync = ref.watch(certificationsStreamProvider);

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.certifications),
      body: certsAsync.when(
        data: (certs) {
          if (certs.isEmpty) {
            return Center(
              child: QeEmptyState(
                icon: Icons.school,
                title: context.l10n.noCertificationsYet,
                hint: context.l10n.noCertificationsYetHint,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: certs.length,
            itemBuilder: (context, index) {
              final c = certs[index];
              final now = ref.watch(clockProvider).now();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: const RoundedRectangleBorder(
                  borderRadius: QeBorderRadius.lg,
                ),
                child: ListTile(
                  leading: const Icon(Icons.school),
                  title: Text(c.name),
                  subtitle: Text(switch (daysToExam(c, now)) {
                    null => context.l10n.certificationNoExamDate,
                    0 => context.l10n.certificationExamToday,
                    < 0 => context.l10n.certificationExamPassed,
                    final days => context.l10n.certificationDaysToExam(days),
                  }),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showManageSheet(context, ref, c),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(context.l10n.errorWithDetails(e.toString()))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createDialog(context, ref),
        tooltip: context.l10n.newCertification,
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
          title: Text(c.l10n.newCertification),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 80,
                decoration: InputDecoration(labelText: c.l10n.name),
              ),
              _ExamDateTile(
                examDate: examDate,
                contentPadding: EdgeInsets.zero,
                onChanged: (date) => setState(() => examDate = date),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, null),
              child: Text(c.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, controller.text.trim()),
              child: Text(c.l10n.create),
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
      builder: (context) => _ManageCertificationSheet(certificationId: c.id),
    );
  }
}

/// Shows an exam date and lets the learner pick, change or remove it.
class _ExamDateTile extends ConsumerWidget {
  final DateTime? examDate;
  final ValueChanged<DateTime?> onChanged;
  final EdgeInsetsGeometry? contentPadding;

  const _ExamDateTile({
    required this.examDate,
    required this.onChanged,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = examDate;
    return ListTile(
      contentPadding: contentPadding,
      leading: const Icon(Icons.calendar_month),
      title: Text(
        date == null
            ? context.l10n.noExamDate
            : context.l10n.examOnDate(
                MaterialLocalizations.of(context).formatShortDate(date),
              ),
      ),
      trailing: date == null
          ? null
          : IconButton(
              icon: const Icon(Icons.clear),
              tooltip: context.l10n.removeExamDate,
              onPressed: () => onChanged(null),
            ),
      onTap: () async {
        final now = ref.read(clockProvider).now();
        final today = DateTime(now.year, now.month, now.day);
        final picked = await showDatePicker(
          context: context,
          initialDate: date != null && !date.isBefore(today)
              ? date
              : DateTime(now.year, now.month, now.day + 30),
          firstDate: today,
          lastDate: DateTime(now.year + 10, now.month, now.day),
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

class _ManageCertificationSheet extends ConsumerWidget {
  final int certificationId;

  const _ManageCertificationSheet({required this.certificationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watched, not passed in, so a new date shows at once.
    final certification = ref
        .watch(certificationsStreamProvider)
        .valueOrNull
        ?.where((c) => c.id == certificationId)
        .firstOrNull;
    if (certification == null) return const SizedBox.shrink();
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
                tooltip: context.l10n.delete,
                onPressed: () async {
                  final confirmed = await QeConfirmDialog.show(
                    context,
                    title: context.l10n.deleteNamed(certification.name),
                    content: context.l10n.deleteExamHint,
                    confirmLabel: context.l10n.delete,
                    isDestructive: true,
                  );
                  if (!confirmed) return;
                  await ref
                      .read(certificationsRepositoryProvider)
                      .deleteCertification(certification.id);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
        _ExamDateTile(
          examDate: certification.examDate == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(certification.examDate!),
          onChanged: (date) => ref
              .read(certificationsRepositoryProvider)
              .updateCertification(certification.id, examDate: Value(date)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(context.l10n.linkedPacks),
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
                      title: Text(
                        pack.title,
                        textDirection: contentDirection(pack.title),
                        textAlign: contentAlign(context),
                      ),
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
                error: (e, _) => Center(
                  child: Text(context.l10n.errorWithDetails(e.toString())),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(context.l10n.errorWithDetails(e.toString())),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

final _linkedPackIdsProvider = FutureProvider.autoDispose.family<Set<int>, int>(
  (ref, certId) {
    return ref.read(certificationsRepositoryProvider).getLinkedPackIds(certId);
  },
);
