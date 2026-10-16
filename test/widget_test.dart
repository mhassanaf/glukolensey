import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:diabetes_app/main.dart';
import 'package:diabetes_app/providers/app_state.dart';

void main() {
  testWidgets('GlukoLensApp smoke test loads auth screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const GlukoLensApp(),
      ),
    );

    // Verify app brand loads cleanly
    expect(find.text('GlukoLens'), findsOneWidget);
  });
}
