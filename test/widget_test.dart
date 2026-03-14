import 'package:flutter_test/flutter_test.dart';
import 'package:instagram_feed/main.dart';

void main() {
  testWidgets('App loads and shows Instagram title', (WidgetTester tester) async {
    await tester.pumpWidget(const InstagramFeedApp());
    expect(find.text('Instagram'), findsOneWidget);
  });
}
