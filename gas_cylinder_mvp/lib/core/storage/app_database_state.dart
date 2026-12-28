import '../models/models.dart';
import '../utils/reference_id.dart';

class AppDatabaseState {
  AppDatabaseState({
    required this.schemaVersion,
    required this.sequences,
    required this.settings,
    required this.users,
    required this.cylinderTypes,
    required this.parties,
    required this.suppliers,
    required this.supplierRequests,
    required this.transactions,
    required this.movements,
    required this.financialRecords,
    required this.payments,
    required this.bills,
  });

  final int schemaVersion;
  final Map<String, int> sequences;
  AgencySettings settings;
  final List<AppUser> users;
  final List<CylinderType> cylinderTypes;
  final List<Party> parties;
  final List<Supplier> suppliers;
  final List<SupplierRequest> supplierRequests;
  final List<CylinderTransaction> transactions;
  final List<StockMovement> movements;
  final List<FinancialRecord> financialRecords;
  final List<Payment> payments;
  final List<Bill> bills;

  String nextRef(String prefix) {
    final next = (sequences[prefix] ?? 0) + 1;
    sequences[prefix] = next;
    return ReferenceId.format(prefix, next);
  }

  AppDatabaseState deepCopy() => AppDatabaseState.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'sequences': sequences,
    'settings': settings.toJson(),
    'users': users.map((e) => e.toJson()).toList(),
    'cylinderTypes': cylinderTypes.map((e) => e.toJson()).toList(),
    'parties': parties.map((e) => e.toJson()).toList(),
    'suppliers': suppliers.map((e) => e.toJson()).toList(),
    'supplierRequests': supplierRequests.map((e) => e.toJson()).toList(),
    'transactions': transactions.map((e) => e.toJson()).toList(),
    'movements': movements.map((e) => e.toJson()).toList(),
    'financialRecords': financialRecords.map((e) => e.toJson()).toList(),
    'payments': payments.map((e) => e.toJson()).toList(),
    'bills': bills.map((e) => e.toJson()).toList(),
  };

  factory AppDatabaseState.fromJson(Map<String, dynamic> json) =>
      AppDatabaseState(
        schemaVersion: json['schemaVersion'] as int? ?? 1,
        sequences: (json['sequences'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v as int),
        ),
        settings: AgencySettings.fromJson(
          json['settings'] as Map<String, dynamic>,
        ),
        users: (json['users'] as List<dynamic>)
            .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
            .toList(),
        cylinderTypes: (json['cylinderTypes'] as List<dynamic>)
            .map((e) => CylinderType.fromJson(e as Map<String, dynamic>))
            .toList(),
        parties: (json['parties'] as List<dynamic>)
            .map((e) => Party.fromJson(e as Map<String, dynamic>))
            .toList(),
        suppliers: (json['suppliers'] as List<dynamic>)
            .map((e) => Supplier.fromJson(e as Map<String, dynamic>))
            .toList(),
        supplierRequests: (json['supplierRequests'] as List<dynamic>)
            .map((e) => SupplierRequest.fromJson(e as Map<String, dynamic>))
            .toList(),
        transactions: (json['transactions'] as List<dynamic>)
            .map((e) => CylinderTransaction.fromJson(e as Map<String, dynamic>))
            .toList(),
        movements: (json['movements'] as List<dynamic>)
            .map((e) => StockMovement.fromJson(e as Map<String, dynamic>))
            .toList(),
        financialRecords: (json['financialRecords'] as List<dynamic>)
            .map((e) => FinancialRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        payments: (json['payments'] as List<dynamic>)
            .map((e) => Payment.fromJson(e as Map<String, dynamic>))
            .toList(),
        bills: (json['bills'] as List<dynamic>)
            .map((e) => Bill.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
