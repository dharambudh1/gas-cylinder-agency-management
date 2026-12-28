import 'package:flutter_test/flutter_test.dart';
import 'package:gas_cylinder_mvp/core/errors/app_exception.dart';
import 'package:gas_cylinder_mvp/core/models/models.dart';
import 'package:gas_cylinder_mvp/core/repositories/agency_repository.dart';
import 'package:gas_cylinder_mvp/core/storage/local_database.dart';
import 'package:gas_cylinder_mvp/core/storage/stock_calculator.dart';
import 'package:gas_cylinder_mvp/core/utils/money_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('MoneyUtils exact paise formatting and parsing', () {
    expect(MoneyUtils.formatPaise(180000), '₹1,800.00');
    expect(MoneyUtils.formatPaise(12500000), '₹1,25,000.00');
    expect(MoneyUtils.parseRupeesToPaise('1,800.50'), 180050);
    expect(MoneyUtils.parseRupeesToPaise('₹900'), 90000);
    expect(MoneyUtils.parseRupeesToPaise('invalid'), isNull);
  });

  test('Full MVP business lifecycle invariants', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = LocalDatabase(prefs);
    await db.init();
    final repo = LocalAgencyRepository(db);

    const cylId = 'cyl-19';
    const partyId = 'pty-1';
    const supplierId = 'sup-1';

    final startStock = StockCalculator.summaryForType(
      repo.snapshot.movements,
      cylId,
    );
    expect(startStock.totalTracked, greaterThan(0));

    // Give 2 filled 19 KG cylinders -> filled -2, party +2, total unchanged
    await repo.postGive(
      partyId: partyId,
      lines: const [QtyLineInput(cylinderTypeId: cylId, quantity: 2)],
      userId: 'usr-entry',
    );
    final afterGive = StockCalculator.summaryForType(
      repo.snapshot.movements,
      cylId,
    );
    expect(afterGive.agencyFilled, startStock.agencyFilled - 2);
    expect(afterGive.withParties, startStock.withParties + 2);
    expect(afterGive.totalTracked, startStock.totalTracked);

    // Take 1 empty back -> empty +1, party -1, total unchanged
    await repo.postTake(
      partyId: partyId,
      lines: const [QtyLineInput(cylinderTypeId: cylId, quantity: 1)],
      userId: 'usr-entry',
    );
    final afterTake = StockCalculator.summaryForType(
      repo.snapshot.movements,
      cylId,
    );
    expect(afterTake.agencyEmpty, startStock.agencyEmpty + 1);
    expect(afterTake.withParties, startStock.withParties + 1);
    expect(afterTake.totalTracked, startStock.totalTracked);

    // Reject excess return
    expect(
      () => repo.postTake(
        partyId: partyId,
        lines: const [QtyLineInput(cylinderTypeId: cylId, quantity: 999)],
        userId: 'usr-entry',
      ),
      throwsA(isA<AppException>()),
    );

    // Reject excess filled give
    expect(
      () => repo.postGive(
        partyId: partyId,
        lines: const [QtyLineInput(cylinderTypeId: cylId, quantity: 999)],
        userId: 'usr-entry',
      ),
      throwsA(isA<AppException>()),
    );

    // Atomic exchange: receive 1 empty, give 2 filled
    await repo.postExchange(
      partyId: partyId,
      emptyReceived: const [QtyLineInput(cylinderTypeId: cylId, quantity: 1)],
      filledGiven: const [QtyLineInput(cylinderTypeId: cylId, quantity: 2)],
      userId: 'usr-entry',
    );
    final afterExchange = StockCalculator.summaryForType(
      repo.snapshot.movements,
      cylId,
    );
    expect(afterExchange.totalTracked, startStock.totalTracked);

    // Overpayment rejected
    final due = StockCalculator.partyReceivable(
      partyId,
      repo.snapshot.financialRecords,
      repo.snapshot.payments,
    );
    expect(due, greaterThan(0));
    expect(
      () => repo.recordPayment(
        direction: PaymentDirection.received,
        counterpartyId: partyId,
        amountPaise: due + 100,
        method: PaymentMethod.cash,
      ),
      throwsA(isA<AppException>()),
    );

    // Exact partial payment reduces receivable
    await repo.recordPayment(
      direction: PaymentDirection.received,
      counterpartyId: partyId,
      amountPaise: 100000,
      method: PaymentMethod.upi,
    );
    final newDue = StockCalculator.partyReceivable(
      partyId,
      repo.snapshot.financialRecords,
      repo.snapshot.payments,
    );
    expect(newDue, due - 100000);

    // Receive new cylinder from supplier increases totalTracked
    await repo.receiveFromSupplier(
      supplierId: supplierId,
      purpose: SupplierRequestPurpose.newPurchase,
      lines: const [
        QtyLineInput(
          cylinderTypeId: cylId,
          quantity: 3,
          unitPricePaise: 150000,
        ),
      ],
      userId: 'usr-admin',
    );
    final afterNew = StockCalculator.summaryForType(
      repo.snapshot.movements,
      cylId,
    );
    expect(afterNew.totalTracked, startStock.totalTracked + 3);
  });
}
