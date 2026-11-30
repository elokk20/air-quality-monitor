import 'package:flutter_test/flutter_test.dart';
import 'package:air_quality_monitor/main.dart';

void main() {
  testWidgets('AETHER dashboard tampil dengan benar', (WidgetTester tester) async {
    await tester.pumpWidget(const AetherApp());

    expect(find.text('AETHER'), findsOneWidget);
    expect(find.textContaining('Halo, selamat datang! '), findsOneWidget);
    expect(find.text('KUALITAS UDARA TERKINI'), findsOneWidget);
  });
}
