import '../models/models.dart';
import 'app_database_state.dart';

class DemoDataSeeder {
  DemoDataSeeder._();

  static AppDatabaseState createInitialState() {
    final now = DateTime(2026, 12, 28, 9, 0);
    final yesterday = now.subtract(const Duration(days: 1));
    final threeDaysAgo = now.subtract(const Duration(days: 3));
    final fiveDaysAgo = now.subtract(const Duration(days: 5));

    final state = AppDatabaseState(
      schemaVersion: 1,
      sequences: {},
      settings: const AgencySettings(
        agencyName: 'Shree Ganesh Gas Agency',
        address: 'Plot 14, Station Road, Industrial Area, Ahmedabad',
        phone: '+91 98765 43210',
        billFooter: 'Demo MVP non-tax billing document. Thank you!',
        notes: 'Single-location demo configuration.',
      ),
      users: [],
      cylinderTypes: [],
      parties: [],
      suppliers: [],
      supplierRequests: [],
      transactions: [],
      movements: [],
      financialRecords: [],
      payments: [],
      bills: [],
    );

    // Users
    final adminRef = state.nextRef('USR');
    final entryRef = state.nextRef('USR');
    state.users.addAll([
      AppUser(
        id: 'usr-admin',
        referenceId: adminRef,
        displayName: 'Rajesh Patel',
        username: 'admin',
        role: UserRole.admin,
        notes: 'Demo agency owner / administrator.',
      ),
      AppUser(
        id: 'usr-entry',
        referenceId: entryRef,
        displayName: 'Suresh Kumar',
        username: 'operator',
        role: UserRole.dataEntry,
        notes: 'Daily counter data entry operator.',
      ),
    ]);

    // Cylinder types
    final c5 = CylinderType(
      id: 'cyl-5',
      referenceId: state.nextRef('CYL'),
      name: '5 KG Compact',
      sizeKg: 5,
      defaultPurchasePaise: 90000,
      defaultRefillPaise: 42000,
      defaultSalePaise: 52000,
      notes: 'Small stalls and domestic backup.',
    );
    final c14 = CylinderType(
      id: 'cyl-14',
      referenceId: state.nextRef('CYL'),
      name: '14.2 KG Domestic',
      sizeKg: 14.2,
      defaultPurchasePaise: 140000,
      defaultRefillPaise: 85000,
      defaultSalePaise: 95000,
      notes: 'Standard household cylinder.',
    );
    final c19 = CylinderType(
      id: 'cyl-19',
      referenceId: state.nextRef('CYL'),
      name: '19 KG Commercial',
      sizeKg: 19,
      defaultPurchasePaise: 150000,
      defaultRefillPaise: 120000,
      defaultSalePaise: 180000,
      notes: 'Hotels, restaurants, and catering.',
    );
    final c47 = CylinderType(
      id: 'cyl-47',
      referenceId: state.nextRef('CYL'),
      name: '47.5 KG Industrial',
      sizeKg: 47.5,
      defaultPurchasePaise: 420000,
      defaultRefillPaise: 320000,
      defaultSalePaise: 390000,
      notes: 'Heavy industrial burner usage.',
    );
    state.cylinderTypes.addAll([c5, c14, c19, c47]);

    // Suppliers
    final sup1 = Supplier(
      id: 'sup-1',
      referenceId: state.nextRef('SUP'),
      name: 'Bharat Gas Plant Depot',
      phone: '+91 98250 11100',
      contactPerson: 'Mahesh Shah',
      address: 'GIDC Phase 2, Vatva',
      notes: 'Primary refill and new cylinder depot.',
      createdAt: fiveDaysAgo,
    );
    final sup2 = Supplier(
      id: 'sup-2',
      referenceId: state.nextRef('SUP'),
      name: 'Western Industrial Gases',
      phone: '+91 98250 22200',
      contactPerson: 'Kiran Desai',
      address: 'NH-8 Highway, Naroda',
      notes: 'Secondary supplier for commercial sizes.',
      createdAt: fiveDaysAgo,
    );
    state.suppliers.addAll([sup1, sup2]);

    // Parties
    final p1 = Party(
      id: 'pty-1',
      referenceId: state.nextRef('PTY'),
      name: 'Annapurna Hotel',
      phone: '+91 99001 10001',
      address: 'CG Road, Navrangpura',
      notes: 'Regular 19 KG commercial customer.',
      createdAt: fiveDaysAgo,
    );
    final p2 = Party(
      id: 'pty-2',
      referenceId: state.nextRef('PTY'),
      name: 'Royal Caterers',
      phone: '+91 99001 10002',
      address: 'SG Highway, Bodakdev',
      notes: 'Event catering — often takes multiple sizes.',
      createdAt: fiveDaysAgo,
    );
    final p3 = Party(
      id: 'pty-3',
      referenceId: state.nextRef('PTY'),
      name: 'Shanti Residency',
      phone: '+91 99001 10003',
      address: 'Satellite Cross Roads',
      notes: 'Monthly domestic supply.',
      createdAt: fiveDaysAgo,
    );
    final p4 = Party(
      id: 'pty-4',
      referenceId: state.nextRef('PTY'),
      name: 'Krishna Bakery',
      phone: '+91 99001 10004',
      address: 'Maninagar East',
      createdAt: fiveDaysAgo,
    );
    state.parties.addAll([p1, p2, p3, p4]);

    // Opening Stock Transaction
    final opnTxnId = 'txn-opn';
    final opnTxnRef = state.nextRef('TXN');
    final opnMovements = <StockMovement>[
      // Agency filled
      StockMovement(id: 'mov-1', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c5.id, quantity: 12, fromBucket: StockBucket.external, toBucket: StockBucket.agencyFilled, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-2', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c14.id, quantity: 20, fromBucket: StockBucket.external, toBucket: StockBucket.agencyFilled, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-3', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c19.id, quantity: 18, fromBucket: StockBucket.external, toBucket: StockBucket.agencyFilled, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-4', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c47.id, quantity: 6, fromBucket: StockBucket.external, toBucket: StockBucket.agencyFilled, occurredAt: fiveDaysAgo),
      // Agency empty
      StockMovement(id: 'mov-5', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c14.id, quantity: 8, fromBucket: StockBucket.external, toBucket: StockBucket.agencyEmpty, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-6', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c19.id, quantity: 10, fromBucket: StockBucket.external, toBucket: StockBucket.agencyEmpty, occurredAt: fiveDaysAgo),
      // With Supplier S1 (refill custody)
      StockMovement(id: 'mov-7', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c19.id, quantity: 4, fromBucket: StockBucket.external, toBucket: StockBucket.supplierCustody, supplierId: sup1.id, occurredAt: fiveDaysAgo),
      // With Parties (including multiple cylinder types & quantities per party)
      StockMovement(id: 'mov-8', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c19.id, quantity: 2, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p1.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-8b', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c14.id, quantity: 2, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p1.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-9', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c14.id, quantity: 3, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p3.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-10', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c5.id, quantity: 3, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p2.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-11', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c14.id, quantity: 4, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p2.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-12', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c19.id, quantity: 6, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p2.id, occurredAt: fiveDaysAgo),
      StockMovement(id: 'mov-13', referenceId: state.nextRef('MOV'), transactionId: opnTxnId, cylinderTypeId: c47.id, quantity: 2, fromBucket: StockBucket.external, toBucket: StockBucket.partyCustody, partyId: p2.id, occurredAt: fiveDaysAgo),
    ];
    state.movements.addAll(opnMovements);
    state.transactions.add(
      CylinderTransaction(
        id: opnTxnId,
        referenceId: opnTxnRef,
        type: TransactionType.opening,
        businessDate: fiveDaysAgo,
        items: const [],
        totalAmountPaise: 0,
        createdByUserId: 'usr-admin',
        notes: 'Initial opening physical inventory across agency, suppliers, and parties.',
        createdAt: fiveDaysAgo,
      ),
    );

    // Sample Give to Annapurna Hotel (5 x 19 KG @ ₹1,800 = ₹9,000)
    final t1Id = 'txn-seed-1';
    state.transactions.add(
      CylinderTransaction(
        id: t1Id,
        referenceId: state.nextRef('TXN'),
        type: TransactionType.give,
        partyId: p1.id,
        businessDate: threeDaysAgo,
        items: [
          CylinderTransactionItem(
            id: 'txi-seed-1',
            referenceId: state.nextRef('TXI'),
            direction: ItemDirection.outFilled,
            cylinderTypeId: c19.id,
            quantity: 5,
            unitPricePaise: 180000,
            lineAmountPaise: 900000,
          ),
        ],
        totalAmountPaise: 900000,
        createdByUserId: 'usr-entry',
        notes: 'Weekend hotel supply.',
        createdAt: threeDaysAgo,
      ),
    );
    state.movements.add(
      StockMovement(
        id: 'mov-seed-1',
        referenceId: state.nextRef('MOV'),
        transactionId: t1Id,
        cylinderTypeId: c19.id,
        quantity: 5,
        fromBucket: StockBucket.agencyFilled,
        toBucket: StockBucket.partyCustody,
        partyId: p1.id,
        occurredAt: threeDaysAgo,
      ),
    );
    final sale1 = FinancialRecord(
      id: 'sal-seed-1',
      referenceId: state.nextRef('SAL'),
      type: AllocationTargetType.sale,
      transactionId: t1Id,
      counterpartyId: p1.id,
      businessDate: threeDaysAgo,
      totalAmountPaise: 900000,
      createdAt: threeDaysAgo,
    );
    state.financialRecords.add(sale1);

    // Sample partial payment from Annapurna Hotel (₹5,000)
    state.payments.add(
      Payment(
        id: 'pay-seed-1',
        referenceId: state.nextRef('PAY'),
        direction: PaymentDirection.received,
        counterpartyId: p1.id,
        method: PaymentMethod.upi,
        externalRef: 'UPI-882910',
        businessDate: yesterday,
        amountPaise: 500000,
        allocations: [
          PaymentAllocation(
            targetType: AllocationTargetType.sale,
            targetId: sale1.id,
            allocatedPaise: 500000,
          ),
        ],
        notes: 'Part payment via UPI.',
        createdAt: yesterday,
      ),
    );

    // Sample pending supplier request (new 19 KG cylinders)
    state.supplierRequests.add(
      SupplierRequest(
        id: 'req-seed-1',
        referenceId: state.nextRef('REQ'),
        supplierId: sup1.id,
        purpose: SupplierRequestPurpose.newPurchase,
        status: SupplierRequestStatus.pending,
        businessDate: yesterday,
        expectedDate: now.add(const Duration(days: 2)),
        items: [
          SupplierRequestItem(
            id: 'rqi-seed-1',
            referenceId: state.nextRef('RQI'),
            cylinderTypeId: c19.id,
            requestedQty: 5,
            expectedRatePaise: 150000,
          ),
        ],
        notes: 'Upcoming festival buffer stock.',
        createdAt: yesterday,
      ),
    );

    // Sample refill request with custody already at supplier
    state.supplierRequests.add(
      SupplierRequest(
        id: 'req-seed-2',
        referenceId: state.nextRef('REQ'),
        supplierId: sup1.id,
        purpose: SupplierRequestPurpose.refill,
        status: SupplierRequestStatus.pending,
        businessDate: yesterday,
        items: [
          SupplierRequestItem(
            id: 'rqi-seed-2',
            referenceId: state.nextRef('RQI'),
            cylinderTypeId: c19.id,
            requestedQty: 4,
            dispatchedQty: 4,
            expectedRatePaise: 120000,
          ),
        ],
        notes: '4 empties currently at depot for refilling.',
        createdAt: yesterday,
      ),
    );

    return state;
  }
}
