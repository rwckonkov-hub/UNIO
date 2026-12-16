import 'dart:async';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'unio_cards.dart';
import 'unio_graph.dart';

class SerenityDemo extends StatefulWidget {
  const SerenityDemo({super.key});
  @override
  State<SerenityDemo> createState() => _SerenityDemoState();
}
class _SerenityDemoState extends State<SerenityDemo> {
  int tab = 0;
  String lang = 'ru';
  final people = ['Anna', 'Kenji', 'Sofia'];
  final messages = <String, List<DemoMessage>>{};
  final selected = <CardKind, String>{};
  String label(String ru, String en) => lang == 'ru' ? ru : en;
  void openChat(String name) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) =>
      _DemoChat(name: name, messages: messages.putIfAbsent(name, () => []), lang: lang)
    )).then((_) { if (mounted) setState(() {}); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('U N I O  •  Serenity'), backgroundColor: Colors.transparent),
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFF7F9FF), Color(0xFFE9F5F2)])),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text(label('Демонстрация • только локальные данные', 'Firebase is not configured. Messaging is unavailable.')),
        const SizedBox(height: 16),
        if (tab == 0 || tab == 2) ...[
          Text(tab == 0 ? label('Сообщения','Messages') : label('Контакты','Contacts'),
            style: Theme.of(context).textTheme.headlineSmall),
          for (final name in people) Card(
            color: Colors.white.withValues(alpha: .75), elevation: 0,
            child: ListTile(leading: CircleAvatar(child: Text(name[0])),
              title: Text(name), subtitle: Text(messages[name]?.lastOrNull?.text ?? label('Демо-контакт','Demo contact')),
              trailing: const Icon(Icons.chevron_right), onTap: () => openChat(name))),
          if (tab == 2) OutlinedButton(onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const GraphLab())), child: const Text('UNIO Graph')),
        ],
        if (tab == 1) ...[
          Text(label('Карточки','Cards'), style: Theme.of(context).textTheme.headlineSmall),
          for (final kind in CardKind.values) UnioCard(kind: kind, lang: lang,
            selected: selected[kind], onAction: (a) => setState(() => selected[kind] = a)),
        ],
        if (tab == 3) ...[
          Text(label('Мой профиль','My profile'), style: Theme.of(context).textTheme.headlineSmall),
          ListTile(leading: const CircleAvatar(child: Text('U')), title: const Text('UNIO Demo')),
          DropdownButton<String>(value: lang, isExpanded: true,
            items: const [DropdownMenuItem(value: 'ru', child: Text('Русский')),
              DropdownMenuItem(value: 'en', child: Text('English'))],
            onChanged: (v) { if (v != null) setState(() => lang = v); }),
          Text(label('Данные не отправляются. Шифрование реальной переписки ещё не реализовано.',
            'No data is sent. Live message encryption is not implemented.')),
          OutlinedButton(onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const GraphLab())), child: const Text('Open Graph Lab')),
          OutlinedButton(onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CardsPreview())), child: const Text('Open Cards Lab')),
        ],
      ]),
    ),
    bottomNavigationBar: NavigationBar(selectedIndex: tab,
      onDestinationSelected: (i) => setState(() => tab = i),
      destinations: [
        NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), label: label('Чаты','Chats')),
        NavigationDestination(icon: const Icon(Icons.dashboard_outlined), label: label('Карточки','Cards')),
        NavigationDestination(icon: const Icon(Icons.people_outline), label: label('Контакты','Contacts')),
        NavigationDestination(icon: const Icon(Icons.person_outline), label: label('Профиль','Profile')),
      ]),
  );
}
class DemoMessage {
  DemoMessage(this.text, {this.kind, this.bytes, this.mediaType, DateTime? sendAt, this.ttl})
    : sendAt = sendAt ?? DateTime.now();
  String text;
  final CardKind? kind;
  final Uint8List? bytes;
  final String? mediaType;
  DateTime sendAt;
  Duration? ttl;
  bool edited = false;
  bool pending(DateTime now) => now.isBefore(sendAt);
  bool expired(DateTime now) => ttl != null && !now.isBefore(sendAt.add(ttl!));
}

class _DemoChat extends StatefulWidget {
  const _DemoChat({required this.name, required this.messages, required this.lang});
  final String name, lang;
  final List<DemoMessage> messages;
  @override
  State<_DemoChat> createState() => _DemoChatState();
}
class _DemoChatState extends State<_DemoChat> {
  final input = TextEditingController();
  Timer? ticker;
  Duration? ttl;
  bool picking = false;
  String l(String ru, String en) => widget.lang == 'ru' ? ru : en;
  @override
  void initState() {
    super.initState();
    tick();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }
  void tick() {
    if (!mounted) return;
    setState(() => widget.messages.removeWhere((m) => m.expired(DateTime.now())));
  }
  @override
  void dispose() { ticker?.cancel(); input.dispose(); super.dispose(); }
  void send({DateTime? at}) {
    final text = input.text.trim();
    if (text.isEmpty || text.length > 4000) return;
    setState(() { widget.messages.add(DemoMessage(text, sendAt: at, ttl: ttl)); input.clear(); });
  }
  Future<void> schedule() async {
    if (input.text.trim().isEmpty) return;
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 365)));
    if (!mounted || date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 2))));
    if (!mounted || time == null) return;
    final at = DateTime(date.year,date.month,date.day,time.hour,time.minute);
    if (!at.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l('Выберите будущее время','Choose a future time'))));
      return;
    }
    send(at: at);
  }
  Future<void> cards() async {
    final kind = await showModalBottomSheet<CardKind>(context: context, builder: (ctx) => SafeArea(child: ListView(
      shrinkWrap: true, children: [for (final k in CardKind.values) ListTile(
        leading: Icon(specs[k]!.icon,color:specs[k]!.color), title: Text(specs[k]!.label(widget.lang)),
        onTap: () => Navigator.pop(ctx,k))])));
    if (mounted && kind != null) setState(() => widget.messages.add(DemoMessage(specs[kind]!.label(widget.lang),kind:kind,ttl:ttl)));
  }
  Future<void> attach(FileType type, String media) async {
    if (picking) return;
    setState(() => picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(type:type,withData:true);
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.size > 10 * 1024 * 1024 || file.bytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(l('Лимит демо: 10 МБ','Demo limit: 10 MB'))));
        return;
      }
      setState(() => widget.messages.add(DemoMessage(file.name,bytes:file.bytes,mediaType:media,ttl:ttl)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(l('Не удалось открыть файл','Could not open file'))));
    } finally { if (mounted) setState(() => picking = false); }
  }
  Future<void> edit(DemoMessage m) async {
    String draft = m.text;
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l('Редактировать','Edit')),
      content: TextFormField(initialValue:m.text,maxLength:4000,onChanged:(v)=>draft=v),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l('Отмена','Cancel'))),
        TextButton(onPressed: () => Navigator.pop(ctx,draft.trim()), child: const Text('OK'))]));
    if (mounted && widget.messages.contains(m) && result != null && result.isNotEmpty && result.length <= 4000) {
      setState(() {m.text=result;m.edited=true;});
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.name)),
    body: SafeArea(child: Column(children: [
      Text(l('Локальное демо • без сети','Local demo • no network')),
      Expanded(child: ListView(padding: const EdgeInsets.all(16),children:[
        for(final m in widget.messages) Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          if(m.kind!=null) UnioCard(kind:m.kind!,lang:widget.lang),
          if(m.mediaType=='photo' && m.bytes!=null) Image.memory(m.bytes!,height:160,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)),
          if(m.mediaType=='video') const Icon(Icons.video_file,size:40),
          if(m.mediaType=='audio') const Icon(Icons.audio_file,size:40),
          if(m.kind==null) Text(m.text),
          Row(children:[Expanded(child:Text(m.pending(DateTime.now()) ? '${l('Запланировано','Scheduled')}: ${m.sendAt.toLocal().toString().substring(0,16)}' : l('Локально','Local') + (m.edited?' • ${l('изменено','edited')}':'') + (m.ttl!=null?' • ${l('автоудаление','expires')}':''))),
          PopupMenuButton<String>(onSelected:(v){if(v=='edit'){edit(m);}else if(v=='now'){setState(()=>m.sendAt=DateTime.now());}else{setState(()=>widget.messages.remove(m));}},
          itemBuilder:(_)=>[if(m.kind==null && m.mediaType==null) PopupMenuItem(value:'edit',child:Text(l('Редактировать','Edit'))),
          if(m.pending(DateTime.now())) PopupMenuItem(value:'now',child:Text(l('Отправить сейчас','Send now'))),
          PopupMenuItem(value:'delete',child:Text(l('Удалить / отменить','Delete / cancel')))])]),
        ]))),
      ])),
      Wrap(spacing:4,children:[
        IconButton(onPressed:cards,icon:const Icon(Icons.dashboard_outlined),tooltip:l('Карточка','Card')),
        IconButton(onPressed:picking?null:()=>attach(FileType.image,'photo'),icon:const Icon(Icons.image_outlined),tooltip:l('Фото','Photo')),
        IconButton(onPressed:picking?null:()=>attach(FileType.video,'video'),icon:const Icon(Icons.video_file_outlined),tooltip:l('Видео','Video')),
        IconButton(onPressed:picking?null:()=>attach(FileType.audio,'audio'),icon:const Icon(Icons.audio_file_outlined),tooltip:l('Аудиофайл','Audio file')),
        PopupMenuButton<int>(icon:Icon(Icons.timer_outlined,color:ttl==null?null:Theme.of(context).colorScheme.primary),tooltip:l('Автоудаление новых сообщений','Expiry for new messages'),onSelected:(v)=>setState(()=>ttl=v==0?null:Duration(seconds:v)),itemBuilder:(_)=>[
          PopupMenuItem(value:0,child:Text(l('Выключено','Off'))),const PopupMenuItem(value:30,child:Text('30 s')),const PopupMenuItem(value:60,child:Text('1 min')),const PopupMenuItem(value:3600,child:Text('1 h'))]),
      ]),
      Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: input, maxLength: 4000,
          decoration: InputDecoration(hintText:l('Сообщение','Message')))),
        IconButton(onPressed:schedule,icon:const Icon(Icons.schedule),tooltip:l('Отложить','Schedule')),
        IconButton(onPressed:()=>send(), icon: const Icon(Icons.send),tooltip:l('Отправить','Send')),
      ])),
    ])));
}
