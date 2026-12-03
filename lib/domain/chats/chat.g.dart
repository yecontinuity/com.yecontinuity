// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Chat _$ChatFromJson(Map<String, dynamic> json) => Chat(
  id: json['id'] as String,
  lastContent: json['lastContent'] as String? ?? '',
  lastSender: json['lastSender'] as String? ?? '',
  lastSenderId: json['lastSenderId'] as String? ?? '',
  members:
      (json['members'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
  chatWith: json['chatWith'] as String? ?? '',
  imageUrl: json['imageUrl'] as String?,
  createdAt: json['createdAt'] as String? ?? '',
  updatedAt: json['updatedAt'] as String? ?? '',
  isRead: json['isRead'] as bool? ?? true,
  isOnline: json['isOnline'] as bool?,
);

Map<String, dynamic> _$ChatToJson(Chat instance) => <String, dynamic>{
  'id': instance.id,
  'lastContent': instance.lastContent,
  'lastSender': instance.lastSender,
  'lastSenderId': instance.lastSenderId,
  'members': instance.members,
  'chatWith': instance.chatWith,
  'imageUrl': instance.imageUrl,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
  'isRead': instance.isRead,
  'isOnline': instance.isOnline,
};
