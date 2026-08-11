import 'package:flutter_test/flutter_test.dart';
import 'package:resume_iq/app.dart';

void main() {
  testWidgets('ResumeAI launches with branded splash', (tester) async {
    await tester.pumpWidget(const ResumeIqApp(firebaseReady: false));
    expect(find.text('ResumeAI'), findsOneWidget);
    expect(find.text('Build a resume that gets noticed'), findsOneWidget);
  });
}
