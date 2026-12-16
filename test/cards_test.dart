import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unio/unio_cards.dart';
void main(){
 test('all five categories have valid actions',(){
  expect(specs.length,5);
  for(final spec in specs.values){for(final action in spec.actions){expect(signs.containsKey(action),true);}}
  expect(parseKind('meeting'),CardKind.meeting);
  expect(parseKind('unknown'),isNull);
 });
 testWidgets('meeting confirmation invokes callback',(tester) async{
  String? action;
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:UnioCard(kind:CardKind.meeting,lang:'ru',onAction:(v)=>action=v))));
  await tester.tap(find.byIcon(Icons.check_rounded));
  expect(action,'accept');
 });
}
