import 'package:json_annotation/json_annotation.dart';

part 'chat_message.g.dart';

/// Uma mensagem de uma conversa.
///
/// Vem de `GET /api/chats/{id}/messages` e do evento SignalR `ReceiveMessage`.
@JsonSerializable()
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.receiverName,
    required this.content,
    required this.conversationId,
    required this.sentAt,
    required this.isRead,
  });

  final String id;

  @JsonKey(defaultValue: '')
  final String senderId;

  @JsonKey(defaultValue: '')
  final String senderName;

  @JsonKey(defaultValue: '')
  final String receiverId;

  @JsonKey(defaultValue: '')
  final String receiverName;

  @JsonKey(defaultValue: '')
  final String content;

  @JsonKey(defaultValue: '')
  final String conversationId;

  /// A API envia já formatado (ex.: "há um ano"). As mensagens que chegam
  /// pelo SignalR podem vir em ISO 8601.
  @JsonKey(defaultValue: '')
  final String sentAt;

  @JsonKey(defaultValue: false)
  final bool isRead;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);
}

/// A outra pessoa da conversa.
@JsonSerializable()
class ChatWith {
  const ChatWith({required this.userId, required this.name});

  @JsonKey(defaultValue: '')
  final String userId;

  @JsonKey(defaultValue: '')
  final String name;

  factory ChatWith.fromJson(Map<String, dynamic> json) =>
      _$ChatWithFromJson(json);

  Map<String, dynamic> toJson() => _$ChatWithToJson(this);
}

/// Resposta de `GET /api/chats/{id}/messages` (paginação por cursor).
@JsonSerializable(explicitToJson: true)
class ChatMessagesPage {
  const ChatMessagesPage({
    required this.chatWith,
    required this.messages,
    required this.cursor,
    required this.hasMore,
  });

  final ChatWith chatWith;

  /// Da mais antiga para a mais recente.
  @JsonKey(defaultValue: <ChatMessage>[])
  final List<ChatMessage> messages;

  final String? cursor;

  @JsonKey(defaultValue: false)
  final bool hasMore;

  factory ChatMessagesPage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessagesPageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessagesPageToJson(this);
}
