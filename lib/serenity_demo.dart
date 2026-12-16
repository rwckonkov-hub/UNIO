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
  final messages = <String, List<String>>{};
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
              title: Text(name), subtitle: Text(messages[name]?.lastOrNull ?? label('Демо-контакт','Demo contact')),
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
class _DemoChat extends StatefulWidget {
  const _DemoChat({required this.name, required this.messages, required this.lang});
  final String name, lang;
  final List<String> messages;
  @override
  State<_DemoChat> createState() => _DemoChatState();
}
class _DemoChatState extends State<_DemoChat> {
  final input = TextEditingController();
  @override
  void dispose() { input.dispose(); super.dispose(); }
  void send() {
    final text = input.text.trim();
    if (text.isEmpty || text.length > 4000) return;
    setState(() { widget.messages.add(text); input.clear(); });
  }
  Future<void> edit(int i) async {
    final controller = TextEditingController(text: widget.messages[i]);
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(widget.lang == 'ru' ? 'Редактировать' : 'Edit'),
      content: TextField(controller: controller, maxLength: 4000),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('OK'))]));
    controller.dispose();
    if (mounted && result != null && result.isNotEmpty && result.length <= 4000) {
      setState(() => widget.messages[i] = result);
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.name)),
    body: SafeArea(child: Column(children: [
      const Text('Local demo • no network'),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(16),
        itemCount: widget.messages.length, itemBuilder: (_, i) => Align(
          alignment: Alignment.centerRight, child: Card(child: ListTile(
            title: Text(widget.messages[i]), trailing: PopupMenuButton<String>(
              onSelected: (v) { if (v == 'edit') { edit(i); } else { setState(() => widget.messages.removeAt(i)); } },
              itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete'))])))))),
      Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: input, maxLength: 4000,
          decoration: InputDecoration(hintText: widget.lang == 'ru' ? 'Сообщение' : 'Message'))),
        IconButton(onPressed: send, icon: const Icon(Icons.send)),
      ])),
    ])));
}
