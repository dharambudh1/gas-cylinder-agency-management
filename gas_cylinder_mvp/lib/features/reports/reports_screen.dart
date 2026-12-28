import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/models.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Draft filter state (edited by user)
  final Set<String> _draftPartyIds = {};
  DateTime? _draftFromDate;
  DateTime? _draftToDate;

  // Applied filter state (used to query results on Submit)
  bool _hasSubmitted = false;
  Set<String> _appliedPartyIds = {};
  DateTime? _appliedFromDate;
  DateTime? _appliedToDate;

  void _applyFilters() {
    setState(() {
      _hasSubmitted = true;
      _appliedPartyIds = Set.of(_draftPartyIds);
      _appliedFromDate = _draftFromDate;
      _appliedToDate = _draftToDate;
    });
  }

  void _clearFilters() {
    setState(() {
      _hasSubmitted = false;
      _draftPartyIds.clear();
      _draftFromDate = null;
      _draftToDate = null;
      _appliedPartyIds = {};
      _appliedFromDate = null;
      _appliedToDate = null;
    });
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom
        ? (_draftFromDate ?? DateTime.now())
        : (_draftToDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _draftFromDate = AppDateUtils.dateOnly(picked);
      } else {
        _draftToDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final data = context.read<AgencyCubit>().data;

    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final effectiveFrom = _appliedFromDate;
    final effectiveTo = _appliedToDate ?? (_appliedFromDate != null ? endOfToday : null);

    final rows = data.transactions.where((t) {
      if (t.type != TransactionType.give && t.type != TransactionType.take) {
        return false;
      }
      if (_appliedPartyIds.isNotEmpty &&
          (t.partyId == null || !_appliedPartyIds.contains(t.partyId))) {
        return false;
      }
      if (effectiveFrom != null && t.businessDate.isBefore(effectiveFrom)) {
        return false;
      }
      if (effectiveTo != null && t.businessDate.isAfter(effectiveTo)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.businessDate.compareTo(a.businessDate));

    int totalSalesPaise = 0;
    int totalGivenQty = 0;
    int totalTakenQty = 0;
    for (final t in rows) {
      if (t.type == TransactionType.give) {
        totalSalesPaise += t.totalAmountPaise;
        totalGivenQty += t.items.fold<int>(0, (s, i) => s + i.quantity);
      } else if (t.type == TransactionType.take) {
        totalTakenQty += t.items.fold<int>(0, (s, i) => s + i.quantity);
      }
    }

    final rangeLabel = (_appliedFromDate == null && _appliedToDate == null)
        ? 'Lifetime'
        : '${_appliedFromDate != null ? AppDateUtils.formatDate(_appliedFromDate!) : 'Beginning'} → '
            '${_appliedToDate != null ? AppDateUtils.formatDate(_appliedToDate!) : 'Today'}';

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Filters card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (_draftPartyIds.isNotEmpty ||
                          _draftFromDate != null ||
                          _draftToDate != null ||
                          _appliedPartyIds.isNotEmpty ||
                          _appliedFromDate != null ||
                          _appliedToDate != null)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear_all_rounded, size: 18),
                          label: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _draftPartyIds.isEmpty
                        ? 'Parties: All'
                        : 'Parties: ${_draftPartyIds.length} selected',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: data.parties.map((p) {
                      final selected = _draftPartyIds.contains(p.id);
                      return FilterChip(
                        label: Text(p.name),
                        selected: selected,
                        onSelected: (val) => setState(() {
                          if (val) {
                            _draftPartyIds.add(p.id);
                          } else {
                            _draftPartyIds.remove(p.id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DateFilterButton(
                          label: 'From Date',
                          value: _draftFromDate != null
                              ? AppDateUtils.formatDate(_draftFromDate!)
                              : 'Beginning',
                          onTap: () => _pickDate(isFrom: true),
                          onClear: _draftFromDate != null
                              ? () => setState(() => _draftFromDate = null)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateFilterButton(
                          label: 'To Date',
                          value: _draftToDate != null
                              ? AppDateUtils.formatDate(_draftToDate!)
                              : 'Today',
                          onTap: () => _pickDate(isFrom: false),
                          onClear: _draftToDate != null
                              ? () => setState(() => _draftToDate = null)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _applyFilters,
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Submit'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (!_hasSubmitted)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: AppEmptyState(
                  icon: Icons.filter_list_rounded,
                  title: 'Select filters and tap Submit',
                  subtitle:
                      'Report results will appear here after you submit.',
                ),
              ),
            )
          else ...[
            // Summary strip
            Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary ($rangeLabel)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      _Metric('Entries', '${rows.length}', AppColors.textPrimary),
                      _Metric('Given (Filled)', '$totalGivenQty', AppColors.give),
                      _Metric('Returned (Empty)', '$totalTakenQty', AppColors.take),
                      _Metric(
                        'Total Sales',
                        MoneyUtils.formatPaise(totalSalesPaise),
                        AppColors.give,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Per-transaction results
          if (rows.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: AppEmptyState(
                  icon: Icons.bar_chart_rounded,
                  title: 'No records match your filters',
                  subtitle: 'Try clearing the party or date filters.',
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: rows.map((t) {
                  final party = t.partyId != null
                      ? data.parties.where((p) => p.id == t.partyId).firstOrNull
                      : null;
                  final isGive = t.type == TransactionType.give;
                  final itemSummary = t.items.map((item) {
                    final cyl = data.cylinderTypes
                        .where((c) => c.id == item.cylinderTypeId)
                        .firstOrNull;
                    return '${item.quantity} × ${cyl?.name ?? 'Cylinder'}';
                  }).join(', ');

                  return Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isGive
                              ? AppColors.giveLight
                              : AppColors.takeLight,
                          child: Icon(
                            isGive
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: isGive ? AppColors.give : AppColors.take,
                          ),
                        ),
                        title: Text(
                          '${isGive ? 'GIVEN' : 'EMPTY RETURN'} • ${party?.name ?? 'Unknown'}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${t.referenceId} • ${AppDateUtils.formatDateTime(t.businessDate)}\n'
                          '$itemSummary'
                          '${t.notes != null && t.notes!.isNotEmpty ? '\n${t.notes}' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: isGive
                            ? Text(
                                MoneyUtils.formatPaise(t.totalAmountPaise),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.give,
                                  fontSize: 15,
                                ),
                              )
                            : const AppStatusBadge(
                                label: 'No Charge',
                                color: AppColors.emptyStock,
                                backgroundColor: AppColors.emptyStockLight,
                              ),
                      ),
                      const Divider(height: 1),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
          suffixIcon: onClear != null
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onClear,
                )
              : null,
        ),
        child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
