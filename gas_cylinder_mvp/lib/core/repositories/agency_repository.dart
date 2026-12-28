import '../errors/app_exception.dart';
import '../models/models.dart';
import '../storage/app_database_state.dart';
import '../storage/local_database.dart';
import '../storage/stock_calculator.dart';

/// Input line for Give / Take / Exchange / Supplier operations.
class QtyLineInput {
  const QtyLineInput({
    required this.cylinderTypeId,
    required this.quantity,
    this.unitPricePaise,
    this.notes,
  });

  final String cylinderTypeId;
  final int quantity;
  final int? unitPricePaise;
  final String? notes;
}

/// Abstract repository interface — swap [LocalAgencyRepository] with a
/// Dio-backed [RemoteAgencyRepository] in `di.dart` when the PHP API is ready.
abstract class AgencyRepository {
  AppDatabaseState get snapshot;

  // Master data
  List<AppUser> getUsers();
  Future<Party> saveParty({String? id, required String name, required String phone, String address, bool isActive, String? notes});
  Future<void> deleteParty(String id);
  Future<Supplier> saveSupplier({String? id, required String name, required String phone, String contactPerson, String address, bool isActive, String? notes});
  Future<CylinderType> saveCylinderType({String? id, required String name, required double sizeKg, required int defaultPurchasePaise, required int defaultRefillPaise, required int defaultSalePaise, bool isActive, String? notes});
  Future<void> deleteCylinderType(String id);
  Future<void> updateSettings(AgencySettings settings);
  Future<void> resetDemoData();

  // Stock management (Admin)
  Future<void> setAgencyStock({required String cylinderTypeId, required int targetFilled, required int targetEmpty, required String userId, String? notes});

  // Party transactions
  Future<CylinderTransaction> postGive({required String partyId, required List<QtyLineInput> lines, required String userId, DateTime? businessDate, String? notes});
  Future<CylinderTransaction> postTake({required String partyId, required List<QtyLineInput> lines, required String userId, DateTime? businessDate, String? notes});
  Future<CylinderTransaction> postExchange({required String partyId, required List<QtyLineInput> emptyReceived, required List<QtyLineInput> filledGiven, required String userId, String? notes});
  Future<CylinderTransaction> reverseTransaction({required String transactionId, required String reason, required String userId});

  // Supplier workflow
  Future<SupplierRequest> createSupplierRequest({required String supplierId, required SupplierRequestPurpose purpose, required List<QtyLineInput> lines, DateTime? expectedDate, String? notes});
  Future<CylinderTransaction> dispatchEmptiesToSupplier({required String supplierId, String? requestId, required List<QtyLineInput> lines, required String userId, String? notes});
  Future<CylinderTransaction> receiveFromSupplier({required String supplierId, String? requestId, required SupplierRequestPurpose purpose, required List<QtyLineInput> lines, required String userId, String? notes});
  Future<SupplierRequest> closeRequestRemainder({required String requestId, required String reason});

  // Finance
  Future<Payment> recordPayment({required PaymentDirection direction, required String counterpartyId, required int amountPaise, required PaymentMethod method, String? externalRef, String? notes});

  // Non-tax Bill
  Future<Bill> issueBill({required String partyId, required List<String> saleIds, String? customerNotes, String? internalNotes});
}

class LocalAgencyRepository implements AgencyRepository {
  LocalAgencyRepository(this._db);

  final LocalDatabase _db;

  @override
  AppDatabaseState get snapshot => _db.state;

  @override
  List<AppUser> getUsers() => List.unmodifiable(_db.state.users);

  @override
  Future<Party> saveParty({
    String? id,
    required String name,
    required String phone,
    String address = '',
    bool isActive = true,
    String? notes,
  }) => _db.runAtomic((draft) {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('VALIDATION', 'Party name is required.');
    }
    if (trimmedPhone.isEmpty) {
      throw const AppException('VALIDATION', 'Phone number is required.');
    }
    if (id != null) {
      final idx = draft.parties.indexWhere((p) => p.id == id);
      if (idx == -1) throw const AppException('NOT_FOUND', 'Party not found.');
      final updated = draft.parties[idx].copyWith(
        name: trimmedName,
        phone: trimmedPhone,
        address: address.trim(),
        isActive: isActive,
        notes: _cleanNotes(notes),
      );
      draft.parties[idx] = updated;
      return updated;
    }
    final party = Party(
      id: 'pty-${DateTime.now().microsecondsSinceEpoch}',
      referenceId: draft.nextRef('PTY'),
      name: trimmedName,
      phone: trimmedPhone,
      address: address.trim(),
      isActive: isActive,
      notes: _cleanNotes(notes),
      createdAt: DateTime.now(),
    );
    draft.parties.add(party);
    return party;
  });

  @override
  Future<void> deleteParty(String id) => _db.runAtomic((draft) {
    final idx = draft.parties.indexWhere((p) => p.id == id);
    if (idx == -1) throw const AppException('NOT_FOUND', 'Party not found.');
    final custody = StockCalculator.partyCustodyByType(draft.movements, id);
    if (custody.isNotEmpty) {
      throw const AppException(
        'HAS_CYLINDERS',
        'Cannot delete a party that still holds pending cylinders.',
      );
    }
    draft.parties.removeAt(idx);
  });

  @override
  Future<Supplier> saveSupplier({
    String? id,
    required String name,
    required String phone,
    String contactPerson = '',
    String address = '',
    bool isActive = true,
    String? notes,
  }) => _db.runAtomic((draft) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('VALIDATION', 'Supplier name is required.');
    }
    if (id != null) {
      final idx = draft.suppliers.indexWhere((s) => s.id == id);
      if (idx == -1) throw const AppException('NOT_FOUND', 'Supplier not found.');
      final updated = draft.suppliers[idx].copyWith(
        name: trimmedName,
        phone: phone.trim(),
        contactPerson: contactPerson.trim(),
        address: address.trim(),
        isActive: isActive,
        notes: _cleanNotes(notes),
      );
      draft.suppliers[idx] = updated;
      return updated;
    }
    final supplier = Supplier(
      id: 'sup-${DateTime.now().microsecondsSinceEpoch}',
      referenceId: draft.nextRef('SUP'),
      name: trimmedName,
      phone: phone.trim(),
      contactPerson: contactPerson.trim(),
      address: address.trim(),
      isActive: isActive,
      notes: _cleanNotes(notes),
      createdAt: DateTime.now(),
    );
    draft.suppliers.add(supplier);
    return supplier;
  });

  @override
  Future<CylinderType> saveCylinderType({
    String? id,
    required String name,
    required double sizeKg,
    required int defaultPurchasePaise,
    required int defaultRefillPaise,
    required int defaultSalePaise,
    bool isActive = true,
    String? notes,
  }) => _db.runAtomic((draft) {
    if (name.trim().isEmpty) {
      throw const AppException('VALIDATION', 'Cylinder name is required.');
    }
    if (sizeKg <= 0) {
      throw const AppException('VALIDATION', 'KG size must be greater than zero.');
    }
    if (id != null) {
      final idx = draft.cylinderTypes.indexWhere((c) => c.id == id);
      if (idx == -1) {
        throw const AppException('NOT_FOUND', 'Cylinder type not found.');
      }
      final updated = draft.cylinderTypes[idx].copyWith(
        name: name.trim(),
        sizeKg: sizeKg,
        defaultPurchasePaise: defaultPurchasePaise,
        defaultRefillPaise: defaultRefillPaise,
        defaultSalePaise: defaultSalePaise,
        isActive: isActive,
        notes: _cleanNotes(notes),
      );
      draft.cylinderTypes[idx] = updated;
      return updated;
    }
    final cyl = CylinderType(
      id: 'cyl-${DateTime.now().microsecondsSinceEpoch}',
      referenceId: draft.nextRef('CYL'),
      name: name.trim(),
      sizeKg: sizeKg,
      defaultPurchasePaise: defaultPurchasePaise,
      defaultRefillPaise: defaultRefillPaise,
      defaultSalePaise: defaultSalePaise,
      isActive: isActive,
      notes: _cleanNotes(notes),
    );
    draft.cylinderTypes.add(cyl);
    return cyl;
  });

  @override
  Future<void> deleteCylinderType(String id) => _db.runAtomic((draft) {
    final idx = draft.cylinderTypes.indexWhere((c) => c.id == id);
    if (idx == -1) {
      throw const AppException('NOT_FOUND', 'Cylinder type not found.');
    }
    final summary = StockCalculator.summaryForType(draft.movements, id);
    if (summary.withParties > 0) {
      throw const AppException(
        'HAS_PARTY_STOCK',
        'Cannot delete a cylinder type that is still pending with parties.',
      );
    }
    draft.cylinderTypes.removeAt(idx);
  });

  @override
  Future<void> updateSettings(AgencySettings settings) => _db.runAtomic((draft) {
    draft.settings = settings;
  });

  @override
  Future<void> resetDemoData() => _db.resetDemoData();

  @override
  Future<void> setAgencyStock({
    required String cylinderTypeId,
    required int targetFilled,
    required int targetEmpty,
    required String userId,
    String? notes,
  }) => _db.runAtomic((draft) {
    _requireCylinderType(draft, cylinderTypeId);
    if (targetFilled < 0 || targetEmpty < 0) {
      throw const AppException(
        'VALIDATION',
        'Stock counts cannot be negative.',
      );
    }
    final current = StockCalculator.summaryForType(
      draft.movements,
      cylinderTypeId,
    );
    final filledDiff = targetFilled - current.agencyFilled;
    final emptyDiff = targetEmpty - current.agencyEmpty;
    if (filledDiff == 0 && emptyDiff == 0) return;

    final now = DateTime.now();
    final txnId = 'txn-adj-${now.microsecondsSinceEpoch}';
    if (filledDiff != 0) {
      draft.movements.add(
        StockMovement(
          id: 'mov-adj-f-${now.microsecondsSinceEpoch}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cylinderTypeId,
          quantity: filledDiff.abs(),
          fromBucket: filledDiff > 0
              ? StockBucket.external
              : StockBucket.agencyFilled,
          toBucket: filledDiff > 0
              ? StockBucket.agencyFilled
              : StockBucket.external,
          occurredAt: now,
          notes: _cleanNotes(notes) ?? 'Manual filled stock update',
        ),
      );
    }
    if (emptyDiff != 0) {
      draft.movements.add(
        StockMovement(
          id: 'mov-adj-e-${now.microsecondsSinceEpoch}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cylinderTypeId,
          quantity: emptyDiff.abs(),
          fromBucket: emptyDiff > 0
              ? StockBucket.external
              : StockBucket.agencyEmpty,
          toBucket: emptyDiff > 0
              ? StockBucket.agencyEmpty
              : StockBucket.external,
          occurredAt: now,
          notes: _cleanNotes(notes) ?? 'Manual empty stock update',
        ),
      );
    }
  });

  @override
  Future<CylinderTransaction> postGive({
    required String partyId,
    required List<QtyLineInput> lines,
    required String userId,
    DateTime? businessDate,
    String? notes,
  }) => _db.runAtomic((draft) {
    _requireActiveParty(draft, partyId);
    final aggregated = _aggregateLines(lines);
    if (aggregated.isEmpty) {
      throw const AppException('VALIDATION', 'Add at least one cylinder.');
    }
    final now = DateTime.now();
    final effectiveDate = businessDate ?? now;
    final txnId = 'txn-${now.microsecondsSinceEpoch}';
    final txnItems = <CylinderTransactionItem>[];
    int totalPaise = 0;

    for (final entry in aggregated.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      if (!cyl.isActive) {
        throw AppException('INACTIVE_TYPE', '${cyl.name} is inactive.');
      }
      final stock = StockCalculator.summaryForType(draft.movements, cyl.id);
      if (entry.value > stock.agencyFilled) {
        throw AppException(
          'INSUFFICIENT_FILLED_STOCK',
          'Only ${stock.agencyFilled} filled ${cyl.name} cylinders are available.',
        );
      }
      final inputLine = lines.where((l) => l.cylinderTypeId == cyl.id).firstOrNull;
      final unitPrice = inputLine?.unitPricePaise ?? cyl.defaultSalePaise;
      final lineAmount = entry.value * unitPrice;
      totalPaise += lineAmount;
      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: ItemDirection.outFilled,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: unitPrice,
          lineAmountPaise: lineAmount,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: StockBucket.agencyFilled,
          toBucket: StockBucket.partyCustody,
          partyId: partyId,
          occurredAt: effectiveDate,
          notes: _cleanNotes(notes),
        ),
      );
    }

    final txn = CylinderTransaction(
      id: txnId,
      referenceId: draft.nextRef('TXN'),
      type: TransactionType.give,
      partyId: partyId,
      businessDate: effectiveDate,
      items: txnItems,
      totalAmountPaise: totalPaise,
      createdByUserId: userId,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.transactions.insert(0, txn);

    draft.financialRecords.insert(
      0,
      FinancialRecord(
        id: 'sal-${now.microsecondsSinceEpoch}',
        referenceId: draft.nextRef('SAL'),
        type: AllocationTargetType.sale,
        transactionId: txnId,
        counterpartyId: partyId,
        businessDate: effectiveDate,
        totalAmountPaise: totalPaise,
        notes: _cleanNotes(notes),
        createdAt: now,
      ),
    );
    return txn;
  });

  @override
  Future<CylinderTransaction> postTake({
    required String partyId,
    required List<QtyLineInput> lines,
    required String userId,
    DateTime? businessDate,
    String? notes,
  }) => _db.runAtomic((draft) {
    _requireParty(draft, partyId);
    final aggregated = _aggregateLines(lines);
    if (aggregated.isEmpty) {
      throw const AppException('VALIDATION', 'Add at least one cylinder to return.');
    }
    final custody = StockCalculator.partyCustodyByType(draft.movements, partyId);
    final now = DateTime.now();
    final effectiveDate = businessDate ?? now;
    final txnId = 'txn-${now.microsecondsSinceEpoch}';
    final txnItems = <CylinderTransactionItem>[];

    for (final entry in aggregated.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      final held = custody[cyl.id] ?? 0;
      if (entry.value > held) {
        throw AppException(
          'EXCESS_RETURN',
          'This party only has $held ${cyl.name} cylinder(s) left to return.',
        );
      }
      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: ItemDirection.inEmpty,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: 0,
          lineAmountPaise: 0,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: StockBucket.partyCustody,
          toBucket: StockBucket.agencyEmpty,
          partyId: partyId,
          occurredAt: effectiveDate,
          notes: _cleanNotes(notes),
        ),
      );
    }

    final txn = CylinderTransaction(
      id: txnId,
      referenceId: draft.nextRef('TXN'),
      type: TransactionType.take,
      partyId: partyId,
      businessDate: effectiveDate,
      items: txnItems,
      totalAmountPaise: 0,
      createdByUserId: userId,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.transactions.insert(0, txn);
    return txn;
  });

  @override
  Future<CylinderTransaction> postExchange({
    required String partyId,
    required List<QtyLineInput> emptyReceived,
    required List<QtyLineInput> filledGiven,
    required String userId,
    String? notes,
  }) => _db.runAtomic((draft) {
    _requireActiveParty(draft, partyId);
    final aggIn = _aggregateLines(emptyReceived);
    final aggOut = _aggregateLines(filledGiven);
    if (aggIn.isEmpty || aggOut.isEmpty) {
      throw const AppException(
        'INVALID_EXCHANGE',
        'Exchange requires at least 1 empty received and 1 filled given. Use Give or Take otherwise.',
      );
    }
    final custody = StockCalculator.partyCustodyByType(draft.movements, partyId);
    final now = DateTime.now();
    final txnId = 'txn-${now.microsecondsSinceEpoch}';
    final txnItems = <CylinderTransactionItem>[];
    int totalPaise = 0;

    // Validate & post empty received first
    for (final entry in aggIn.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      final held = custody[cyl.id] ?? 0;
      if (entry.value > held) {
        throw AppException(
          'EXCESS_RETURN',
          'This party only has $held ${cyl.name} cylinder(s) left to return.',
        );
      }
      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: ItemDirection.inEmpty,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: 0,
          lineAmountPaise: 0,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: StockBucket.partyCustody,
          toBucket: StockBucket.agencyEmpty,
          partyId: partyId,
          occurredAt: now,
          notes: _cleanNotes(notes),
        ),
      );
    }

    // Validate & post filled given
    for (final entry in aggOut.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      if (!cyl.isActive) {
        throw AppException('INACTIVE_TYPE', '${cyl.name} is inactive.');
      }
      final stock = StockCalculator.summaryForType(draft.movements, cyl.id);
      if (entry.value > stock.agencyFilled) {
        throw AppException(
          'INSUFFICIENT_FILLED_STOCK',
          'Only ${stock.agencyFilled} filled ${cyl.name} cylinders are available.',
        );
      }
      final unitPrice = cyl.defaultSalePaise;
      final lineAmount = entry.value * unitPrice;
      totalPaise += lineAmount;
      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: ItemDirection.outFilled,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: unitPrice,
          lineAmountPaise: lineAmount,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: StockBucket.agencyFilled,
          toBucket: StockBucket.partyCustody,
          partyId: partyId,
          occurredAt: now,
          notes: _cleanNotes(notes),
        ),
      );
    }

    final txn = CylinderTransaction(
      id: txnId,
      referenceId: draft.nextRef('TXN'),
      type: TransactionType.exchange,
      partyId: partyId,
      businessDate: now,
      items: txnItems,
      totalAmountPaise: totalPaise,
      createdByUserId: userId,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.transactions.insert(0, txn);

    draft.financialRecords.insert(
      0,
      FinancialRecord(
        id: 'sal-${now.microsecondsSinceEpoch}',
        referenceId: draft.nextRef('SAL'),
        type: AllocationTargetType.sale,
        transactionId: txnId,
        counterpartyId: partyId,
        businessDate: now,
        totalAmountPaise: totalPaise,
        notes: _cleanNotes(notes),
        createdAt: now,
      ),
    );
    return txn;
  });

  @override
  Future<CylinderTransaction> reverseTransaction({
    required String transactionId,
    required String reason,
    required String userId,
  }) => _db.runAtomic((draft) {
    if (reason.trim().isEmpty) {
      throw const AppException('VALIDATION', 'A reversal reason is required.');
    }
    final original = draft.transactions.where((t) => t.id == transactionId).firstOrNull;
    if (original == null) {
      throw const AppException('NOT_FOUND', 'Transaction not found.');
    }
    if (original.type == TransactionType.opening || original.type == TransactionType.reversal) {
      throw const AppException('CANNOT_REVERSE', 'This transaction type cannot be reversed.');
    }
    final alreadyReversed = draft.transactions.any((t) => t.reversesTransactionId == transactionId);
    if (alreadyReversed) {
      throw const AppException('ALREADY_REVERSED', 'This transaction has already been reversed.');
    }

    // Check if linked sale/purchase has allocated payments or bills
    final linkedRecord = draft.financialRecords
        .where((r) => r.transactionId == transactionId && r.status == FinancialStatus.posted)
        .firstOrNull;
    if (linkedRecord != null) {
      final paid = StockCalculator.allocatedForRecord(draft.payments, linkedRecord.id);
      if (paid > 0) {
        throw const AppException(
          'HAS_PAYMENT',
          'Cannot reverse a transaction that already has allocated payments.',
        );
      }
      final billed = draft.bills.any((b) => b.saleIds.contains(linkedRecord.id));
      if (billed) {
        throw const AppException(
          'ALREADY_BILLED',
          'Cannot reverse a sale that is already included in an issued bill.',
        );
      }
    }

    // Reverse movements and verify no negative balances
    final now = DateTime.now();
    final revId = 'txn-rev-${now.microsecondsSinceEpoch}';
    final origMovements = draft.movements.where((m) => m.transactionId == transactionId).toList();
    final revMovements = <StockMovement>[];
    for (final m in origMovements) {
      revMovements.add(
        StockMovement(
          id: 'mov-rev-${now.microsecondsSinceEpoch}-${revMovements.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: revId,
          cylinderTypeId: m.cylinderTypeId,
          quantity: m.quantity,
          fromBucket: m.toBucket,
          toBucket: m.fromBucket,
          partyId: m.partyId,
          supplierId: m.supplierId,
          occurredAt: now,
          notes: 'Reversal of ${original.referenceId}: ${reason.trim()}',
        ),
      );
    }
    draft.movements.addAll(revMovements);

    // Ensure non-negative stock after reversal
    for (final m in origMovements) {
      final summary = StockCalculator.summaryForType(draft.movements, m.cylinderTypeId);
      if (summary.agencyFilled < 0 ||
          summary.agencyEmpty < 0 ||
          summary.withSuppliers < 0 ||
          summary.withParties < 0) {
        throw const AppException(
          'NEGATIVE_STOCK_ON_REVERSAL',
          'Reversing this transaction would create negative stock or custody.',
        );
      }
    }

    if (linkedRecord != null) {
      final idx = draft.financialRecords.indexWhere((r) => r.id == linkedRecord.id);
      draft.financialRecords[idx] = linkedRecord.copyWith(status: FinancialStatus.reversed);
    }

    final revTxn = CylinderTransaction(
      id: revId,
      referenceId: draft.nextRef('TXN'),
      type: TransactionType.reversal,
      partyId: original.partyId,
      supplierId: original.supplierId,
      reversesTransactionId: original.id,
      reason: reason.trim(),
      businessDate: now,
      items: original.items,
      totalAmountPaise: original.totalAmountPaise,
      createdByUserId: userId,
      notes: 'Reverses ${original.referenceId}',
      createdAt: now,
    );
    draft.transactions.insert(0, revTxn);
    return revTxn;
  });

  @override
  Future<SupplierRequest> createSupplierRequest({
    required String supplierId,
    required SupplierRequestPurpose purpose,
    required List<QtyLineInput> lines,
    DateTime? expectedDate,
    String? notes,
  }) => _db.runAtomic((draft) {
    final supplier = draft.suppliers.where((s) => s.id == supplierId).firstOrNull;
    if (supplier == null || !supplier.isActive) {
      throw const AppException('INVALID_SUPPLIER', 'Please select an active supplier.');
    }
    final agg = _aggregateLines(lines);
    if (agg.isEmpty) {
      throw const AppException('VALIDATION', 'Add at least one cylinder type.');
    }
    final now = DateTime.now();
    final items = <SupplierRequestItem>[];
    for (final entry in agg.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      final rate = purpose == SupplierRequestPurpose.newPurchase
          ? cyl.defaultPurchasePaise
          : cyl.defaultRefillPaise;
      items.add(
        SupplierRequestItem(
          id: 'rqi-${now.microsecondsSinceEpoch}-${items.length}',
          referenceId: draft.nextRef('RQI'),
          cylinderTypeId: cyl.id,
          requestedQty: entry.value,
          expectedRatePaise: rate,
        ),
      );
    }
    final req = SupplierRequest(
      id: 'req-${now.microsecondsSinceEpoch}',
      referenceId: draft.nextRef('REQ'),
      supplierId: supplierId,
      purpose: purpose,
      status: SupplierRequestStatus.pending,
      businessDate: now,
      expectedDate: expectedDate,
      items: items,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.supplierRequests.insert(0, req);
    return req;
  });

  @override
  Future<CylinderTransaction> dispatchEmptiesToSupplier({
    required String supplierId,
    String? requestId,
    required List<QtyLineInput> lines,
    required String userId,
    String? notes,
  }) => _db.runAtomic((draft) {
    final supplier = draft.suppliers.where((s) => s.id == supplierId).firstOrNull;
    if (supplier == null || !supplier.isActive) {
      throw const AppException('INVALID_SUPPLIER', 'Please select an active supplier.');
    }
    final agg = _aggregateLines(lines);
    if (agg.isEmpty) {
      throw const AppException('VALIDATION', 'Add at least one empty cylinder to send.');
    }
    final now = DateTime.now();
    final txnId = 'txn-${now.microsecondsSinceEpoch}';
    final txnItems = <CylinderTransactionItem>[];

    for (final entry in agg.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      final stock = StockCalculator.summaryForType(draft.movements, cyl.id);
      if (entry.value > stock.agencyEmpty) {
        throw AppException(
          'INSUFFICIENT_EMPTY_STOCK',
          'Only ${stock.agencyEmpty} empty ${cyl.name} cylinders are available to send.',
        );
      }
      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: ItemDirection.outEmpty,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: 0,
          lineAmountPaise: 0,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: StockBucket.agencyEmpty,
          toBucket: StockBucket.supplierCustody,
          supplierId: supplierId,
          occurredAt: now,
          notes: _cleanNotes(notes),
        ),
      );
    }

    if (requestId != null) {
      final rIdx = draft.supplierRequests.indexWhere((r) => r.id == requestId);
      if (rIdx != -1) {
        final req = draft.supplierRequests[rIdx];
        final updatedItems = req.items.map((item) {
          final add = agg[item.cylinderTypeId] ?? 0;
          return add > 0 ? item.copyWith(dispatchedQty: item.dispatchedQty + add) : item;
        }).toList();
        draft.supplierRequests[rIdx] = req.copyWith(items: updatedItems);
      }
    }

    final txn = CylinderTransaction(
      id: txnId,
      referenceId: draft.nextRef('TXN'),
      type: TransactionType.supplierDispatch,
      supplierId: supplierId,
      supplierRequestId: requestId,
      businessDate: now,
      items: txnItems,
      totalAmountPaise: 0,
      createdByUserId: userId,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.transactions.insert(0, txn);
    return txn;
  });

  @override
  Future<CylinderTransaction> receiveFromSupplier({
    required String supplierId,
    String? requestId,
    required SupplierRequestPurpose purpose,
    required List<QtyLineInput> lines,
    required String userId,
    String? notes,
  }) => _db.runAtomic((draft) {
    final supplier = draft.suppliers.where((s) => s.id == supplierId).firstOrNull;
    if (supplier == null) {
      throw const AppException('INVALID_SUPPLIER', 'Supplier not found.');
    }
    final agg = _aggregateLines(lines);
    if (agg.isEmpty) {
      throw const AppException('VALIDATION', 'Add at least one cylinder to receive.');
    }

    SupplierRequest? req;
    int reqIdx = -1;
    if (requestId != null) {
      reqIdx = draft.supplierRequests.indexWhere((r) => r.id == requestId);
      if (reqIdx == -1) {
        throw const AppException('NOT_FOUND', 'Supplier request not found.');
      }
      req = draft.supplierRequests[reqIdx];
      if (req.status == SupplierRequestStatus.completed ||
          req.status == SupplierRequestStatus.cancelled ||
          req.status == SupplierRequestStatus.closedPartial) {
        throw const AppException('REQUEST_CLOSED', 'This supplier request is already closed.');
      }
    }

    final custody = StockCalculator.supplierCustodyByType(draft.movements, supplierId);
    final now = DateTime.now();
    final txnId = 'txn-${now.microsecondsSinceEpoch}';
    final txnItems = <CylinderTransactionItem>[];
    int totalPaise = 0;

    for (final entry in agg.entries) {
      final cyl = _requireCylinderType(draft, entry.key);
      if (purpose == SupplierRequestPurpose.refill) {
        final held = custody[cyl.id] ?? 0;
        if (entry.value > held) {
          throw AppException(
            'EXCESS_REFILL_RECEIPT',
            'Supplier only holds $held ${cyl.name} empty cylinder(s) for refill.',
          );
        }
      }
      if (req != null) {
        final rItem = req.items.where((i) => i.cylinderTypeId == cyl.id).firstOrNull;
        if (rItem == null) {
          throw AppException('VALIDATION', '${cyl.name} is not in this request.');
        }
        if (entry.value > rItem.pendingQty) {
          throw AppException(
            'EXCEEDS_PENDING',
            'Only ${rItem.pendingQty} ${cyl.name} cylinder(s) are pending on this request.',
          );
        }
      }
      final inputLine = lines.firstWhere((l) => l.cylinderTypeId == cyl.id);
      final defaultRate = purpose == SupplierRequestPurpose.newPurchase
          ? cyl.defaultPurchasePaise
          : cyl.defaultRefillPaise;
      final unitPrice = inputLine.unitPricePaise ?? defaultRate;
      final lineAmount = entry.value * unitPrice;
      totalPaise += lineAmount;

      txnItems.add(
        CylinderTransactionItem(
          id: 'txi-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('TXI'),
          direction: purpose == SupplierRequestPurpose.newPurchase
              ? ItemDirection.inNewFilled
              : ItemDirection.inRefilled,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          unitPricePaise: unitPrice,
          lineAmountPaise: lineAmount,
        ),
      );
      draft.movements.add(
        StockMovement(
          id: 'mov-${now.microsecondsSinceEpoch}-${txnItems.length}',
          referenceId: draft.nextRef('MOV'),
          transactionId: txnId,
          cylinderTypeId: cyl.id,
          quantity: entry.value,
          fromBucket: purpose == SupplierRequestPurpose.newPurchase
              ? StockBucket.external
              : StockBucket.supplierCustody,
          toBucket: StockBucket.agencyFilled,
          supplierId: supplierId,
          occurredAt: now,
          notes: _cleanNotes(notes),
        ),
      );
    }

    if (req != null && reqIdx != -1) {
      final updatedItems = req.items.map((item) {
        final add = agg[item.cylinderTypeId] ?? 0;
        return add > 0 ? item.copyWith(receivedQty: item.receivedQty + add) : item;
      }).toList();
      final allDone = updatedItems.every((i) => i.pendingQty == 0);
      draft.supplierRequests[reqIdx] = req.copyWith(
        items: updatedItems,
        status: allDone
            ? SupplierRequestStatus.completed
            : SupplierRequestStatus.partiallyReceived,
      );
    }

    final txn = CylinderTransaction(
      id: txnId,
      referenceId: draft.nextRef('TXN'),
      type: purpose == SupplierRequestPurpose.newPurchase
          ? TransactionType.supplierReceiveNew
          : TransactionType.supplierReceiveRefill,
      supplierId: supplierId,
      supplierRequestId: requestId,
      businessDate: now,
      items: txnItems,
      totalAmountPaise: totalPaise,
      createdByUserId: userId,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.transactions.insert(0, txn);

    draft.financialRecords.insert(
      0,
      FinancialRecord(
        id: 'pur-${now.microsecondsSinceEpoch}',
        referenceId: draft.nextRef('PUR'),
        type: AllocationTargetType.purchase,
        transactionId: txnId,
        counterpartyId: supplierId,
        purpose: purpose,
        businessDate: now,
        totalAmountPaise: totalPaise,
        notes: _cleanNotes(notes),
        createdAt: now,
      ),
    );
    return txn;
  });

  @override
  Future<SupplierRequest> closeRequestRemainder({
    required String requestId,
    required String reason,
  }) => _db.runAtomic((draft) {
    if (reason.trim().isEmpty) {
      throw const AppException('VALIDATION', 'Please provide a reason to close.');
    }
    final idx = draft.supplierRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) throw const AppException('NOT_FOUND', 'Request not found.');
    final req = draft.supplierRequests[idx];
    final updatedItems = req.items
        .map((i) => i.copyWith(closedQty: i.closedQty + i.pendingQty))
        .toList();
    final hasReceived = updatedItems.any((i) => i.receivedQty > 0);
    final updated = req.copyWith(
      items: updatedItems,
      status: hasReceived
          ? SupplierRequestStatus.closedPartial
          : SupplierRequestStatus.cancelled,
      closeReason: reason.trim(),
    );
    draft.supplierRequests[idx] = updated;
    return updated;
  });

  @override
  Future<Payment> recordPayment({
    required PaymentDirection direction,
    required String counterpartyId,
    required int amountPaise,
    required PaymentMethod method,
    String? externalRef,
    String? notes,
  }) => _db.runAtomic((draft) {
    if (amountPaise <= 0) {
      throw const AppException('VALIDATION', 'Payment amount must be greater than zero.');
    }
    final targetType = direction == PaymentDirection.received
        ? AllocationTargetType.sale
        : AllocationTargetType.purchase;

    final openRecords = draft.financialRecords
        .where(
          (r) =>
              r.type == targetType &&
              r.counterpartyId == counterpartyId &&
              r.status == FinancialStatus.posted,
        )
        .toList()
      ..sort((a, b) => a.businessDate.compareTo(b.businessDate));

    final totalDue = openRecords.fold<int>(
      0,
      (sum, r) => sum + StockCalculator.outstandingForRecord(r, draft.payments),
    );
    if (amountPaise > totalDue) {
      throw const AppException(
        'OVERPAYMENT',
        'This payment is more than the amount due.',
      );
    }

    int remaining = amountPaise;
    final allocations = <PaymentAllocation>[];
    for (final rec in openRecords) {
      if (remaining <= 0) break;
      final due = StockCalculator.outstandingForRecord(rec, draft.payments);
      if (due <= 0) continue;
      final alloc = remaining >= due ? due : remaining;
      allocations.add(
        PaymentAllocation(
          targetType: targetType,
          targetId: rec.id,
          allocatedPaise: alloc,
        ),
      );
      remaining -= alloc;
    }

    final now = DateTime.now();
    final payment = Payment(
      id: 'pay-${now.microsecondsSinceEpoch}',
      referenceId: draft.nextRef('PAY'),
      direction: direction,
      counterpartyId: counterpartyId,
      method: method,
      externalRef: _cleanNotes(externalRef),
      businessDate: now,
      amountPaise: amountPaise,
      allocations: allocations,
      notes: _cleanNotes(notes),
      createdAt: now,
    );
    draft.payments.insert(0, payment);
    return payment;
  });

  @override
  Future<Bill> issueBill({
    required String partyId,
    required List<String> saleIds,
    String? customerNotes,
    String? internalNotes,
  }) => _db.runAtomic((draft) {
    final party = _requireParty(draft, partyId);
    if (saleIds.isEmpty) {
      throw const AppException('VALIDATION', 'Select at least one sale to bill.');
    }
    final alreadyBilledIds = draft.bills.expand((b) => b.saleIds).toSet();
    final lines = <BillLineSnapshot>[];
    int totalPaise = 0;

    for (final saleId in saleIds) {
      if (alreadyBilledIds.contains(saleId)) {
        throw const AppException(
          'ALREADY_BILLED',
          'One of the selected sales is already included in an issued bill.',
        );
      }
      final sale = draft.financialRecords
          .where((r) => r.id == saleId && r.type == AllocationTargetType.sale)
          .firstOrNull;
      if (sale == null || sale.counterpartyId != partyId || sale.status != FinancialStatus.posted) {
        throw const AppException('INVALID_SALE', 'Selected sale is not eligible for billing.');
      }
      final txn = draft.transactions.where((t) => t.id == sale.transactionId).firstOrNull;
      if (txn != null) {
        for (final item in txn.items) {
          if (item.direction != ItemDirection.outFilled) continue;
          final cyl = draft.cylinderTypes.where((c) => c.id == item.cylinderTypeId).firstOrNull;
          lines.add(
            BillLineSnapshot(
              saleReferenceId: sale.referenceId,
              businessDate: sale.businessDate,
              cylinderName: cyl?.name ?? 'Cylinder',
              quantity: item.quantity,
              unitPricePaise: item.unitPricePaise,
              lineAmountPaise: item.lineAmountPaise,
            ),
          );
          totalPaise += item.lineAmountPaise;
        }
      }
    }

    final now = DateTime.now();
    final bill = Bill(
      id: 'inv-${now.microsecondsSinceEpoch}',
      referenceId: draft.nextRef('INV'),
      partyId: partyId,
      issueDate: now,
      agencyNameSnapshot: draft.settings.agencyName,
      agencyAddressSnapshot: draft.settings.address,
      agencyPhoneSnapshot: draft.settings.phone,
      partyNameSnapshot: party.name,
      partyRefSnapshot: party.referenceId,
      partyPhoneSnapshot: party.phone,
      partyAddressSnapshot: party.address,
      lines: lines,
      saleIds: List.of(saleIds),
      totalAmountPaise: totalPaise,
      customerNotes: _cleanNotes(customerNotes),
      internalNotes: _cleanNotes(internalNotes),
    );
    draft.bills.insert(0, bill);
    return bill;
  });

  // Helpers
  Map<String, int> _aggregateLines(List<QtyLineInput> lines) {
    final map = <String, int>{};
    for (final l in lines) {
      if (l.quantity <= 0) {
        throw const AppException('VALIDATION', 'Quantity must be a positive whole number.');
      }
      map[l.cylinderTypeId] = (map[l.cylinderTypeId] ?? 0) + l.quantity;
    }
    return map;
  }

  Party _requireParty(AppDatabaseState draft, String id) {
    final p = draft.parties.where((e) => e.id == id).firstOrNull;
    if (p == null) throw const AppException('NOT_FOUND', 'Party not found.');
    return p;
  }

  Party _requireActiveParty(AppDatabaseState draft, String id) {
    final p = _requireParty(draft, id);
    if (!p.isActive) {
      throw const AppException('INACTIVE_PARTY', 'This party is inactive.');
    }
    return p;
  }

  CylinderType _requireCylinderType(AppDatabaseState draft, String id) {
    final c = draft.cylinderTypes.where((e) => e.id == id).firstOrNull;
    if (c == null) throw const AppException('NOT_FOUND', 'Cylinder type not found.');
    return c;
  }

  String? _cleanNotes(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
