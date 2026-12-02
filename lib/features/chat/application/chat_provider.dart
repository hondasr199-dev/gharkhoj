import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/demo_seeds.dart';
import '../domain/chat.dart';

/// Chat store (wireframes S22–S23) with a canned auto-reply so the demo
/// conversation feels alive. Realtime (Supabase channels, presence, outbox)
/// lands in sprint 4 — spec §8.4.
class ChatsController extends Notifier<List<Conversation>> {
  static const _replies = [
    'Thanks! Let me check and get back to you shortly.',
    'Sure — does Saturday 11:00 AM work for a viewing?',
    'The owner is available for visits this weekend.',
    'Price is slightly negotiable for a serious buyer.',
    'I can share the floorplan and video tour on WhatsApp.',
  ];

  final List<Timer> _timers = [];

  @override
  List<Conversation> build() {
    ref.onDispose(() {
      for (final t in _timers) {
        t.cancel();
      }
    });
    return seedConversations();
  }

  Conversation? byId(String id) {
    for (final c in state) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Returns the conversation id for a property + counterpart, creating one
  /// (with an opening message from me) when it doesn't exist yet — the
  /// inquiry flow (wireframes F3).
  String startConversation({
    String? propertyId,
    String? propertyTitle,
    required String counterpartName,
  }) {
    for (final c in state) {
      if (c.propertyId == propertyId && c.counterpartName == counterpartName) {
        return c.id;
      }
    }
    final conv = Conversation(
      id: 'c${DateTime.now().millisecondsSinceEpoch}',
      counterpartName: counterpartName,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
    );
    conv.messages.add(
      Message(
        id: '${conv.id}m0',
        senderIsMe: true,
        senderName: 'You',
        body: propertyTitle == null
            ? 'Hello! I\'m interested — is this available?'
            : 'Hi, I\'m interested in "$propertyTitle". Is it available?',
        at: DateTime.now(),
      ),
    );
    state = [conv, ...state];
    _scheduleReply(conv);
    return conv.id;
  }

  void send(String conversationId, String body) {
    final conv = byId(conversationId);
    if (conv == null || body.trim().isEmpty) return;
    conv.messages.add(
      Message(
        id: '${conv.id}m${conv.messages.length}',
        senderIsMe: true,
        senderName: 'You',
        body: body.trim(),
        at: DateTime.now(),
      ),
    );
    conv.unreadCount = 0;
    state = List.of(state);
    _scheduleReply(conv);
  }

  void markRead(String conversationId) {
    final conv = byId(conversationId);
    if (conv == null || conv.unreadCount == 0) return;
    conv.unreadCount = 0;
    state = List.of(state);
  }

  void _scheduleReply(Conversation conv) {
    final reply = _replies[conv.messages.length % _replies.length];
    _timers.add(Timer(const Duration(milliseconds: 1100), () {
      conv.typing = true;
      state = List.of(state);
    }));
    _timers.add(Timer(const Duration(milliseconds: 2800), () {
      conv.typing = false;
      conv.messages.add(
        Message(
          id: '${conv.id}m${conv.messages.length}',
          senderIsMe: false,
          senderName: conv.counterpartName,
          body: reply,
          at: DateTime.now(),
        ),
      );
      state = List.of(state);
    }));
  }
}

final chatsProvider =
    NotifierProvider<ChatsController, List<Conversation>>(ChatsController.new);
