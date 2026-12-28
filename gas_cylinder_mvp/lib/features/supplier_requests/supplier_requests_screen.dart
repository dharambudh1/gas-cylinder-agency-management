import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/repositories/agency_repository.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';

class SupplierRequestsScreen extends StatelessWidget {
  const SupplierRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final userId = context.read<AuthCubit>().state?.id ?? 'usr-admin';
    final data = cubit.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Supplier Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateRequestDialog(context, cubit),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Request'),
      ),
      body: data.supplierRequests.isEmpty
          ? const AppEmptyState(
              icon: Icons.assignment_outlined,
              title: 'No supplier requests',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: data.supplierRequests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final req = data.supplierRequests[i];
                final sup = data.suppliers
                    .where((s) => s.id == req.supplierId)
                    .firstOrNull;
                final isOpen = req.status == SupplierRequestStatus.pending ||
                    req.status == SupplierRequestStatus.partiallyReceived;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${req.referenceId} • ${sup?.name ?? ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            AppStatusBadge(
                              label: req.status.name.toUpperCase(),
                              color: isOpen ? AppColors.pending : AppColors.give,
                              backgroundColor: isOpen
                                  ? AppColors.pendingLight
                                  : AppColors.giveLight,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${req.purpose == SupplierRequestPurpose.newPurchase ? 'New Purchase' : 'Refill'} • ${AppDateUtils.formatDate(req.businessDate)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...req.items.map((item) {
                          final cyl = data.cylinderTypes
                              .where((c) => c.id == item.cylinderTypeId)
                              .firstOrNull;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${cyl?.name ?? ''}: Requested ${item.requestedQty} | Received ${item.receivedQty} | Pending ${item.pendingQty}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          );
                        }),
                        if (isOpen) ...[
                          const Divider(height: 20),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (req.purpose == SupplierRequestPurpose.refill)
                                OutlinedButton.icon(
                                  onPressed: () => _showDispatchDialog(
                                    context,
                                    cubit,
                                    req,
                                    userId,
                                  ),
                                  icon: const Icon(Icons.outbox_rounded),
                                  label: const Text('Send Empties'),
                                ),
                              FilledButton.icon(
                                onPressed: () => _showReceiveDialog(
                                  context,
                                  cubit,
                                  req,
                                  userId,
                                ),
                                icon: const Icon(Icons.move_to_inbox_rounded),
                                label: Text(
                                  req.purpose ==
                                          SupplierRequestPurpose.newPurchase
                                      ? 'Receive New'
                                      : 'Receive Refilled',
                                ),
                              ),
                              TextButton(
                                onPressed: () => _showCloseDialog(
                                  context,
                                  cubit,
                                  req.id,
                                ),
                                child: const Text(
                                  'Close Remaining',
                                  style: TextStyle(color: AppColors.danger),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showCreateRequestDialog(
    BuildContext context,
    AgencyCubit cubit,
  ) async {
    final data = cubit.data;
    String? supId = data.suppliers.firstOrNull?.id;
    String? cylId = data.cylinderTypes.firstOrNull?.id;
    var purpose = SupplierRequestPurpose.newPurchase;
    int qty = 5;
    final notesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('New Supplier Request'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: supId,
                    decoration: const InputDecoration(labelText: 'Supplier'),
                    items: data.suppliers
                        .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                        .toList(),
                    onChanged: (v) => setState(() => supId = v),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<SupplierRequestPurpose>(
                    segments: const [
                      ButtonSegment(
                        value: SupplierRequestPurpose.newPurchase,
                        label: Text('New Cylinders'),
                      ),
                      ButtonSegment(
                        value: SupplierRequestPurpose.refill,
                        label: Text('Refill'),
                      ),
                    ],
                    selected: {purpose},
                    onSelectionChanged: (s) => setState(() => purpose = s.first),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: cylId,
                    decoration: const InputDecoration(labelText: 'Cylinder Type'),
                    items: data.cylinderTypes
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => cylId = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Text('Quantity')),
                      AppQuantitySelector(
                        value: qty,
                        onChanged: (v) => setState(() => qty = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppNotesField(controller: notesCtrl),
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
                if (supId == null || cylId == null) return;
                try {
                  await cubit.repo.createSupplierRequest(
                    supplierId: supId!,
                    purpose: purpose,
                    lines: [QtyLineInput(cylinderTypeId: cylId!, quantity: qty)],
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
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDispatchDialog(
    BuildContext context,
    AgencyCubit cubit,
    SupplierRequest req,
    String userId,
  ) async {
    final item = req.items.first;
    int qty = 1;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Send Empty Cylinders'),
          content: Row(
            children: [
              const Expanded(child: Text('Quantity to send')),
              AppQuantitySelector(
                value: qty,
                onChanged: (v) => setState(() => qty = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await cubit.repo.dispatchEmptiesToSupplier(
                    supplierId: req.supplierId,
                    requestId: req.id,
                    lines: [
                      QtyLineInput(
                        cylinderTypeId: item.cylinderTypeId,
                        quantity: qty,
                      ),
                    ],
                    userId: userId,
                  );
                  cubit.refresh();
                  if (ctx.mounted) Navigator.of(ctx).pop();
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
              child: const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReceiveDialog(
    BuildContext context,
    AgencyCubit cubit,
    SupplierRequest req,
    String userId,
  ) async {
    final item = req.items.firstWhere((i) => i.pendingQty > 0);
    int qty = item.pendingQty;
    final rateCtrl = TextEditingController(
      text: MoneyUtils.formatPaisePlain(item.expectedRatePaise),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            req.purpose == SupplierRequestPurpose.newPurchase
                ? 'Receive New Cylinders'
                : 'Receive Refilled Cylinders',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Qty (Pending: ${item.pendingQty})')),
                  AppQuantitySelector(
                    value: qty,
                    max: item.pendingQty,
                    onChanged: (v) => setState(() => qty = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Actual Unit Rate (₹)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final ratePaise =
                    MoneyUtils.parseRupeesToPaise(rateCtrl.text) ??
                    item.expectedRatePaise;
                try {
                  final txn = await cubit.repo.receiveFromSupplier(
                    supplierId: req.supplierId,
                    requestId: req.id,
                    purpose: req.purpose,
                    lines: [
                      QtyLineInput(
                        cylinderTypeId: item.cylinderTypeId,
                        quantity: qty,
                        unitPricePaise: ratePaise,
                      ),
                    ],
                    userId: userId,
                  );
                  cubit.refresh();
                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Received via ${txn.referenceId}'),
                      ),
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
              child: const Text('Receive'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCloseDialog(
    BuildContext context,
    AgencyCubit cubit,
    String requestId,
  ) async {
    final reasonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close Remaining Request'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(labelText: 'Reason *'),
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
                await cubit.repo.closeRequestRemainder(
                  requestId: requestId,
                  reason: reasonCtrl.text,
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
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
