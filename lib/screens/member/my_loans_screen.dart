import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'book_detail_screen.dart';
import 'member_shell.dart';

/// HTA 3 (preuzimanje) i HTA 4 (upravljanje posudbom): sve moje knjige na jednom mjestu.
class MyLoansScreen extends StatelessWidget {
  const MyLoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Moje knjige'),
        actions: memberAppBarActions(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final ready = store.myReservations(ReservationStatus.ready);
          final active = store.myActiveLoans();
          final waiting = store.myReservations(ReservationStatus.waiting);
          final history = store.myLoanHistory();

          if (ready.isEmpty && active.isEmpty && waiting.isEmpty && history.isEmpty) {
            return EmptyState(
              icon: Icons.auto_stories_outlined,
              title: 'Još nemaš knjiga',
              message: 'Pronađi knjigu u katalogu i rezerviši je.',
              action: FilledButton(
                onPressed: () => memberTab.value = 0,
                child: const Text('Otvori katalog'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              if (ready.isNotEmpty) ...[
                SectionTitle('Spremno za preuzimanje', count: ready.length),
                for (final r in ready) _ReadyCard(reservation: r),
              ],
              if (active.isNotEmpty) ...[
                SectionTitle('Posuđeno', count: active.length),
                for (final l in active) _LoanCard(loan: l),
              ],
              if (waiting.isNotEmpty) ...[
                SectionTitle('Na listi čekanja', count: waiting.length),
                for (final r in waiting) _WaitingCard(reservation: r),
              ],
              if (history.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Card(
                    child: ExpansionTile(
                      shape: const Border(),
                      leading: const Icon(Icons.history),
                      title: Text('Historija (${history.length})',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      children: [
                        for (final l in history)
                          ListTile(
                            dense: true,
                            title: Text(store.bookById(l.bookId).title),
                            subtitle: Text(
                                'Vraćeno ${formatDate(l.returnedAt!)}'
                                '${l.returnedAt!.isAfter(l.dueDate) ? ' · kasnilo' : ''}'),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReadyCard extends StatelessWidget {
  final Reservation reservation;
  const _ReadyCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final book = store.bookById(reservation.bookId);
    final left = daysUntil(reservation.readyUntil!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        color: const Color(0xFFEAF3EE),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BookRow(
                book: book,
                trailing: StatusPill(
                  icon: Icons.timer_outlined,
                  text: left <= 0 ? 'Zadnji dan' : 'Još $left ${dayWord(left)}',
                  color: left <= 1 ? AppColors.danger : AppColors.primary,
                ),
                subtitle: 'Čuva se do ${formatDate(reservation.readyUntil!)}',
              ),
              const SizedBox(height: 12),
              ButtonPair(
                secondary: OutlinedButton(
                  onPressed: () => cancelReservationFlow(context, reservation),
                  child: const Text('Otkaži'),
                ),
                primary: FilledButton.icon(
                  onPressed: () => memberTab.value = 3,
                  icon: const Icon(Icons.qr_code_2),
                  label: const Text('Prikaži kartu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  const _LoanCard({required this.loan});

  @override
  Widget build(BuildContext context) {
    final book = store.bookById(loan.bookId);
    final left = daysUntil(loan.dueDate);
    final overdue = store.isOverdue(loan);
    final soon = !overdue && left <= LibraryStore.reminderDaysBefore;
    final color = overdue
        ? AppColors.danger
        : soon
            ? AppColors.waiting
            : AppColors.available;
    final total = loan.dueDate.difference(loan.issuedAt).inDays;
    final used = DateTime.now().difference(loan.issuedAt).inDays;
    final progress = total <= 0 ? 1.0 : (used / total).clamp(0.0, 1.0).toDouble();
    final blockReason = store.extendBlockReason(loan);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BookRow(
                book: book,
                subtitle: 'Vrati do ${formatDate(loan.dueDate)}',
                trailing: StatusPill(
                  icon: overdue ? Icons.warning_amber_rounded : Icons.event,
                  text: overdue
                      ? 'Kasni ${-left} ${dayWord(-left)}'
                      : left == 0
                          ? 'Danas'
                          : 'Još $left ${dayWord(left)}',
                  color: color,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: color,
                  backgroundColor: color.withAlpha(30),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      blockReason ??
                          'Produženo ${loan.extensions} od ${LibraryStore.maxExtensions} puta',
                      style: TextStyle(
                          fontSize: 13,
                          color: blockReason != null
                              ? AppColors.waiting
                              : AppColors.muted),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: blockReason != null
                        ? null
                        : () => _extend(context, loan, book),
                    icon: const Icon(Icons.update),
                    label: const Text('Produži'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _extend(BuildContext context, Loan loan, Book book) async {
    final newDue =
        loan.dueDate.add(const Duration(days: LibraryStore.extensionDays));
    final ok = await confirmSheet(
      context,
      title: 'Produžiti rok?',
      lines: [
        (Icons.menu_book_outlined, book.title),
        (Icons.event, 'Novi rok: ${formatDate(newDue)}'),
        (Icons.repeat,
            'Ostat će ti još ${LibraryStore.maxExtensions - loan.extensions - 1} produženja.'),
      ],
      confirmLabel: 'Produži rok',
    );
    if (!ok || !context.mounted) return;
    showResult(context, store.extendLoan(loan.id));
  }
}

class _WaitingCard extends StatelessWidget {
  final Reservation reservation;
  const _WaitingCard({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final book = store.bookById(reservation.bookId);
    final pos = store.waitlistPosition(book.id) ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BookRow(
                book: book,
                subtitle: pos == 1
                    ? 'Sljedeći primjerak je tvoj'
                    : 'Ispred tebe: ${pos - 1}',
                trailing: StatusPill(
                  icon: Icons.people_outline,
                  text: '$pos. mjesto',
                  color: AppColors.waiting,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => cancelReservationFlow(context, reservation),
                  child: const Text('Izađi sa liste'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookRow extends StatelessWidget {
  final Book book;
  final String subtitle;
  final Widget trailing;

  const _BookRow({
    required this.book,
    required this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => BookDetailScreen(bookId: book.id))),
      child: Row(
        children: [
          BookCover(book: book, width: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15.5)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 6),
                trailing,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
