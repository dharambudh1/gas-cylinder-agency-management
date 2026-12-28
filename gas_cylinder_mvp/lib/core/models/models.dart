import 'package:equatable/equatable.dart';

enum UserRole { admin, dataEntry }

enum StockBucket {
  external,
  agencyFilled,
  agencyEmpty,
  supplierCustody,
  partyCustody,
}

enum TransactionType {
  opening,
  give,
  take,
  exchange,
  supplierDispatch,
  supplierReceiveNew,
  supplierReceiveRefill,
  reversal,
}

enum ItemDirection { inEmpty, outFilled, inNewFilled, outEmpty, inRefilled }

enum SupplierRequestPurpose { newPurchase, refill }

enum SupplierRequestStatus {
  pending,
  partiallyReceived,
  completed,
  closedPartial,
  cancelled,
}

enum PaymentDirection { received, made }

enum PaymentMethod { cash, upi, bankTransfer, other }

enum FinancialStatus { posted, reversed }

enum AllocationTargetType { sale, purchase }

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.referenceId,
    required this.displayName,
    required this.username,
    required this.role,
    this.isActive = true,
    this.notes,
  });

  final String id;
  final String referenceId;
  final String displayName;
  final String username;
  final UserRole role;
  final bool isActive;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'displayName': displayName,
    'username': username,
    'role': role.name,
    'isActive': isActive,
    'notes': notes,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    displayName: json['displayName'] as String,
    username: json['username'] as String,
    role: UserRole.values.byName(json['role'] as String),
    isActive: json['isActive'] as bool? ?? true,
    notes: json['notes'] as String?,
  );

  @override
  List<Object?> get props => [id, referenceId, displayName, username, role, isActive, notes];
}

class AgencySettings extends Equatable {
  const AgencySettings({
    required this.agencyName,
    required this.address,
    required this.phone,
    this.billFooter = 'Thank you for your business. Non-tax operational bill.',
    this.currency = 'INR',
    this.notes,
  });

  final String agencyName;
  final String address;
  final String phone;
  final String billFooter;
  final String currency;
  final String? notes;

  AgencySettings copyWith({
    String? agencyName,
    String? address,
    String? phone,
    String? billFooter,
    String? notes,
  }) => AgencySettings(
    agencyName: agencyName ?? this.agencyName,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    billFooter: billFooter ?? this.billFooter,
    currency: currency,
    notes: notes ?? this.notes,
  );

  Map<String, dynamic> toJson() => {
    'agencyName': agencyName,
    'address': address,
    'phone': phone,
    'billFooter': billFooter,
    'currency': currency,
    'notes': notes,
  };

  factory AgencySettings.fromJson(Map<String, dynamic> json) => AgencySettings(
    agencyName: json['agencyName'] as String,
    address: json['address'] as String,
    phone: json['phone'] as String,
    billFooter: json['billFooter'] as String? ?? 'Non-tax operational bill.',
    currency: json['currency'] as String? ?? 'INR',
    notes: json['notes'] as String?,
  );

  @override
  List<Object?> get props => [agencyName, address, phone, billFooter, currency, notes];
}

class CylinderType extends Equatable {
  const CylinderType({
    required this.id,
    required this.referenceId,
    required this.name,
    required this.sizeKg,
    required this.defaultPurchasePaise,
    required this.defaultRefillPaise,
    required this.defaultSalePaise,
    this.isActive = true,
    this.notes,
  });

  final String id;
  final String referenceId;
  final String name;
  final double sizeKg;
  final int defaultPurchasePaise;
  final int defaultRefillPaise;
  final int defaultSalePaise;
  final bool isActive;
  final String? notes;

  CylinderType copyWith({
    String? name,
    double? sizeKg,
    int? defaultPurchasePaise,
    int? defaultRefillPaise,
    int? defaultSalePaise,
    bool? isActive,
    String? notes,
  }) => CylinderType(
    id: id,
    referenceId: referenceId,
    name: name ?? this.name,
    sizeKg: sizeKg ?? this.sizeKg,
    defaultPurchasePaise: defaultPurchasePaise ?? this.defaultPurchasePaise,
    defaultRefillPaise: defaultRefillPaise ?? this.defaultRefillPaise,
    defaultSalePaise: defaultSalePaise ?? this.defaultSalePaise,
    isActive: isActive ?? this.isActive,
    notes: notes ?? this.notes,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'name': name,
    'sizeKg': sizeKg,
    'defaultPurchasePaise': defaultPurchasePaise,
    'defaultRefillPaise': defaultRefillPaise,
    'defaultSalePaise': defaultSalePaise,
    'isActive': isActive,
    'notes': notes,
  };

  factory CylinderType.fromJson(Map<String, dynamic> json) => CylinderType(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    name: json['name'] as String,
    sizeKg: (json['sizeKg'] as num).toDouble(),
    defaultPurchasePaise: json['defaultPurchasePaise'] as int,
    defaultRefillPaise: json['defaultRefillPaise'] as int,
    defaultSalePaise: json['defaultSalePaise'] as int,
    isActive: json['isActive'] as bool? ?? true,
    notes: json['notes'] as String?,
  );

  @override
  List<Object?> get props => [
    id, referenceId, name, sizeKg,
    defaultPurchasePaise, defaultRefillPaise, defaultSalePaise, isActive, notes,
  ];
}

class Party extends Equatable {
  const Party({
    required this.id,
    required this.referenceId,
    required this.name,
    required this.phone,
    this.address = '',
    this.isActive = true,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final String name;
  final String phone;
  final String address;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;

  Party copyWith({
    String? name,
    String? phone,
    String? address,
    bool? isActive,
    String? notes,
  }) => Party(
    id: id,
    referenceId: referenceId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    isActive: isActive ?? this.isActive,
    notes: notes ?? this.notes,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'name': name,
    'phone': phone,
    'address': address,
    'isActive': isActive,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Party.fromJson(Map<String, dynamic> json) => Party(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    address: json['address'] as String? ?? '',
    isActive: json['isActive'] as bool? ?? true,
    notes: json['notes'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  @override
  List<Object?> get props => [id, referenceId, name, phone, address, isActive, notes, createdAt];
}

class Supplier extends Equatable {
  const Supplier({
    required this.id,
    required this.referenceId,
    required this.name,
    required this.phone,
    this.contactPerson = '',
    this.address = '',
    this.isActive = true,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final String name;
  final String phone;
  final String contactPerson;
  final String address;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;

  Supplier copyWith({
    String? name,
    String? phone,
    String? contactPerson,
    String? address,
    bool? isActive,
    String? notes,
  }) => Supplier(
    id: id,
    referenceId: referenceId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    contactPerson: contactPerson ?? this.contactPerson,
    address: address ?? this.address,
    isActive: isActive ?? this.isActive,
    notes: notes ?? this.notes,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'name': name,
    'phone': phone,
    'contactPerson': contactPerson,
    'address': address,
    'isActive': isActive,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    contactPerson: json['contactPerson'] as String? ?? '',
    address: json['address'] as String? ?? '',
    isActive: json['isActive'] as bool? ?? true,
    notes: json['notes'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  @override
  List<Object?> get props => [id, referenceId, name, phone, contactPerson, address, isActive, notes, createdAt];
}

class CylinderTransactionItem extends Equatable {
  const CylinderTransactionItem({
    required this.id,
    required this.referenceId,
    required this.direction,
    required this.cylinderTypeId,
    required this.quantity,
    required this.unitPricePaise,
    required this.lineAmountPaise,
    this.notes,
  });

  final String id;
  final String referenceId;
  final ItemDirection direction;
  final String cylinderTypeId;
  final int quantity;
  final int unitPricePaise;
  final int lineAmountPaise;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'direction': direction.name,
    'cylinderTypeId': cylinderTypeId,
    'quantity': quantity,
    'unitPricePaise': unitPricePaise,
    'lineAmountPaise': lineAmountPaise,
    'notes': notes,
  };

  factory CylinderTransactionItem.fromJson(Map<String, dynamic> json) =>
      CylinderTransactionItem(
        id: json['id'] as String,
        referenceId: json['referenceId'] as String,
        direction: ItemDirection.values.byName(json['direction'] as String),
        cylinderTypeId: json['cylinderTypeId'] as String,
        quantity: json['quantity'] as int,
        unitPricePaise: json['unitPricePaise'] as int,
        lineAmountPaise: json['lineAmountPaise'] as int,
        notes: json['notes'] as String?,
      );

  @override
  List<Object?> get props => [id, referenceId, direction, cylinderTypeId, quantity, unitPricePaise, lineAmountPaise, notes];
}

class CylinderTransaction extends Equatable {
  const CylinderTransaction({
    required this.id,
    required this.referenceId,
    required this.type,
    this.partyId,
    this.supplierId,
    this.supplierRequestId,
    this.reversesTransactionId,
    this.reason,
    required this.businessDate,
    required this.items,
    required this.totalAmountPaise,
    required this.createdByUserId,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final TransactionType type;
  final String? partyId;
  final String? supplierId;
  final String? supplierRequestId;
  final String? reversesTransactionId;
  final String? reason;
  final DateTime businessDate;
  final List<CylinderTransactionItem> items;
  final int totalAmountPaise;
  final String createdByUserId;
  final String? notes;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'type': type.name,
    'partyId': partyId,
    'supplierId': supplierId,
    'supplierRequestId': supplierRequestId,
    'reversesTransactionId': reversesTransactionId,
    'reason': reason,
    'businessDate': businessDate.toIso8601String(),
    'items': items.map((e) => e.toJson()).toList(),
    'totalAmountPaise': totalAmountPaise,
    'createdByUserId': createdByUserId,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CylinderTransaction.fromJson(Map<String, dynamic> json) =>
      CylinderTransaction(
        id: json['id'] as String,
        referenceId: json['referenceId'] as String,
        type: TransactionType.values.byName(json['type'] as String),
        partyId: json['partyId'] as String?,
        supplierId: json['supplierId'] as String?,
        supplierRequestId: json['supplierRequestId'] as String?,
        reversesTransactionId: json['reversesTransactionId'] as String?,
        reason: json['reason'] as String?,
        businessDate: DateTime.parse(json['businessDate'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => CylinderTransactionItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalAmountPaise: json['totalAmountPaise'] as int,
        createdByUserId: json['createdByUserId'] as String,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [
    id, referenceId, type, partyId, supplierId, supplierRequestId,
    reversesTransactionId, reason, businessDate, items, totalAmountPaise,
    createdByUserId, notes, createdAt,
  ];
}

class StockMovement extends Equatable {
  const StockMovement({
    required this.id,
    required this.referenceId,
    required this.transactionId,
    required this.cylinderTypeId,
    required this.quantity,
    required this.fromBucket,
    required this.toBucket,
    this.partyId,
    this.supplierId,
    required this.occurredAt,
    this.notes,
  });

  final String id;
  final String referenceId;
  final String transactionId;
  final String cylinderTypeId;
  final int quantity;
  final StockBucket fromBucket;
  final StockBucket toBucket;
  final String? partyId;
  final String? supplierId;
  final DateTime occurredAt;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'transactionId': transactionId,
    'cylinderTypeId': cylinderTypeId,
    'quantity': quantity,
    'fromBucket': fromBucket.name,
    'toBucket': toBucket.name,
    'partyId': partyId,
    'supplierId': supplierId,
    'occurredAt': occurredAt.toIso8601String(),
    'notes': notes,
  };

  factory StockMovement.fromJson(Map<String, dynamic> json) => StockMovement(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    transactionId: json['transactionId'] as String,
    cylinderTypeId: json['cylinderTypeId'] as String,
    quantity: json['quantity'] as int,
    fromBucket: StockBucket.values.byName(json['fromBucket'] as String),
    toBucket: StockBucket.values.byName(json['toBucket'] as String),
    partyId: json['partyId'] as String?,
    supplierId: json['supplierId'] as String?,
    occurredAt: DateTime.parse(json['occurredAt'] as String),
    notes: json['notes'] as String?,
  );

  @override
  List<Object?> get props => [
    id, referenceId, transactionId, cylinderTypeId, quantity,
    fromBucket, toBucket, partyId, supplierId, occurredAt, notes,
  ];
}

class SupplierRequestItem extends Equatable {
  const SupplierRequestItem({
    required this.id,
    required this.referenceId,
    required this.cylinderTypeId,
    required this.requestedQty,
    this.dispatchedQty = 0,
    this.receivedQty = 0,
    this.closedQty = 0,
    required this.expectedRatePaise,
    this.notes,
  });

  final String id;
  final String referenceId;
  final String cylinderTypeId;
  final int requestedQty;
  final int dispatchedQty;
  final int receivedQty;
  final int closedQty;
  final int expectedRatePaise;
  final String? notes;

  int get pendingQty => requestedQty - receivedQty - closedQty;

  SupplierRequestItem copyWith({
    int? dispatchedQty,
    int? receivedQty,
    int? closedQty,
  }) => SupplierRequestItem(
    id: id,
    referenceId: referenceId,
    cylinderTypeId: cylinderTypeId,
    requestedQty: requestedQty,
    dispatchedQty: dispatchedQty ?? this.dispatchedQty,
    receivedQty: receivedQty ?? this.receivedQty,
    closedQty: closedQty ?? this.closedQty,
    expectedRatePaise: expectedRatePaise,
    notes: notes,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'cylinderTypeId': cylinderTypeId,
    'requestedQty': requestedQty,
    'dispatchedQty': dispatchedQty,
    'receivedQty': receivedQty,
    'closedQty': closedQty,
    'expectedRatePaise': expectedRatePaise,
    'notes': notes,
  };

  factory SupplierRequestItem.fromJson(Map<String, dynamic> json) =>
      SupplierRequestItem(
        id: json['id'] as String,
        referenceId: json['referenceId'] as String,
        cylinderTypeId: json['cylinderTypeId'] as String,
        requestedQty: json['requestedQty'] as int,
        dispatchedQty: json['dispatchedQty'] as int? ?? 0,
        receivedQty: json['receivedQty'] as int? ?? 0,
        closedQty: json['closedQty'] as int? ?? 0,
        expectedRatePaise: json['expectedRatePaise'] as int,
        notes: json['notes'] as String?,
      );

  @override
  List<Object?> get props => [id, referenceId, cylinderTypeId, requestedQty, dispatchedQty, receivedQty, closedQty, expectedRatePaise, notes];
}

class SupplierRequest extends Equatable {
  const SupplierRequest({
    required this.id,
    required this.referenceId,
    required this.supplierId,
    required this.purpose,
    required this.status,
    required this.businessDate,
    this.expectedDate,
    this.closeReason,
    required this.items,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final String supplierId;
  final SupplierRequestPurpose purpose;
  final SupplierRequestStatus status;
  final DateTime businessDate;
  final DateTime? expectedDate;
  final String? closeReason;
  final List<SupplierRequestItem> items;
  final String? notes;
  final DateTime createdAt;

  int get totalPendingQty => items.fold(0, (s, i) => s + i.pendingQty);
  int get totalRequestedQty => items.fold(0, (s, i) => s + i.requestedQty);
  int get totalReceivedQty => items.fold(0, (s, i) => s + i.receivedQty);

  SupplierRequest copyWith({
    SupplierRequestStatus? status,
    String? closeReason,
    List<SupplierRequestItem>? items,
  }) => SupplierRequest(
    id: id,
    referenceId: referenceId,
    supplierId: supplierId,
    purpose: purpose,
    status: status ?? this.status,
    businessDate: businessDate,
    expectedDate: expectedDate,
    closeReason: closeReason ?? this.closeReason,
    items: items ?? this.items,
    notes: notes,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'supplierId': supplierId,
    'purpose': purpose.name,
    'status': status.name,
    'businessDate': businessDate.toIso8601String(),
    'expectedDate': expectedDate?.toIso8601String(),
    'closeReason': closeReason,
    'items': items.map((e) => e.toJson()).toList(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SupplierRequest.fromJson(Map<String, dynamic> json) =>
      SupplierRequest(
        id: json['id'] as String,
        referenceId: json['referenceId'] as String,
        supplierId: json['supplierId'] as String,
        purpose: SupplierRequestPurpose.values.byName(json['purpose'] as String),
        status: SupplierRequestStatus.values.byName(json['status'] as String),
        businessDate: DateTime.parse(json['businessDate'] as String),
        expectedDate: json['expectedDate'] != null
            ? DateTime.parse(json['expectedDate'] as String)
            : null,
        closeReason: json['closeReason'] as String?,
        items: (json['items'] as List<dynamic>)
            .map((e) => SupplierRequestItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, referenceId, supplierId, purpose, status, businessDate, expectedDate, closeReason, items, notes, createdAt];
}

class FinancialRecord extends Equatable {
  const FinancialRecord({
    required this.id,
    required this.referenceId,
    required this.type,
    required this.transactionId,
    required this.counterpartyId,
    this.purpose,
    required this.businessDate,
    required this.totalAmountPaise,
    this.status = FinancialStatus.posted,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final AllocationTargetType type; // sale or purchase
  final String transactionId;
  final String counterpartyId; // partyId or supplierId
  final SupplierRequestPurpose? purpose; // for purchases only
  final DateTime businessDate;
  final int totalAmountPaise;
  final FinancialStatus status;
  final String? notes;
  final DateTime createdAt;

  FinancialRecord copyWith({FinancialStatus? status}) => FinancialRecord(
    id: id,
    referenceId: referenceId,
    type: type,
    transactionId: transactionId,
    counterpartyId: counterpartyId,
    purpose: purpose,
    businessDate: businessDate,
    totalAmountPaise: totalAmountPaise,
    status: status ?? this.status,
    notes: notes,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'type': type.name,
    'transactionId': transactionId,
    'counterpartyId': counterpartyId,
    'purpose': purpose?.name,
    'businessDate': businessDate.toIso8601String(),
    'totalAmountPaise': totalAmountPaise,
    'status': status.name,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FinancialRecord.fromJson(Map<String, dynamic> json) =>
      FinancialRecord(
        id: json['id'] as String,
        referenceId: json['referenceId'] as String,
        type: AllocationTargetType.values.byName(json['type'] as String),
        transactionId: json['transactionId'] as String,
        counterpartyId: json['counterpartyId'] as String,
        purpose: json['purpose'] != null
            ? SupplierRequestPurpose.values.byName(json['purpose'] as String)
            : null,
        businessDate: DateTime.parse(json['businessDate'] as String),
        totalAmountPaise: json['totalAmountPaise'] as int,
        status: FinancialStatus.values.byName(json['status'] as String? ?? 'posted'),
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, referenceId, type, transactionId, counterpartyId, purpose, businessDate, totalAmountPaise, status, notes, createdAt];
}

class PaymentAllocation extends Equatable {
  const PaymentAllocation({
    required this.targetType,
    required this.targetId,
    required this.allocatedPaise,
  });

  final AllocationTargetType targetType;
  final String targetId;
  final int allocatedPaise;

  Map<String, dynamic> toJson() => {
    'targetType': targetType.name,
    'targetId': targetId,
    'allocatedPaise': allocatedPaise,
  };

  factory PaymentAllocation.fromJson(Map<String, dynamic> json) =>
      PaymentAllocation(
        targetType: AllocationTargetType.values.byName(json['targetType'] as String),
        targetId: json['targetId'] as String,
        allocatedPaise: json['allocatedPaise'] as int,
      );

  @override
  List<Object?> get props => [targetType, targetId, allocatedPaise];
}

class Payment extends Equatable {
  const Payment({
    required this.id,
    required this.referenceId,
    required this.direction,
    required this.counterpartyId,
    required this.method,
    this.externalRef,
    required this.businessDate,
    required this.amountPaise,
    this.status = FinancialStatus.posted,
    required this.allocations,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String referenceId;
  final PaymentDirection direction;
  final String counterpartyId;
  final PaymentMethod method;
  final String? externalRef;
  final DateTime businessDate;
  final int amountPaise;
  final FinancialStatus status;
  final List<PaymentAllocation> allocations;
  final String? notes;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'direction': direction.name,
    'counterpartyId': counterpartyId,
    'method': method.name,
    'externalRef': externalRef,
    'businessDate': businessDate.toIso8601String(),
    'amountPaise': amountPaise,
    'status': status.name,
    'allocations': allocations.map((e) => e.toJson()).toList(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    direction: PaymentDirection.values.byName(json['direction'] as String),
    counterpartyId: json['counterpartyId'] as String,
    method: PaymentMethod.values.byName(json['method'] as String),
    externalRef: json['externalRef'] as String?,
    businessDate: DateTime.parse(json['businessDate'] as String),
    amountPaise: json['amountPaise'] as int,
    status: FinancialStatus.values.byName(json['status'] as String? ?? 'posted'),
    allocations: (json['allocations'] as List<dynamic>)
        .map((e) => PaymentAllocation.fromJson(e as Map<String, dynamic>))
        .toList(),
    notes: json['notes'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  @override
  List<Object?> get props => [id, referenceId, direction, counterpartyId, method, externalRef, businessDate, amountPaise, status, allocations, notes, createdAt];
}

class BillLineSnapshot extends Equatable {
  const BillLineSnapshot({
    required this.saleReferenceId,
    required this.businessDate,
    required this.cylinderName,
    required this.quantity,
    required this.unitPricePaise,
    required this.lineAmountPaise,
  });

  final String saleReferenceId;
  final DateTime businessDate;
  final String cylinderName;
  final int quantity;
  final int unitPricePaise;
  final int lineAmountPaise;

  Map<String, dynamic> toJson() => {
    'saleReferenceId': saleReferenceId,
    'businessDate': businessDate.toIso8601String(),
    'cylinderName': cylinderName,
    'quantity': quantity,
    'unitPricePaise': unitPricePaise,
    'lineAmountPaise': lineAmountPaise,
  };

  factory BillLineSnapshot.fromJson(Map<String, dynamic> json) =>
      BillLineSnapshot(
        saleReferenceId: json['saleReferenceId'] as String,
        businessDate: DateTime.parse(json['businessDate'] as String),
        cylinderName: json['cylinderName'] as String,
        quantity: json['quantity'] as int,
        unitPricePaise: json['unitPricePaise'] as int,
        lineAmountPaise: json['lineAmountPaise'] as int,
      );

  @override
  List<Object?> get props => [saleReferenceId, businessDate, cylinderName, quantity, unitPricePaise, lineAmountPaise];
}

class Bill extends Equatable {
  const Bill({
    required this.id,
    required this.referenceId,
    required this.partyId,
    required this.issueDate,
    required this.agencyNameSnapshot,
    required this.agencyAddressSnapshot,
    required this.agencyPhoneSnapshot,
    required this.partyNameSnapshot,
    required this.partyRefSnapshot,
    required this.partyPhoneSnapshot,
    required this.partyAddressSnapshot,
    required this.lines,
    required this.saleIds,
    required this.totalAmountPaise,
    this.customerNotes,
    this.internalNotes,
  });

  final String id;
  final String referenceId;
  final String partyId;
  final DateTime issueDate;
  final String agencyNameSnapshot;
  final String agencyAddressSnapshot;
  final String agencyPhoneSnapshot;
  final String partyNameSnapshot;
  final String partyRefSnapshot;
  final String partyPhoneSnapshot;
  final String partyAddressSnapshot;
  final List<BillLineSnapshot> lines;
  final List<String> saleIds;
  final int totalAmountPaise;
  final String? customerNotes;
  final String? internalNotes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'referenceId': referenceId,
    'partyId': partyId,
    'issueDate': issueDate.toIso8601String(),
    'agencyNameSnapshot': agencyNameSnapshot,
    'agencyAddressSnapshot': agencyAddressSnapshot,
    'agencyPhoneSnapshot': agencyPhoneSnapshot,
    'partyNameSnapshot': partyNameSnapshot,
    'partyRefSnapshot': partyRefSnapshot,
    'partyPhoneSnapshot': partyPhoneSnapshot,
    'partyAddressSnapshot': partyAddressSnapshot,
    'lines': lines.map((e) => e.toJson()).toList(),
    'saleIds': saleIds,
    'totalAmountPaise': totalAmountPaise,
    'customerNotes': customerNotes,
    'internalNotes': internalNotes,
  };

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
    id: json['id'] as String,
    referenceId: json['referenceId'] as String,
    partyId: json['partyId'] as String,
    issueDate: DateTime.parse(json['issueDate'] as String),
    agencyNameSnapshot: json['agencyNameSnapshot'] as String,
    agencyAddressSnapshot: json['agencyAddressSnapshot'] as String,
    agencyPhoneSnapshot: json['agencyPhoneSnapshot'] as String,
    partyNameSnapshot: json['partyNameSnapshot'] as String,
    partyRefSnapshot: json['partyRefSnapshot'] as String,
    partyPhoneSnapshot: json['partyPhoneSnapshot'] as String,
    partyAddressSnapshot: json['partyAddressSnapshot'] as String,
    lines: (json['lines'] as List<dynamic>)
        .map((e) => BillLineSnapshot.fromJson(e as Map<String, dynamic>))
        .toList(),
    saleIds: (json['saleIds'] as List<dynamic>).cast<String>(),
    totalAmountPaise: json['totalAmountPaise'] as int,
    customerNotes: json['customerNotes'] as String?,
    internalNotes: json['internalNotes'] as String?,
  );

  @override
  List<Object?> get props => [id, referenceId, partyId, issueDate, totalAmountPaise, saleIds];
}
