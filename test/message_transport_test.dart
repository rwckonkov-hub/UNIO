import 'package:flutter_test/flutter_test.dart';
import 'package:unio/message_transport.dart';

void main() {
  test('envelope retains stable identifier and original text', () {
    final message = MessageEnvelope(id: 'm1', sender: 'u1', text: 'Привет');
    expect(message.id, 'm1');
    expect(message.text, 'Привет');
  });
  test('invalid envelope is rejected', () {
    expect(() => MessageEnvelope(id: '', sender: 'u1', text: 'hi'), throwsArgumentError);
    expect(() => MessageEnvelope(id: 'm1', sender: 'u1', text: '  '), throwsArgumentError);
  });
}
