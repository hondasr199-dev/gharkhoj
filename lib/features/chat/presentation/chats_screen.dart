import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/utils/time_ago.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/chat_provider.dart';
import '../domain/chat.dart';

/// Wireframes S22 — Chats inbox.
class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(chatsProvider);
    final unreadTotal =
        conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          if (unreadTotal > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Badge.count(count: unreadTotal),
              ),
            ),
        ],
      ),
      body: conversations.isEmpty
          ? const EmptyState(
              icon: Icons.chat_bubble_outline,
              title: 'No conversations yet',
              body: 'Inquire on a listing or tap Chat on a property to start '
                  'talking. Realtime sync lands in sprint 4.',
            )
          : ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, thickness: 1, color: AppColors.border),
              itemBuilder: (context, i) =>
                  _row(context, ref, conversations[i]),
            ),
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, Conversation c) {
    final last = c.lastMessage;
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      onTap: () {
        ref.read(chatsProvider.notifier).markRead(c.id);
        context.push('/chats/${c.id}');
      },
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: c.unreadCount > 0
            ? AppColors.primary
            : AppColors.chipBg,
        child: Text(
          c.initials,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color:
                c.unreadCount > 0 ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              c.counterpartName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    c.unreadCount > 0 ? FontWeight.w700 : FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          Text(
            last == null ? '' : timeAgo(last.at),
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.propertyTitle != null) ...[
            const SizedBox(height: 2),
            Text(
              c.propertyTitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primary2,
              ),
            ),
          ],
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  c.typing
                      ? 'typing…'
                      : last == null
                          ? 'Say hello 👋'
                          : '${last.senderIsMe ? 'You: ' : ''}${last.body}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: c.typing
                        ? AppColors.primary2
                        : AppColors.textMuted,
                    fontStyle: c.typing ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ),
              if (c.unreadCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${c.unreadCount}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
