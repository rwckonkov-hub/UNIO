import 'package:flutter/material.dart';

class ContactGraph {
  ContactGraph(this.edges);
  final Map<String, Set<String>> edges;
  Set<String> neighbors(String id) => edges[id] ?? <String>{};
  Set<String> mutual(String a, String b) =>
      neighbors(a).intersection(neighbors(b));
  List<List<String>> shortestPaths(String a, String b) {
    final queue = <List<String>>[[a]];
    final distance = <String, int>{a: 0};
    final result = <List<String>>[];
    while (queue.isNotEmpty) {
      final path = queue.removeAt(0);
      if (result.isNotEmpty && path.length > result.first.length) break;
      if (path.last == b) {
        result.add(path);
        if (result.length >= 100) break;
        continue;
      }
      for (final next in neighbors(path.last)) {
        final d = path.length;
        if ((distance[next] ?? d) < d) continue;
        distance[next] = d;
        queue.add([...path, next]);
      }
    }
    return result;
  }
}

class GraphLab extends StatefulWidget {
  const GraphLab({super.key});
  @override
  State<GraphLab> createState() => _GraphLabState();
}

class _GraphLabState extends State<GraphLab> {
  final graph = ContactGraph({
    'You': {'Anna', 'Kenji', 'Sofia'},
    'Anna': {'You', 'Alex', 'Sofia'},
    'Kenji': {'You', 'Alex'},
    'Sofia': {'You', 'Anna'},
    'Alex': {'Anna', 'Kenji'},
  });
  String target = 'Alex';
  bool pathsOnly = false;
  @override
  Widget build(BuildContext context) {
    final paths = graph.shortestPaths('You', target);
    final mutual = graph.mutual('You', target);
    return Scaffold(
      appBar: AppBar(title: const Text('UNIO Graph')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Local demo • fictional contacts only'),
        DropdownButton<String>(
          value: target,
          isExpanded: true,
          items: graph.edges.keys.where((id) => id != 'You').map(
            (id) => DropdownMenuItem(value: id, child: Text(id))).toList(),
          onChanged: (id) { if (id != null) setState(() => target = id); },
        ),
        SwitchListTile(title: const Text('Shortest paths only'),
          value: pathsOnly, onChanged: (v) => setState(() => pathsOnly = v)),
        AspectRatio(aspectRatio: 1.2, child: CustomPaint(
          painter: _GraphPainter(graph, paths, target, pathsOnly))),
        Wrap(spacing: 8, children: graph.edges.keys.where((id) => id != 'You')
          .map((id) => ChoiceChip(label: Text(id), selected: target == id,
            onSelected: (_) => setState(() => target = id))).toList()),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Mutual contacts: ${mutual.length}'),
            Text(mutual.isEmpty ? 'None' : mutual.join(', ')),
            Text('Shortest paths: ${paths.length}'),
            ...paths.map((p) => Text(p.join(' → '))),
          ]))),
      ]),
    );
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.graph, this.paths, this.target, this.pathsOnly);
  final ContactGraph graph;
  final List<List<String>> paths;
  final String target;
  final bool pathsOnly;
  @override
  void paint(Canvas canvas, Size size) {
    final points = {
      'You': Offset(size.width * .5, size.height * .15),
      'Anna': Offset(size.width * .18, size.height * .47),
      'Kenji': Offset(size.width * .82, size.height * .47),
      'Sofia': Offset(size.width * .5, size.height * .47),
      'Alex': Offset(size.width * .5, size.height * .82),
    };
    for (final a in graph.edges.keys) {
      for (final b in graph.neighbors(a)) {
        if (a.compareTo(b) >= 0) continue;
        final active = paths.any((p) {
          for (var i = 1; i < p.length; i++) {
            if ((p[i-1] == a && p[i] == b) || (p[i-1] == b && p[i] == a)) return true;
          }
          return false;
        });
        if (pathsOnly && !active) continue;
        canvas.drawLine(points[a]!, points[b]!, Paint()
          ..color = active ? const Color(0xFF559B8D) : const Color(0xFFB7C5DB)
          ..strokeWidth = active ? 3 : 1.5);
      }
    }
    for (final entry in points.entries) {
      final selected = entry.key == target;
      canvas.drawCircle(entry.value, 25, Paint()..color = selected
        ? const Color(0xFFD5E1FA) : const Color(0xFFE6F2EE));
      final text = TextPainter(text: TextSpan(text: entry.key,
        style: const TextStyle(color: Color(0xFF344158), fontSize: 12)),
        textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, entry.value - Offset(text.width / 2, text.height / 2));
    }
  }
  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) => true;
}
