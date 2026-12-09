import 'package:flutter_test/flutter_test.dart';
import 'package:week2_first_app/main.dart';

void main() {
  testWidgets('내가 바꾼 문구가 화면에 보인다', (tester) async {
    await tester.pumpWidget(const FirstApp());
    expect(find.textContaining('안녕하세요, 홍준화입니다!'), findsOneWidget);
  });
}
