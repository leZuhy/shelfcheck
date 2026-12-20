import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';

/// Pregled kašnjenja: najduže kašnjenje na vrhu, podsjetnik jednim dodirom.
class OverdueScreen extends StatelessWidget {
  const OverdueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final loans = store.overdueLoans;
        if (loans.isEmpty) {
          return const EmptyState(
            icon: Icons.task_alt,
            title: 'Nema kašnjenja',
            message: 'Sve posuđene knjige su u roku.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: loans.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final l = loans[i];
            final book = store.bookById(l.bookId);
            final member = store.memberById(l.memberId);
            final daysLate = -daysUntil(l.dueDate);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    BookCover(book: book, width: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(book.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('${member.fullName} · ${member.cardNumber}',
                              style: const TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 6),
                          StatusPill(
                            icon: Icons.warning_amber_rounded,
                            text: 'Kasni $daysLate ${dayWord(daysLate)}',
                            color: AppColors.danger,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Pošalji podsjetnik',
                      onPressed: () {
                        store.sendReminder(l.id);
                        showResult(
                            context,
                            ActionResult(true,
                                'Podsjetnik poslan: ${member.fullName}.'));
                      },
                      icon: const Icon(Icons.notifications_active_outlined),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
