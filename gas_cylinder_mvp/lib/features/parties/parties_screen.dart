import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/storage/stock_calculator.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';

class PartiesScreen extends StatefulWidget {
  const PartiesScreen({super.key});

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthCubit>().isAdmin;
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    final filtered = data.parties.where((p) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q) ||
          p.referenceId.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Parties (Customers)')),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showPartyForm(context, cubit),
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Add Party'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name, phone, or reference ID...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const AppEmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No parties found',
                    subtitle: 'Try a different search or add a new party.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = filtered[i];
                      final custody = StockCalculator.partyCustodyByType(
                        data.movements,
                        p.id,
                      );
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: p.isActive
                                ? AppColors.primaryLight
                                : AppColors.emptyStockLight,
                            child: Icon(
                              Icons.storefront_rounded,
                              color: p.isActive
                                  ? AppColors.primary
                                  : AppColors.emptyStock,
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (!p.isActive) ...[
                                const SizedBox(width: 8),
                                const AppStatusBadge(
                                  label: 'Inactive',
                                  color: AppColors.emptyStock,
                                  backgroundColor: AppColors.emptyStockLight,
                                ),
                              ],
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${p.referenceId} • ${p.phone}'),
                              if (custody.isNotEmpty)
                                Text(
                                  'Pending return: ${custody.entries.map((e) {
                                    final c = data.cylinderTypes.where((x) => x.id == e.key).firstOrNull;
                                    return '${e.value}×${c?.name.split(' ').first ?? ''}KG';
                                  }).join(', ')}',
                                  style: const TextStyle(
                                    color: AppColors.pending,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          trailing: isAdmin
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit Party',
                                      icon: const Icon(Icons.edit_rounded),
                                      onPressed: () => _showPartyForm(
                                        context,
                                        cubit,
                                        existing: p,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete Party',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.danger,
                                      ),
                                      onPressed: () async {
                                        final ok = await showConfirmDialog(
                                          context,
                                          title: 'Delete Party?',
                                          message:
                                              'Delete ${p.name} (${p.referenceId})?',
                                          confirmLabel: 'Delete',
                                          isDestructive: true,
                                        );
                                        if (!ok) return;
                                        try {
                                          await cubit.repo.deleteParty(p.id);
                                          cubit.refresh();
                                        } on AppException catch (e) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  SnackBar(
                                                    content: Text(e.message),
                                                    backgroundColor:
                                                        AppColors.danger,
                                                  ),
                                                );
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class PartyDetailScreen extends StatelessWidget {
  const PartyDetailScreen({super.key, required this.partyId});

  final String partyId;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthCubit>().isAdmin;
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    final party = data.parties.where((p) => p.id == partyId).firstOrNull;
    if (party == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Party')),
        body: const AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Party not found',
        ),
      );
    }

    final custody = StockCalculator.partyCustodyByType(data.movements, party.id);
    final due = StockCalculator.partyReceivable(
      party.id,
      data.financialRecords,
      data.payments,
    );
    final txns = data.transactions.where((t) => t.partyId == party.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(party.name),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Edit Party',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => _showPartyForm(context, cubit, existing: party),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          party.referenceId,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AppStatusBadge(
                        label: party.isActive ? 'Active' : 'Inactive',
                        color: party.isActive
                            ? AppColors.give
                            : AppColors.emptyStock,
                        backgroundColor: party.isActive
                            ? AppColors.giveLight
                            : AppColors.emptyStockLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Phone: ${party.phone}'),
                  if (party.address.isNotEmpty) Text('Address: ${party.address}'),
                  if (party.notes != null && party.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Notes: ${party.notes}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.give),
                onPressed: party.isActive
                    ? () => context.push('/transactions/give?partyId=${party.id}')
                    : null,
                icon: const Icon(Icons.arrow_upward_rounded),
                label: const Text('Give'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.take),
                onPressed: custody.isNotEmpty
                    ? () => context.push('/transactions/take?partyId=${party.id}')
                    : null,
                icon: const Icon(Icons.arrow_downward_rounded),
                label: const Text('Take Empty'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Return Pending',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (custody.isEmpty)
                          const Text(
                            'No cylinders pending',
                            style: TextStyle(color: AppColors.textSecondary),
                          )
                        else
                          ...custody.entries.map((e) {
                            final c = data.cylinderTypes
                                .where((x) => x.id == e.key)
                                .firstOrNull;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '${e.value} × ${c?.name ?? e.key}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.pending,
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Amount Due',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            MoneyUtils.formatPaise(due),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: due > 0
                                  ? AppColors.danger
                                  : AppColors.give,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Transaction History (${txns.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (txns.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No transactions recorded for this party yet.'),
              ),
            )
          else
            Card(
              child: Column(
                children: txns.map((t) {
                  return ListTile(
                    title: Text(
                      '${t.referenceId} • ${t.type.name.toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(AppDateUtils.formatDateTime(t.businessDate)),
                    trailing: (isAdmin && t.totalAmountPaise > 0)
                        ? AppMoneyText(
                            t.totalAmountPaise,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          )
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/transactions/${t.id}'),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _showPartyForm(
  BuildContext context,
  AgencyCubit cubit, {
  Party? existing,
}) async {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
  final addressCtrl = TextEditingController(text: existing?.address ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  bool isActive = existing?.isActive ?? true;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(existing == null ? 'Add Party' : 'Edit Party'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Party Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 12),
                AppNotesField(controller: notesCtrl),
                if (existing != null) ...[
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (v) => setState(() => isActive = v),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await cubit.repo.saveParty(
                  id: existing?.id,
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  address: addressCtrl.text,
                  isActive: isActive,
                  notes: notesCtrl.text,
                );
                cubit.refresh();
                if (ctx.mounted) Navigator.of(ctx).pop();
              } on AppException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(e.message)),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
