import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    return Scaffold(
      appBar: AppBar(title: const Text('Non-Tax Bills')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showIssueBillDialog(context, cubit),
        icon: const Icon(Icons.receipt_long_rounded),
        label: const Text('Issue Bill'),
      ),
      body: data.bills.isEmpty
          ? const AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No bills issued yet',
              subtitle:
                  'Generate a single-party non-tax bill from unbilled posted sales.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: data.bills.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final b = data.bills[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      '${b.referenceId} • ${b.partyNameSnapshot}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${AppDateUtils.formatDate(b.issueDate)} • ${b.lines.length} line(s)',
                    ),
                    trailing: AppMoneyText(
                      b.totalAmountPaise,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    onTap: () => _showBillPreview(context, b, data.settings),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showIssueBillDialog(
    BuildContext context,
    AgencyCubit cubit,
  ) async {
    final data = cubit.data;
    String? partyId = data.parties.firstOrNull?.id;
    final selectedSaleIds = <String>{};
    final customerNotesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final billedIds = data.bills.expand((b) => b.saleIds).toSet();
          final eligibleSales = data.financialRecords
              .where(
                (r) =>
                    r.type == AllocationTargetType.sale &&
                    r.counterpartyId == partyId &&
                    r.status == FinancialStatus.posted &&
                    !billedIds.contains(r.id),
              )
              .toList();

          return AlertDialog(
            title: const Text('Issue Non-Tax Bill'),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: partyId,
                      decoration: const InputDecoration(labelText: 'Party'),
                      items: data.parties
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        partyId = v;
                        selectedSaleIds.clear();
                      }),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Eligible Unbilled Sales',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    if (eligibleSales.isEmpty)
                      const Text(
                        'No unbilled sales for this party.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    else
                      ...eligibleSales.map(
                        (s) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.referenceId),
                          subtitle: Text(AppDateUtils.formatDate(s.businessDate)),
                          secondary: AppMoneyText(s.totalAmountPaise),
                          value: selectedSaleIds.contains(s.id),
                          onChanged: (checked) => setState(() {
                            if (checked == true) {
                              selectedSaleIds.add(s.id);
                            } else {
                              selectedSaleIds.remove(s.id);
                            }
                          }),
                        ),
                      ),
                    const SizedBox(height: 8),
                    AppNotesField(
                      controller: customerNotesCtrl,
                      label: 'Customer-visible Notes (Optional)',
                    ),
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
                  if (partyId == null || selectedSaleIds.isEmpty) return;
                  try {
                    final bill = await cubit.repo.issueBill(
                      partyId: partyId!,
                      saleIds: selectedSaleIds.toList(),
                      customerNotes: customerNotesCtrl.text,
                    );
                    cubit.refresh();
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                      _showBillPreview(context, bill, data.settings);
                    }
                  } on AppException catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  }
                },
                child: const Text('Issue Bill'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showBillPreview(
    BuildContext context,
    Bill bill,
    AgencySettings settings,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bill ${bill.referenceId}'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  bill.agencyNameSnapshot,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(bill.agencyAddressSnapshot),
                Text('Phone: ${bill.agencyPhoneSnapshot}'),
                const Divider(height: 20),
                Text(
                  'Bill To: ${bill.partyNameSnapshot} (${bill.partyRefSnapshot})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('Date: ${AppDateUtils.formatDate(bill.issueDate)}'),
                const Divider(height: 20),
                ...bill.lines.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${l.cylinderName} × ${l.quantity} (${l.saleReferenceId})',
                          ),
                        ),
                        Text(MoneyUtils.formatPaise(l.lineAmountPaise)),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total (Non-Tax)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      MoneyUtils.formatPaise(bill.totalAmountPaise),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                if (bill.customerNotes != null) ...[
                  const SizedBox(height: 12),
                  Text('Note: ${bill.customerNotes}'),
                ],
                const SizedBox(height: 12),
                Text(
                  settings.billFooter,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
