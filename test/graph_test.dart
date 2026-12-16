import 'package:flutter_test/flutter_test.dart';
import 'package:unio/unio_graph.dart';

void main() {
  final graph = ContactGraph({
    'a': {'b', 'c'}, 'b': {'a', 'd'}, 'c': {'a', 'd'}, 'd': {'b', 'c'}, 'e': <String>{},
  });
  test('two mutual contacts and two shortest paths', () {
    expect(graph.mutual('a', 'd'), {'b', 'c'});
    expect(graph.shortestPaths('a', 'd'), [['a','b','d'], ['a','c','d']]);
  });
  test('unreachable target', () {
    expect(graph.shortestPaths('a', 'e'), isEmpty);
  });
}
