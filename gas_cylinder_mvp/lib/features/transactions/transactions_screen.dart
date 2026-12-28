import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthCubit>().isAdmin;
    context.watch<AgencyCubit>();
    final data = context.read<AgencyCubit>().data;

    final list = data.transactions.where((t) {
      if (!isAdmin &&
          (t.type == TransactionType.supplierDispatch ||
              t.type == TransactionType.supplierReceiveNew ||
              t.type == TransactionType.supplierReceiveRefill ||
              t.type == TransactionType.opening)) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return t.referenceId.toLowerCase().contains(q) ||
          t.type.name.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by reference ID or type...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const AppEmptyState(
                    icon: Icons.history_rounded,
                    title: 'No transactions found',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final t = list[i];
                      final party = t.partyId != null
                          ? data.parties
                              .where((p) => p.id == t.partyId)
                              .firstOrNull
                          : null;
                      final supplier = t.supplierId != null
                          ? data.suppliers
                              .where((s) => s.id == t.supplierId)
                              .firstOrNull
                          : null;
                      final color = _colorForType(t.type);
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(_iconForType(t.type), color: color),
                          ),
                          title: Text(
                            '${t.referenceId} • ${t.type.name.toUpperCase()}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${party?.name ?? supplier?.name ?? 'Opening'}\n'
                            '${AppDateUtils.formatDateTime(t.businessDate)}',
                          ),
                          isThreeLine: true,
                          trailing: t.totalAmountPaise > 0
                              ? AppMoneyText(
                                  t.totalAmountPaise,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/transactions/${t.id}'),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _colorForType(TransactionType type) => switch (type) {
    TransactionType.give => AppColors.give,
    TransactionType.take => AppColors.take,
    TransactionType.exchange => AppColors.exchange,
    TransactionType.reversal => AppColors.danger,
    _ => AppColors.emptyStock,
  };

  IconData _iconForType(TransactionType type) => switch (type) {
    TransactionType.give => Icons.arrow_upward_rounded,
    TransactionType.take => Icons.arrow_downward_rounded,
    TransactionType.exchange => Icons.swap_horiz_rounded,
    TransactionType.reversal => Icons.undo_rounded,
    _ => Icons.inventory_2_rounded,
  };
}

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthCubit>().isAdmin;
    final user = context.watch<AuthCubit>().state;
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    final txn = data.transactions
        .where((t) => t.id == transactionId)
        .firstOrNull;
    if (txn == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transaction')),
        body: const AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Transaction not found',
        ),
      );
    }

    final party = txn.partyId != null
        ? data.parties.where((p) => p.id == txn.partyId).firstOrNull
        : null;
    final supplier = txn.supplierId != null
        ? data.suppliers.where((s) => s.id == txn.supplierId).firstOrNull
        : null;
    final alreadyReversed = data.transactions.any(
      (t) => t.reversesTransactionId == txn.id,
    );
    final canReverse = isAdmin &&
        !alreadyReversed &&
        txn.type != TransactionType.opening &&
        txn.type != TransactionType.reversal;

    return Scaffold(
      appBar: AppBar(title: Text(txn.referenceId)),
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
                      AppStatusBadge(
                        label: txn.type.name.toUpperCase(),
                        color: AppColors.primary,
                        backgroundColor: AppColors.primaryLight,
                      ),
                      const Spacer(),
                      if (alreadyReversed)
                        const AppStatusBadge(
                          label: 'REVERSED',
                          color: AppColors.danger,
                          backgroundColor: AppColors.dangerLight,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Date: ${AppDateUtils.formatDateTime(txn.businessDate)}'),
                  if (party != null) Text('Party: ${party.name} (${party.referenceId})'),
                  if (supplier != null)
                    Text('Supplier: ${supplier.name} (${supplier.referenceId})'),
                  if (txn.reason != null) Text('Reason: ${txn.reason}'),
                  if (txn.notes != null) Text('Notes: ${txn.notes}'),
                  if (txn.totalAmountPaise > 0) ...[
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        AppMoneyText(
                          txn.totalAmountPaise,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (txn.items.isNotEmpty) ...[
            const Text(
              'Line Items',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: txn.items.map((item) {
                  final cyl = data.cylinderTypes
                      .where((c) => c.id == item.cylinderTypeId)
                      .firstOrNull;
                  return ListTile(
                    title: Text('${item.quantity} × ${cyl?.name ?? ''}'),
                    subtitle: Text('${item.referenceId} • ${item.direction.name}'),
                    trailing: item.lineAmountPaise > 0
                        ? Text(MoneyUtils.formatPaise(item.lineAmountPaise))
                        : const Text('—'),
                  );
                }).toList(),
              ),
            ),
          ],
          if (canReverse) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: () => _reverseDialog(
                context,
                cubit,
                txn.id,
                user?.id ?? 'usr-admin',
              ),
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Reverse Transaction (Admin)'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _reverseDialog(
    BuildContext context,
    AgencyCubit cubit,
    String txnId,
    String userId,
  ) async {
    final reasonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reverse Transaction'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(
            labelText: 'Reversal Reason *',
            hintText: 'e.g., Wrong cylinder count entered',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              try {
                final rev = await cubit.repo.reverseTransaction(
                  transactionId: txnId,
                  reason: reasonCtrl.text,
                  userId: userId,
                );
                cubit.refresh();
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reversed via ${rev.referenceId}')),
                  );
                }
              } on AppException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(e.message),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            child: const Text('Reverse'),
          ),
        ],
      ),
    );
  }
}
