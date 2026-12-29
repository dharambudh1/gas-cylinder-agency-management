import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/theme/app_colors.dart';
import '../../core/errors/app_exception.dart';
import '../../core/models/models.dart';
import '../../core/repositories/agency_repository.dart';
import '../../core/storage/stock_calculator.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../shared/widgets/app_widgets.dart';
import '../auth/agency_cubit.dart';
import '../auth/auth_cubit.dart';

enum TxnFormMode { give, take }

/// Direct inline Give / Take entry widget with a 2-tab bar.
/// Renders the active form directly at its natural height so there are
/// no fixed heights, clipped widgets, or nested scroll traps on mobile.
class DirectGiveTakeTabs extends StatefulWidget {
  const DirectGiveTakeTabs({
    super.key,
    this.initialMode = TxnFormMode.give,
    this.initialPartyId,
  });

  final TxnFormMode initialMode;
  final String? initialPartyId;

  @override
  State<DirectGiveTakeTabs> createState() => _DirectGiveTakeTabsState();
}

class _DirectGiveTakeTabsState extends State<DirectGiveTakeTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late TxnFormMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _tabController = TabController(
      length: 2,
      initialIndex: _mode == TxnFormMode.take ? 1 : 0,
      vsync: this,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final next =
            _tabController.index == 1 ? TxnFormMode.take : TxnFormMode.give;
        if (next != _mode) {
          setState(() => _mode = next);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            onTap: (index) => setState(
              () => _mode = index == 1 ? TxnFormMode.take : TxnFormMode.give,
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            indicator: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            tabs: const [
              Tab(
                icon: Icon(Icons.arrow_upward_rounded, color: AppColors.give),
                text: 'Give Cylinder',
              ),
              Tab(
                icon: Icon(Icons.arrow_downward_rounded, color: AppColors.take),
                text: 'Take Empty',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: _DirectTxnForm(
            key: ValueKey(_mode),
            mode: _mode,
            initialPartyId: widget.initialPartyId,
          ),
        ),
      ],
    );
  }
}

class TransactionFormScreen extends StatelessWidget {
  const TransactionFormScreen({
    super.key,
    required this.mode,
    this.initialPartyId,
  });

  final TxnFormMode mode;
  final String? initialPartyId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Give / Take Cylinder')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: DirectGiveTakeTabs(
              initialMode: mode,
              initialPartyId: initialPartyId,
            ),
          ),
        ),
      ),
    );
  }
}

class _DirectTxnForm extends StatefulWidget {
  const _DirectTxnForm({super.key, required this.mode, this.initialPartyId});

  final TxnFormMode mode;
  final String? initialPartyId;

  @override
  State<_DirectTxnForm> createState() => _DirectTxnFormState();
}

class _DirectTxnFormState extends State<_DirectTxnForm> {
  String? _partyId;
  String? _typeId;
  int _qty = 1;
  final _purchasePriceCtrl = TextEditingController();
  final _sellPriceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _selectedDateTime = DateTime.now();
  bool _saving = false;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _selectedDateTime.hour,
        time?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _partyId = widget.initialPartyId;
  }

  @override
  void dispose() {
    _purchasePriceCtrl.dispose();
    _sellPriceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncDefaultPrices(CylinderType? cyl) {
    if (cyl == null || widget.mode != TxnFormMode.give) return;
    _purchasePriceCtrl.text = MoneyUtils.formatPaisePlain(
      cyl.defaultPurchasePaise,
    );
    _sellPriceCtrl.text = MoneyUtils.formatPaisePlain(cyl.defaultSalePaise);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AgencyCubit>();
    final cubit = context.read<AgencyCubit>();
    final data = cubit.data;
    final user = context.read<AuthCubit>().state;

    final isGive = widget.mode == TxnFormMode.give;
    final accent = isGive ? AppColors.give : AppColors.take;

    final activeParties = data.parties.where((p) => p.isActive).toList();
    final activeTypes = data.cylinderTypes.where((c) => c.isActive).toList();

    final partyCustody = _partyId != null
        ? StockCalculator.partyCustodyByType(data.movements, _partyId!)
        : <String, int>{};

    final selectableTypes = isGive
        ? activeTypes
        : data.cylinderTypes
              .where((c) => (partyCustody[c.id] ?? 0) > 0)
              .toList();

    if (_typeId == null || !selectableTypes.any((c) => c.id == _typeId)) {
      _typeId = selectableTypes.isNotEmpty ? selectableTypes.first.id : null;
      final first =
          selectableTypes.where((c) => c.id == _typeId).firstOrNull;
      _syncDefaultPrices(first);
    }

    final selectedCyl =
        selectableTypes.where((c) => c.id == _typeId).firstOrNull;
    final maxQty = selectedCyl == null
        ? 1
        : isGive
        ? StockCalculator.summaryForType(
            data.movements,
            selectedCyl.id,
          ).agencyFilled
        : (partyCustody[selectedCyl.id] ?? 0);

    if (_qty > maxQty && maxQty > 0) _qty = maxQty;
    final sellPaise = MoneyUtils.parseRupeesToPaise(_sellPriceCtrl.text) ?? 0;
    final estimatedTotal = isGive ? sellPaise * _qty : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: activeParties.any((p) => p.id == _partyId)
                  ? _partyId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Party (Customer)',
                prefixIcon: Icon(Icons.storefront_rounded),
              ),
              items: activeParties
                  .map(
                    (p) => DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.name} (${p.referenceId})'),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() {
                _partyId = val;
                if (!isGive) {
                  _typeId = null;
                  _qty = 1;
                }
              }),
            ),
            const SizedBox(height: 14),
            if (!isGive && _partyId == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Select a party to see their pending cylinders.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else if (!isGive && selectableTypes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'This party has no cylinders left to return.',
                  style: TextStyle(
                    color: AppColors.pending,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                initialValue: _typeId,
                decoration: const InputDecoration(
                  labelText: 'Cylinder Type',
                  prefixIcon: Icon(Icons.propane_tank_rounded),
                ),
                items: selectableTypes.map((c) {
                  final count = isGive
                      ? StockCalculator.summaryForType(
                          data.movements,
                          c.id,
                        ).agencyFilled
                      : (partyCustody[c.id] ?? 0);
                  final label = isGive
                      ? '${c.name} (Avail: $count)'
                      : '${c.name} (Pending: $count)';
                  return DropdownMenuItem(value: c.id, child: Text(label));
                }).toList(),
                onChanged: (v) => setState(() {
                  _typeId = v;
                  _qty = 1;
                  final cyl =
                      selectableTypes.where((c) => c.id == v).firstOrNull;
                  _syncDefaultPrices(cyl);
                }),
              ),
              const SizedBox(height: 14),
              if (isGive) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _purchasePriceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Purchase (₹) *',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _sellPriceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Sell (₹) *',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isGive ? 'Quantity Given' : 'Quantity Returned',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          isGive
                              ? 'Available filled: $maxQty'
                              : 'Pending return: $maxQty',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppQuantitySelector(
                    value: _qty,
                    max: maxQty > 0 ? maxQty : 1,
                    onChanged: (v) => setState(() => _qty = v),
                  ),
                ],
              ),
              if (isGive) ...[
                const Divider(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sale Total',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    AppMoneyText(
                      estimatedTotal,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AppColors.give,
                      ),
                    ),
                  ],
                ),
              ],
            ],
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(10),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date & Time *',
                  prefixIcon: Icon(Icons.event_rounded),
                  suffixIcon: Icon(Icons.edit_calendar_rounded),
                ),
                child: Text(AppDateUtils.formatDateTime(_selectedDateTime)),
              ),
            ),
            const SizedBox(height: 14),
            AppNotesField(controller: _notesCtrl),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: (_saving || selectedCyl == null || maxQty <= 0)
                  ? null
                  : () => _submit(context, cubit, user?.id ?? 'usr-entry'),
              icon: Icon(
                isGive
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
              ),
              label: Text(
                _saving
                    ? 'Saving...'
                    : (isGive ? 'Give Cylinder' : 'Take Empty'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    AgencyCubit cubit,
    String userId,
  ) async {
    if (_partyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a party first.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final CylinderTransaction txn;
      if (widget.mode == TxnFormMode.give) {
        final purchasePaise = MoneyUtils.parseRupeesToPaise(
          _purchasePriceCtrl.text,
        );
        final sellPaise = MoneyUtils.parseRupeesToPaise(_sellPriceCtrl.text);
        if (purchasePaise == null || purchasePaise <= 0) {
          throw const AppException(
            'VALIDATION',
            'Please enter a valid Purchase Price.',
          );
        }
        if (sellPaise == null || sellPaise <= 0) {
          throw const AppException(
            'VALIDATION',
            'Please enter a valid Sell Price.',
          );
        }
        final combinedNotes = [
          'Purchase: ${MoneyUtils.formatPaise(purchasePaise)}',
          'Sell: ${MoneyUtils.formatPaise(sellPaise)}',
          if (_notesCtrl.text.trim().isNotEmpty) _notesCtrl.text.trim(),
        ].join(' | ');
        txn = await cubit.repo.postGive(
          partyId: _partyId!,
          lines: [
            QtyLineInput(
              cylinderTypeId: _typeId!,
              quantity: _qty,
              unitPricePaise: sellPaise,
            ),
          ],
          userId: userId,
          businessDate: _selectedDateTime,
          notes: combinedNotes,
        );
      } else {
        txn = await cubit.repo.postTake(
          partyId: _partyId!,
          lines: [QtyLineInput(cylinderTypeId: _typeId!, quantity: _qty)],
          userId: userId,
          businessDate: _selectedDateTime,
          notes: _notesCtrl.text,
        );
      }
      cubit.refresh();
      _notesCtrl.clear();
      setState(() => _qty = 1);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.give,
          content: Text(
            'Saved ${txn.referenceId}'
            '${txn.totalAmountPaise > 0 ? ' • ${MoneyUtils.formatPaise(txn.totalAmountPaise)}' : ''}',
          ),
        ),
      );
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
