import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/features/item/providers/item_provider.dart';
import 'package:pos_app/features/transaction/models/transaction_models.dart';
import 'package:pos_app/features/transaction/providers/transaction_provider.dart';
import 'package:pos_app/features/transaction/ui/transaction_screen.dart';
import 'package:pos_app/features/transaction/ui/widgets/cart_panel.dart';
import 'package:pos_app/features/transaction/ui/widgets/checkout_sheet_content.dart';

class MockTransactionNotifier extends StateNotifier<TransactionState>
    implements TransactionNotifier {
  MockTransactionNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class MockPaginatedItemsNotifier extends StateNotifier<PaginatedItemsState>
    implements PaginatedItemsNotifier {
  MockPaginatedItemsNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets('TransactionScreen wraps View Cart button in SafeArea(top: false)',
      (WidgetTester tester) async {
    // Set mobile screen size (< 900)
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    const item = ItemModel(
      id: 1,
      name: 'Test Item',
      price: 15000,
      stock: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          paginatedItemsProvider('').overrideWith(
            (ref) => MockPaginatedItemsNotifier(
              PaginatedItemsState(
                items: const [item],
                page: 1,
                hasMore: false,
                isLoading: false,
              ),
            ),
          ),
          transactionProvider.overrideWith(
            (ref) => MockTransactionNotifier(
              TransactionState(
                cart: const [
                  CartItem(
                    item: item,
                    quantity: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: TransactionScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify "View Cart" button exists
    final viewCartFinder = find.widgetWithText(ElevatedButton, 'View Cart (1)');
    expect(viewCartFinder, findsOneWidget);

    // Verify that the View Cart button is enclosed in a SafeArea with top == false and bottom == true
    final safeAreaFinder = find.ancestor(
      of: viewCartFinder,
      matching: find.byType(SafeArea),
    );
    expect(safeAreaFinder, findsAtLeastNWidgets(1));

    final safeAreaWidget = tester.widget<SafeArea>(safeAreaFinder.first);
    expect(safeAreaWidget.top, isFalse);
    expect(safeAreaWidget.bottom, isTrue);
  });

  testWidgets('CartPanel wraps bottom action bar in SafeArea(top: false)',
      (WidgetTester tester) async {
    const item = ItemModel(
      id: 1,
      name: 'Test Item',
      price: 10000,
      stock: 5,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionProvider.overrideWith(
            (ref) => MockTransactionNotifier(
              TransactionState(
                cart: const [
                  CartItem(
                    item: item,
                    quantity: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: CartPanel(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find PAY button
    final payBtnFinder = find.widgetWithText(ElevatedButton, 'PAY');
    expect(payBtnFinder, findsOneWidget);

    // Verify ancestor SafeArea with top == false and bottom == true
    final safeAreaFinder = find.ancestor(
      of: payBtnFinder,
      matching: find.byType(SafeArea),
    );
    expect(safeAreaFinder, findsAtLeastNWidgets(1));

    final safeAreaWidget = tester.widget<SafeArea>(safeAreaFinder.first);
    expect(safeAreaWidget.top, isFalse);
    expect(safeAreaWidget.bottom, isTrue);
  });

  testWidgets('CheckoutSheetContent wraps body in SafeArea(top: false)',
      (WidgetTester tester) async {
    const item = ItemModel(
      id: 1,
      name: 'Test Item',
      price: 10000,
      stock: 5,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionProvider.overrideWith(
            (ref) => MockTransactionNotifier(
              TransactionState(
                cart: const [
                  CartItem(
                    item: item,
                    quantity: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: CheckoutSheetContent(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final confirmBtnFinder =
        find.widgetWithText(ElevatedButton, 'CONFIRM PAYMENT');
    expect(confirmBtnFinder, findsOneWidget);

    final safeAreaFinder = find.ancestor(
      of: confirmBtnFinder,
      matching: find.byType(SafeArea),
    );
    expect(safeAreaFinder, findsAtLeastNWidgets(1));

    final safeAreaWidget = tester.widget<SafeArea>(safeAreaFinder.first);
    expect(safeAreaWidget.top, isFalse);
    expect(safeAreaWidget.bottom, isTrue);
  });
}
