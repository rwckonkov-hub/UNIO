import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum CardKind { greeting, meeting, location, decision, help }

class CardSpec {
  const CardSpec(this.icon,this.color,this.en,this.ru,this.de,this.actions);
  final IconData icon;
  final Color color;
  final String en,ru,de;
  final List<String> actions;
  String label(String lang)=>lang=='ru'?ru:lang=='de'?de:en;
}
const specs = {
 CardKind.greeting: CardSpec(Icons.waving_hand_rounded,Color(0xFF087F8C),'Hello','Привет','Hallo',['hello']),
 CardKind.meeting: CardSpec(Icons.calendar_month_rounded,Color(0xFF635BFF),'Meeting','Встреча','Treffen',['accept','later','decline']),
 CardKind.location: CardSpec(Icons.location_on_rounded,Color(0xFF087BC1),'Location','Место','Ort',['accept','question']),
 CardKind.decision: CardSpec(Icons.how_to_vote_rounded,Color(0xFF946000),'Decision','Выбор','Entscheidung',['accept','decline','question']),
 CardKind.help: CardSpec(Icons.support_rounded,Color(0xFFD43D60),'Help','Помощь','Hilfe',['help','question']),
};
const signs = <String,IconData>{'hello':Icons.waving_hand_rounded,'accept':Icons.check_rounded,'later':Icons.schedule_rounded,'decline':Icons.close_rounded,'question':Icons.question_mark_rounded,'help':Icons.volunteer_activism_rounded};
const signLabels = <String,List<String>>{'hello':['Say hello','Поздороваться','Grüßen'],'accept':['Confirm','Подтвердить','Bestätigen'],'later':['Suggest later','Предложить позже','Später vorschlagen'],'decline':['Decline','Отклонить','Ablehnen'],'question':['Ask','Уточнить','Nachfragen'],'help':['Offer help','Предложить помощь','Hilfe anbieten']};
String signLabel(String action,String lang)=>signLabels[action]![lang=='ru'?1:lang=='de'?2:0];
CardKind? parseKind(Object? value){for(final kind in CardKind.values){if(kind.name==value)return kind;}return null;}

class UnioCard extends StatelessWidget {
 const UnioCard({super.key,required this.kind,required this.lang,this.detail='',this.selected,this.onAction});
 final CardKind kind;
 final String lang,detail;
 final String? selected;
 final ValueChanged<String>? onAction;
 @override
 Widget build(BuildContext context){
  final spec=specs[kind]!;
  return Card(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:Padding(padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,children:[
   Container(width:64,height:64,decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[spec.color.withValues(alpha:.65),spec.color]),boxShadow:[BoxShadow(color:spec.color.withValues(alpha:.25),blurRadius:12,offset:const Offset(0,5))]),child:Icon(spec.icon,size:38,color:Colors.white)),
   const SizedBox(height:6),Text(spec.label(lang),style:Theme.of(context).textTheme.titleLarge),
   if(detail.isNotEmpty) Padding(padding:const EdgeInsets.all(8),child:Text(detail)),
   if(kind==CardKind.help) Text(lang=='ru'?'Не экстренная служба':lang=='de'?'Kein Notrufdienst':'Not an emergency service'),
   const SizedBox(height:8),
   Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:spec.actions.map((action){
    final active=selected==action;
    final label=signLabel(action,lang);
    final color=action=='decline'?const Color(0xFFB42340):action=='accept'?const Color(0xFF087B55):spec.color;
    return Column(mainAxisSize:MainAxisSize.min,children:[Semantics(selected:active,child:IconButton.filledTonal(
     style:IconButton.styleFrom(minimumSize:const Size(56,56),backgroundColor:active?color:color.withValues(alpha:.13),foregroundColor:active?Colors.white:color),
     onPressed:onAction==null?null:(){HapticFeedback.selectionClick();onAction!(action);},icon:Icon(signs[action],size:30),tooltip:label)),if(active) Text(label,style:TextStyle(color:color,fontWeight:FontWeight.w600))]);
   }).toList()),
  ])));
 }
}
class CardsPreview extends StatefulWidget {
 const CardsPreview({super.key});
 @override
 State<CardsPreview> createState()=>_CardsPreviewState();
}
class _CardsPreviewState extends State<CardsPreview>{
 String lang='en';
 final selected=<CardKind,String>{};
 @override
 Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(lang=='ru'?'UNIO • Карточки':lang=='de'?'UNIO • Karten':'UNIO • Cards Lab')),body:ListView(padding:const EdgeInsets.all(16),children:[
 Text(lang=='ru'?'Демонстрация • сообщения не отправляются':lang=='de'?'Vorschau • Keine Nachrichten werden gesendet':'Local preview • No messages are sent'),
 DropdownButton<String>(value:lang,items:const [DropdownMenuItem(value:'en',child:Text('English')),DropdownMenuItem(value:'ru',child:Text('Русский')),DropdownMenuItem(value:'de',child:Text('Deutsch'))],onChanged:(v){if(v!=null)setState(()=>lang=v);}),
 for(final kind in CardKind.values) UnioCard(kind:kind,lang:lang,selected:selected[kind],onAction:(a)=>setState(()=>selected[kind]=a)),
 ]));
}
