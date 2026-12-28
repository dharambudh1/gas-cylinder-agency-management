import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/storage/stock_calculator.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class SuppliersScreen extends StatelessWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSupplierForm(context, cubit),
        icon: const Icon(Icons.add_business_rounded),
        label: const Text('Add Supplier'),
      ),
      body: data.suppliers.isEmpty
          ? const AppEmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'No suppliers yet',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: data.suppliers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = data.suppliers[i];
                final custody = StockCalculator.supplierCustodyByType(
                  data.movements,
                  s.id,
                );
                final payable = StockCalculator.supplierPayable(
                  s.id,
                  data.financialRecords,
                  data.payments,
                );
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '${s.referenceId} • ${s.phone}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded),
                              onPressed: () => _showSupplierForm(
                                context,
                                cubit,
                                existing: s,
                              ),
                            ),
                          ],
                        ),
                        if (s.contactPerson.isNotEmpty)
                          Text('Contact: ${s.contactPerson}'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            AppStatusBadge(
                              label: custody.isEmpty
                                  ? '0 in custody'
                                  : 'Custody: ${custody.values.fold<int>(0, (a, b) => a + b)} cyl',
                              color: AppColors.take,
                              backgroundColor: AppColors.takeLight,
                              icon: Icons.propane_tank_outlined,
                            ),
                            AppStatusBadge(
                              label:
                                  'Payable: ${MoneyUtils.formatPaise(payable)}',
                              color: payable > 0
                                  ? AppColors.danger
                                  : AppColors.give,
                              backgroundColor: payable > 0
                                  ? AppColors.dangerLight
                                  : AppColors.giveLight,
                            ),
                          ],
                        ),
                        if (s.notes != null && s.notes!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Notes: ${s.notes}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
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

  Future<void> _showSupplierForm(
    BuildContext context,
    AgencyCubit cubit, {
    Supplier? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final contactCtrl = TextEditingController(
      text: existing?.contactPerson ?? '',
    );
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    bool isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Supplier' : 'Edit Supplier'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Supplier Name *',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contactCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Contact Person',
                    ),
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
                  await cubit.repo.saveSupplier(
                    id: existing?.id,
                    name: nameCtrl.text,
                    phone: phoneCtrl.text,
                    contactPerson: contactCtrl.text,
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
}
