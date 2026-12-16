import 'package:flutter_test/flutter_test.dart';
import 'package:unio/main.dart';
void main(){
 test('chat ID is independent of participant order',(){expect(chatId('a','b'),chatId('b','a'));});
 test('message validation',(){expect(validMessage('  '),false);expect(validMessage('Hallo'),true);expect(validMessage(List.filled(4001,'x').join()),false);});
 test('15 supported language choices',(){expect(languages.length,15);});
 testWidgets('missing configuration is explicit',(tester) async{
  await tester.pumpWidget(const UnioApp(configured:false));
  expect(find.textContaining('только локальные данные'),findsOneWidget);
  expect(find.text('Чаты'),findsOneWidget);
  await tester.tap(find.text('Профиль'));
  await tester.pumpAndSettle();
  expect(find.text('Open Graph Lab'),findsOneWidget);
 });
}
