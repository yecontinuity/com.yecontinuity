import 'package:json_annotation/json_annotation.dart';

part 'chat.g.dart';

/// Uma conversa da listagem (`GET /api/chats`).
@JsonSerializable()
class Chat {
  const Chat({
    required this.id,
    required this.lastContent,
    required this.lastSender,
    required this.lastSenderId,
    required this.members,
    required this.chatWith,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.isRead,
    this.isOnline,
  });

  final String id;

  @JsonKey(defaultValue: '')
  final String lastContent;

  @JsonKey(defaultValue: '')
  final String lastSender;

  @JsonKey(defaultValue: '')
  final String lastSenderId;

  @JsonKey(defaultValue: <String>[])
  final List<String> members;

  /// Nome da outra pessoa da conversa.
  @JsonKey(defaultValue: '')
  final String chatWith;

  final String? imageUrl;

  @JsonKey(defaultValue: '')
  final String createdAt;

  /// Já vem formatado pela API (ex.: "há um mês").
  @JsonKey(defaultValue: '')
  final String updatedAt;

  @JsonKey(defaultValue: true)
  final bool isRead;

  /// A API ainda não envia este campo. Enquanto for `null`,
  /// o indicador de online não aparece.
  final bool? isOnline;

  factory Chat.fromJson(Map<String, dynamic> json) => _$ChatFromJson(json);

  Map<String, dynamic> toJson() => _$ChatToJson(this);

  Chat copyWith({
    String? lastContent,
    String? lastSender,
    String? lastSenderId,
    String? updatedAt,
    bool? isRead,
    bool? isOnline,
  }) {
    return Chat(
      id: id,
      lastContent: lastContent ?? this.lastContent,
      lastSender: lastSender ?? this.lastSender,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      members: members,
      chatWith: chatWith,
      imageUrl: imageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isRead: isRead ?? this.isRead,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  /// Mesma regra da versão web: só conta como não lida se a última
  /// mensagem foi enviada pela outra pessoa.
  bool isUnreadFor(String? myUserId) =>
      !isRead && lastSenderId.isNotEmpty && lastSenderId != myUserId;

  /// A API devolve `no-image.png` quando o utilizador não tem foto.
  bool get hasImage {
    final url = imageUrl;
    return url != null && url.isNotEmpty && !url.endsWith('no-image.png');
  }
}
