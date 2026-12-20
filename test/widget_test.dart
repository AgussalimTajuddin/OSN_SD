import 'package:flutter_test/flutter_test.dart';
import 'package:media_ajar_osk_sd/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App shows OSN year choices', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const OsnLearningApp());

    expect(find.text('Ayo Belajar Matematika SD'), findsOneWidget);
    expect(find.text('OSN SD 2023'), findsOneWidget);
    expect(find.text('OSN SD 2026'), findsOneWidget);
    expect(find.text('Halaman Admin'), findsOneWidget);
  });

  testWidgets('OSN 2026 opens the 30 built-in questions', (tester) async {
    SharedPreferences.setMockInitialValues({'osn_questions_2026': '[]'});
    await tester.pumpWidget(const OsnLearningApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('OSN SD 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Ayo Belajar OSN SD'), findsOneWidget);
    expect(find.text('Matematika • OSK 2026'), findsOneWidget);
    expect(find.textContaining('Soal 1'), findsWidgets);
  });

  testWidgets('Admin upload screen opens and shows file button', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const OsnLearningApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Halaman Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Ruang Admin Ceria'), findsOneWidget);
    expect(find.textContaining('Pilih file'), findsOneWidget);
  });
}
