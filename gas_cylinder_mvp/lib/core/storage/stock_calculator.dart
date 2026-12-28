import '../models/models.dart';

class TypeStockSummary {
  const TypeStockSummary({
    required this.cylinderTypeId,
    required this.agencyFilled,
    required this.agencyEmpty,
    required this.withSuppliers,
    required this.withParties,
  });

  final String cylinderTypeId;
  final int agencyFilled;
  final int agencyEmpty;
  final int withSuppliers;
  final int withParties;

  int get atAgency => agencyFilled + agencyEmpty;
  int get totalTracked => agencyFilled + agencyEmpty + withSuppliers + withParties;
}

class StockCalculator {
  StockCalculator._();

  static TypeStockSummary summaryForType(
    List<StockMovement> movements,
    String cylinderTypeId,
  ) {
    int filled = 0;
    int empty = 0;
    int suppliers = 0;
    int parties = 0;

    for (final m in movements) {
      if (m.cylinderTypeId != cylinderTypeId) continue;
      // Subtract from source
      switch (m.fromBucket) {
        case StockBucket.external:
          break;
        case StockBucket.agencyFilled:
          filled -= m.quantity;
        case StockBucket.agencyEmpty:
          empty -= m.quantity;
        case StockBucket.supplierCustody:
          suppliers -= m.quantity;
        case StockBucket.partyCustody:
          parties -= m.quantity;
      }
      // Add to destination
      switch (m.toBucket) {
        case StockBucket.external:
          break;
        case StockBucket.agencyFilled:
          filled += m.quantity;
        case StockBucket.agencyEmpty:
          empty += m.quantity;
        case StockBucket.supplierCustody:
          suppliers += m.quantity;
        case StockBucket.partyCustody:
          parties += m.quantity;
      }
    }

    return TypeStockSummary(
      cylinderTypeId: cylinderTypeId,
      agencyFilled: filled,
      agencyEmpty: empty,
      withSuppliers: suppliers,
      withParties: parties,
    );
  }

  static Map<String, int> partyCustodyByType(
    List<StockMovement> movements,
    String partyId,
  ) {
    final result = <String, int>{};
    for (final m in movements) {
      if (m.partyId != partyId) continue;
      if (m.toBucket == StockBucket.partyCustody) {
        result[m.cylinderTypeId] = (result[m.cylinderTypeId] ?? 0) + m.quantity;
      }
      if (m.fromBucket == StockBucket.partyCustody) {
        result[m.cylinderTypeId] = (result[m.cylinderTypeId] ?? 0) - m.quantity;
      }
    }
    result.removeWhere((_, qty) => qty == 0);
    return result;
  }

  static Map<String, int> supplierCustodyByType(
    List<StockMovement> movements,
    String supplierId,
  ) {
    final result = <String, int>{};
    for (final m in movements) {
      if (m.supplierId != supplierId) continue;
      if (m.toBucket == StockBucket.supplierCustody) {
        result[m.cylinderTypeId] = (result[m.cylinderTypeId] ?? 0) + m.quantity;
      }
      if (m.fromBucket == StockBucket.supplierCustody) {
        result[m.cylinderTypeId] = (result[m.cylinderTypeId] ?? 0) - m.quantity;
      }
    }
    result.removeWhere((_, qty) => qty == 0);
    return result;
  }

  static int allocatedForRecord(List<Payment> payments, String recordId) {
    int total = 0;
    for (final p in payments) {
      if (p.status != FinancialStatus.posted) continue;
      for (final a in p.allocations) {
        if (a.targetId == recordId) {
          total += a.allocatedPaise;
        }
      }
    }
    return total;
  }

  static int outstandingForRecord(
    FinancialRecord record,
    List<Payment> payments,
  ) {
    if (record.status != FinancialStatus.posted) return 0;
    final paid = allocatedForRecord(payments, record.id);
    return record.totalAmountPaise - paid;
  }

  static int partyReceivable(
    String partyId,
    List<FinancialRecord> records,
    List<Payment> payments,
  ) {
    int due = 0;
    for (final r in records) {
      if (r.type == AllocationTargetType.sale &&
          r.counterpartyId == partyId &&
          r.status == FinancialStatus.posted) {
        due += outstandingForRecord(r, payments);
      }
    }
    return due;
  }

  static int supplierPayable(
    String supplierId,
    List<FinancialRecord> records,
    List<Payment> payments,
  ) {
    int due = 0;
    for (final r in records) {
      if (r.type == AllocationTargetType.purchase &&
          r.counterpartyId == supplierId &&
          r.status == FinancialStatus.posted) {
        due += outstandingForRecord(r, payments);
      }
    }
    return due;
  }
}
