// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: json['id'] as String,
  senderId: json['senderId'] as String? ?? '',
  senderName: json['senderName'] as String? ?? '',
  receiverId: json['receiverId'] as String? ?? '',
  receiverName: json['receiverName'] as String? ?? '',
  content: json['content'] as String? ?? '',
  conversationId: json['conversationId'] as String? ?? '',
  sentAt: json['sentAt'] as String? ?? '',
  isRead: json['isRead'] as bool? ?? false,
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'senderId': instance.senderId,
      'senderName': instance.senderName,
      'receiverId': instance.receiverId,
      'receiverName': instance.receiverName,
      'content': instance.content,
      'conversationId': instance.conversationId,
      'sentAt': instance.sentAt,
      'isRead': instance.isRead,
    };

ChatWith _$ChatWithFromJson(Map<String, dynamic> json) => ChatWith(
  userId: json['userId'] as String? ?? '',
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$ChatWithToJson(ChatWith instance) => <String, dynamic>{
  'userId': instance.userId,
  'name': instance.name,
};

ChatMessagesPage _$ChatMessagesPageFromJson(Map<String, dynamic> json) =>
    ChatMessagesPage(
      chatWith: ChatWith.fromJson(json['chatWith'] as Map<String, dynamic>),
      messages:
          (json['messages'] as List<dynamic>?)
              ?.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      cursor: json['cursor'] as String?,
      hasMore: json['hasMore'] as bool? ?? false,
    );

Map<String, dynamic> _$ChatMessagesPageToJson(ChatMessagesPage instance) =>
    <String, dynamic>{
      'chatWith': instance.chatWith.toJson(),
      'messages': instance.messages.map((e) => e.toJson()).toList(),
      'cursor': instance.cursor,
      'hasMore': instance.hasMore,
    };
