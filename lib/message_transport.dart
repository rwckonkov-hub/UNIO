/// Transport-neutral foundation. This is not a cryptographic implementation.
class MessageEnvelope {
  MessageEnvelope({required this.id, required this.sender, required this.text}) {
    if (id.isEmpty || sender.isEmpty || text.trim().isEmpty || text.length > 4000) {
      throw ArgumentError('Invalid message envelope');
    }
  }
  final String id;
  final String sender;
  final String text;
}

/// Completion means accepted by transport, not delivered to recipient.
abstract interface class MessageTransport {
  Future<void> submit(MessageEnvelope message);
}
