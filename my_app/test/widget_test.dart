import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:my_app/cart_model.dart';
import 'package:my_app/main.dart';

void main() {
  test('CartModel discount rules', () {
    final cart = CartModel();
    cart.add(const Product('Book', 30, 'x'));
    cart.add(const Product('Headphones', 80, 'x'));
    expect(cart.subtotal, 110.0);
    expect(cart.discountRate, 0.10);
    expect(cart.discountAmount, closeTo(11.0, 0.001));
    expect(cart.total, closeTo(99.0, 0.001)); // Task 1: 110 * 0.9

    cart.add(const Product('Bag', 45, 'x'));
    expect(cart.total, closeTo(139.5, 0.001)); // 155 * 0.9

    cart.remove(const Product('Bag', 45, 'x'));
    cart.remove(const Product('Headphones', 80, 'x'));
    expect(cart.total, 30.0); // no discount
    expect(cart.discountRate, 0.0);

    final exactly100 = CartModel();
    exactly100.add(const Product('A', 100, 'x'));
    expect(exactly100.total, 100.0); // rule is > 100

    final big = CartModel();
    big.add(const Product('A', 120, 'x'));
    big.add(const Product('B', 80, 'x'));
    expect(big.total, closeTo(160.0, 0.001)); // Task 2: 200 * 0.8
  });

  testWidgets('Cart count updates live', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CartModel(),
        child: const MyApp(),
      ),
    );

    expect(find.text('Cart (0)'), findsOneWidget);
    await tester.tap(find.text('Add').first);
    await tester.pump();
    expect(find.text('Cart (1)'), findsOneWidget);
  });
}
