import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'book_detail_screen.dart';

/// HTA 3.1 i 4.2: obavijesti (spremno za preuzimanje, podsjetnik na rok...).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.sortedNotifications;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Obavijesti'),
            actions: [
              if (store.unreadCount > 0)
                TextButton(
                  onPressed: store.markAllRead,
                  child: const Text('Označi sve'),
                ),
            ],
          ),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none,
                  title: 'Nema obavijesti',
                  message: 'Ovdje stižu podsjetnici i poruke o tvojim knjigama.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final n = items[i];
                    final (icon, color) = _style(n.kind);
                    return Card(
                      color: n.read ? Colors.white : const Color(0xFFF1F6F3),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        leading: CircleAvatar(
                          backgroundColor: color.withAlpha(30),
                          child: Icon(icon, color: color),
                        ),
                        title: Text(n.title,
                            style: TextStyle(
                                fontWeight:
                                    n.read ? FontWeight.w500 : FontWeight.w700)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${n.body}\n${timeAgo(n.time)}'),
                        ),
                        isThreeLine: true,
                        trailing: n.read
                            ? null
                            : const Icon(Icons.circle,
                                size: 10, color: AppColors.primary),
                        onTap: () {
                          store.markRead(n.id);
                          if (n.bookId != null) {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) =>
                                    BookDetailScreen(bookId: n.bookId!)));
                          }
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  (IconData, Color) _style(NotificationKind kind) {
    switch (kind) {
      case NotificationKind.ready:
        return (Icons.inventory_2_outlined, AppColors.available);
      case NotificationKind.reminder:
        return (Icons.alarm, AppColors.waiting);
      case NotificationKind.returned:
        return (Icons.assignment_turned_in_outlined, AppColors.primary);
      case NotificationKind.suggestion:
        return (Icons.lightbulb_outline, AppColors.accent);
      case NotificationKind.info:
        return (Icons.info_outline, AppColors.primary);
    }
  }
}
