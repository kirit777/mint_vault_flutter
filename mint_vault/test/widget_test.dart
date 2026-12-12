import 'package:flutter_test/flutter_test.dart';
import 'package:mint_vault/app.dart';

void main() {
  testWidgets('MintVaultApp renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MintVaultApp());
    expect(find.text('MintVault'), findsOneWidget);
  });
}