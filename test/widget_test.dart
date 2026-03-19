import 'package:beeact_mobile/app/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, (methodCall) async {
      if (methodCall.method == 'read') {
        return null;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, null);
  });

  testWidgets('shows login screen when there is no saved session', (WidgetTester tester) async {
    await tester.pumpWidget(const BeeActApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Beekeeper'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
