import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/storage/stock_calculator.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Finance & Payments'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Receivables'),
              Tab(text: 'Payments'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Receivables (Parties)
            ListView(
              padding: const EdgeInsets.all(16),
              children: data.parties.map((p) {
                final due = StockCalculator.partyReceivable(
                  p.id,
                  data.financialRecords,
                  data.payments,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        p.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(p.referenceId),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppMoneyText(
                            due,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: due > 0 ? AppColors.danger : AppColors.give,
                            ),
                          ),
                          if (due > 0) ...[
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => _showPaymentDialog(
                                context,
                                cubit,
                                direction: PaymentDirection.received,
                                counterpartyId: p.id,
                                name: p.name,
                                maxPaise: due,
                              ),
                              child: const Text('Receive'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            // Payments history
            data.payments.isEmpty
                ? const AppEmptyState(
                    icon: Icons.payments_outlined,
                    title: 'No payments recorded yet',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: data.payments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final pay = data.payments[i];
                      final isIn = pay.direction == PaymentDirection.received;
                      final name = isIn
                          ? data.parties
                                .where((p) => p.id == pay.counterpartyId)
                                .firstOrNull
                                ?.name
                          : data.suppliers
                                .where((s) => s.id == pay.counterpartyId)
                                .firstOrNull
                                ?.name;
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIn
                                ? AppColors.giveLight
                                : AppColors.dangerLight,
                            child: Icon(
                              isIn
                                  ? Icons.call_received_rounded
                                  : Icons.call_made_rounded,
                              color: isIn ? AppColors.give : AppColors.danger,
                            ),
                          ),
                          title: Text(
                            '${pay.referenceId} • ${name ?? ''}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${pay.method.name.toUpperCase()} • ${AppDateUtils.formatDate(pay.businessDate)}'
                            '${pay.externalRef != null ? ' • Ref: ${pay.externalRef}' : ''}',
                          ),
                          trailing: AppMoneyText(
                            pay.amountPaise,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isIn ? AppColors.give : AppColors.danger,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPaymentDialog(
    BuildContext context,
    AgencyCubit cubit, {
    required PaymentDirection direction,
    required String counterpartyId,
    required String name,
    required int maxPaise,
  }) async {
    final amountCtrl = TextEditingController(
      text: MoneyUtils.formatPaisePlain(maxPaise),
    );
    final refCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var method = PaymentMethod.cash;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            direction == PaymentDirection.received
                ? 'Record Payment Received'
                : 'Record Payment Made',
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name • Due: ${MoneyUtils.formatPaise(maxPaise)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount (₹) *'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    initialValue: method,
                    decoration: const InputDecoration(labelText: 'Method'),
                    items: PaymentMethod.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.name.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => method = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: refCtrl,
                    decoration: const InputDecoration(
                      labelText: 'External Ref (Optional)',
                    ),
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
                final paise = MoneyUtils.parseRupeesToPaise(amountCtrl.text) ?? 0;
                try {
                  final p = await cubit.repo.recordPayment(
                    direction: direction,
                    counterpartyId: counterpartyId,
                    amountPaise: paise,
                    method: method,
                    externalRef: refCtrl.text,
                    notes: notesCtrl.text,
                  );
                  cubit.refresh();
                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Payment saved: ${p.referenceId}')),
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
              child: const Text('Save Payment'),
            ),
          ],
        ),
      ),
    );
  }
}
