import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/storage/stock_calculator.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthCubit>().isAdmin;
    final userId = context.watch<AuthCubit>().state?.id ?? 'usr-admin';
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Stock Overview')),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAddTypeDialog(context, cubit, userId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Cylinder'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        children: [
          if (isAdmin)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.giveLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_rounded, color: AppColors.give, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tap edit on any cylinder type to add, update, or clear agency Filled and Empty stock.',
                      style: TextStyle(
                        color: AppColors.give,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ...data.cylinderTypes.map((c) {
            final s = StockCalculator.summaryForType(data.movements, c.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              c.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            c.referenceId,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (isAdmin) ...[
                            IconButton(
                              tooltip: 'Edit Stock',
                              icon: const Icon(Icons.edit_rounded),
                              onPressed: () => _showStockForm(
                                context,
                                cubit,
                                userId,
                                initialType: c,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Clear Agency Stock',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.danger,
                              ),
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context,
                                  title: 'Clear Agency Stock?',
                                  message:
                                      'Set Filled and Empty stock at agency for ${c.name} to 0?',
                                  confirmLabel: 'Clear',
                                  isDestructive: true,
                                );
                                if (!ok) return;
                                await cubit.repo.setAgencyStock(
                                  cylinderTypeId: c.id,
                                  targetFilled: 0,
                                  targetEmpty: 0,
                                  userId: userId,
                                  notes: 'Cleared agency stock',
                                );
                                cubit.refresh();
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _StockPill('Filled', s.agencyFilled, AppColors.give, AppColors.giveLight),
                          _StockPill('Empty', s.agencyEmpty, AppColors.emptyStock, AppColors.emptyStockLight),
                          _StockPill('With Parties', s.withParties, AppColors.pending, AppColors.pendingLight),
                          _StockPill('Total Tracked', s.totalTracked, AppColors.textPrimary, AppColors.surface),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (!isAdmin)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: AppEmptyState(
                icon: Icons.info_outline_rounded,
                title: 'Read-Only View',
                subtitle: 'Only Admin can update agency stock.',
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showStockForm(
    BuildContext context,
    AgencyCubit cubit,
    String userId, {
    CylinderType? initialType,
  }) async {
    final data = cubit.data;
    String? typeId = initialType?.id ?? data.cylinderTypes.firstOrNull?.id;
    if (typeId == null) return;

    var summary = StockCalculator.summaryForType(data.movements, typeId);
    final filledCtrl = TextEditingController(
      text: summary.agencyFilled.toString(),
    );
    final emptyCtrl = TextEditingController(
      text: summary.agencyEmpty.toString(),
    );
    final notesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Edit Stock — ${initialType?.name ?? ''}'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: filledCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Filled Qty',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: emptyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Empty Qty',
                          ),
                        ),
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
                final filled = int.tryParse(filledCtrl.text.trim());
                final empty = int.tryParse(emptyCtrl.text.trim());
                if (filled == null || empty == null || filled < 0 || empty < 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid non-negative whole numbers.'),
                    ),
                  );
                  return;
                }
                try {
                  await cubit.repo.setAgencyStock(
                    cylinderTypeId: typeId,
                    targetFilled: filled,
                    targetEmpty: empty,
                    userId: userId,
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
              child: const Text('Save Stock'),
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _showAddTypeDialog(
    BuildContext context,
    AgencyCubit cubit,
    String userId,
  ) async {
    final nameCtrl = TextEditingController();
    final sizeCtrl = TextEditingController();
    final filledCtrl = TextEditingController(text: '0');
    final emptyCtrl = TextEditingController(text: '0');
    final notesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Cylinder Type'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Label * (e.g. 10 KG Domestic)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sizeCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Size (KG) *'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: filledCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Filled Qty',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: emptyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Empty Qty',
                        ),
                      ),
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
              final size = double.tryParse(sizeCtrl.text.trim()) ?? 0;
              final filled = int.tryParse(filledCtrl.text.trim()) ?? 0;
              final empty = int.tryParse(emptyCtrl.text.trim()) ?? 0;
              try {
                final cyl = await cubit.repo.saveCylinderType(
                  name: nameCtrl.text,
                  sizeKg: size,
                  defaultSalePaise: 0,
                  defaultRefillPaise: 0,
                  defaultPurchasePaise: 0,
                  notes: notesCtrl.text,
                );
                if (filled > 0 || empty > 0) {
                  await cubit.repo.setAgencyStock(
                    cylinderTypeId: cyl.id,
                    targetFilled: filled,
                    targetEmpty: empty,
                    userId: userId,
                    notes: 'Initial stock',
                  );
                }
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
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill(this.label, this.value, this.color, this.bg);

  final String label;
  final int value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
