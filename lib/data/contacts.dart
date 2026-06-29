import 'package:flutter/material.dart';
import '../models/message.dart';

class ContactMeta {
  final String name;
  final List<Color> avatarColors; // gradient (single color = solid)
  final bool isOnline;

  const ContactMeta({
    required this.name,
    required this.avatarColors,
    this.isOnline = false,
  });

  /// First letter used for the avatar.
  String get initial => name.isNotEmpty ? name[0] : '?';
}

const Map<String, ContactMeta> contactMetadata = {
  'sally': ContactMeta(
    name: 'Sally',
    avatarColors: [Color(0xFFF472B6), Color(0xFF9333EA)],
    isOnline: true,
  ),
  'mom': ContactMeta(
    name: 'Mom',
    avatarColors: [Color(0xFF64748B)],
  ),
  'mark': ContactMeta(
    name: 'Mark',
    avatarColors: [Color(0xFF2563EB)],
  ),
  'pizza': ContactMeta(
    name: 'Pizza Palace',
    avatarColors: [Color(0xFFEF4444)],
  ),
};

/// The order contacts appear in the messages list.
const List<String> contactOrder = ['sally', 'mom', 'mark', 'pizza'];

Map<String, List<Message>> initialConversations() => {
      'sally': [
        const Message(
          id: 'init',
          sender: 'me',
          text: 'Hey Sally, are you free tonight?',
          timestamp: '10:42 PM',
        ),
      ],
      'mom': [
        const Message(
          id: 'm1',
          sender: 'other',
          text: "Don't forget to lock the door.",
          timestamp: '8:30 PM',
        ),
        const Message(
          id: 'm2',
          sender: 'me',
          text: "I won't, love you.",
          timestamp: '8:31 PM',
        ),
      ],
      'mark': [
        const Message(
          id: 'mk1',
          sender: 'me',
          text: 'Leg day tomorrow bro?',
          timestamp: 'Yesterday',
        ),
        const Message(
          id: 'mk2',
          sender: 'other',
          text: 'You know it. 6am sharp.',
          timestamp: 'Yesterday',
        ),
      ],
      'pizza': [
        const Message(
          id: 'p1',
          sender: 'other',
          text: 'Your order has been delivered!',
          timestamp: 'Friday',
        ),
      ],
    };
