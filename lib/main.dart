import 'package:flutter/material.dart';

void main() => runApp(const UnioApp());

const languages = <String, String>{
  'ru': 'Русский',
  'en': 'English',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
};

class UnioApp extends StatefulWidget {
  const UnioApp({super.key});
  @override
  State<UnioApp> createState() => _UnioAppState();
}

class _UnioAppState extends State<UnioApp> {
  String language = 'ru';

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'UNIO',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5548E8)),
          useMaterial3: true,
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('UNIO')),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Icon(Icons.translate, size: 72, color: Color(0xFF5548E8)),
                  const SizedBox(height: 20),
                  const Text('Anyone. Any language.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Выберите язык интерфейса / Choose your language',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    value: language,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Language',
                    ),
                    items: languages.entries
                        .map((entry) => DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => language = value);
                    },
                  ),
                  const SizedBox(height: 24),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'UNIO Alpha 0.0.1\n\n'
                        'This is a UI prototype. Real messaging, accounts and '
                        'translation are not connected yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
