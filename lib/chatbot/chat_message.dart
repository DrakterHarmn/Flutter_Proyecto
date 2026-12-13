/// Un mensaje del chat. `text` no es final: crece con cada trozo del stream.
class ChatMessage {
  ChatMessage(this.text, {required this.isUser, this.isError = false});

  String text;
  final bool isUser;
  bool isError;
}
