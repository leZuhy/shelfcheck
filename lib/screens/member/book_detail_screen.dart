import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'member_card_screen.dart';
import 'member_shell.dart';

/// HTA 1.3 Pregled detalja i dostupnosti + HTA 2 Rezervacija knjige.
class BookDetailScreen extends StatelessWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final book = store.bookById(bookId);
        return Scaffold(
          appBar: AppBar(title: const Text('Detalji knjige')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCover(book: book, width: 96),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(book.title,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(book.author,
                            style: const TextStyle(
                                fontSize: 16, color: AppColors.muted)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InfoChip(Icons.category_outlined, book.genre),
                            _InfoChip(Icons.event_outlined, '${book.year}.'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _AvailabilityPanel(book: book),
              const SizedBox(height: 20),
              const Text('O knjizi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(book.description,
                  style: const TextStyle(fontSize: 15, height: 1.45)),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: _ActionArea(book: book),
            ),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6E2D9)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 6),
        Text(text),
      ]),
    );
  }
}

/// Jasan prikaz stanja: koliko primjeraka je slobodno i koliko ljudi čeka.
class _AvailabilityPanel extends StatelessWidget {
  final Book book;
  const _AvailabilityPanel({required this.book});

  @override
  Widget build(BuildContext context) {
    final available = book.isAvailable;
    final color = available ? AppColors.available : AppColors.waiting;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Row(
        children: [
          Icon(available ? Icons.check_circle : Icons.schedule,
              color: color, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  available ? 'Dostupno na polici' : 'Trenutno nema slobodnih',
                  style: TextStyle(
                      color: color, fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Slobodno: ${book.availableCopies} od ${book.totalCopies} primjeraka'
                  '\nNa listi čekanja: ${book.waitlist.isEmpty ? 'niko' : book.waitlist.length}',
                  style: const TextStyle(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glavna akcija na dnu ekrana mijenja se prema stanju knjige i člana.
class _ActionArea extends StatelessWidget {
  final Book book;
  const _ActionArea({required this.book});

  @override
  Widget build(BuildContext context) {
    final loan = store.activeLoanFor(book.id);
    final reservation = store.reservationFor(book.id);

    // 1) Knjiga je već kod člana
    if (loan != null) {
      final overdue = store.isOverdue(loan);
      return _StateBox(
        icon: Icons.auto_stories,
        color: overdue ? AppColors.danger : AppColors.primary,
        title: overdue ? 'Kasniš s vraćanjem' : 'Ova knjiga je kod tebe',
        subtitle: 'Rok za vraćanje: ${formatDate(loan.dueDate)} (${relativeDays(loan.dueDate)})',
        action: OutlinedButton(
          onPressed: () {
            memberTab.value = 1;
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
          child: const Text('Moje knjige'),
        ),
      );
    }

    // 2) Rezervacija spremna za preuzimanje
    if (reservation != null && reservation.status == ReservationStatus.ready) {
      return _StateBox(
        icon: Icons.inventory_2_outlined,
        color: AppColors.primary,
        title: 'Rezervisano za tebe',
        subtitle:
            'Preuzmi na šalteru do ${formatDate(reservation.readyUntil!)} – pokaži QR kartu.',
        action: ButtonPair(
          secondary: OutlinedButton(
            onPressed: () => cancelReservationFlow(context, reservation),
            child: const Text('Otkaži'),
          ),
          primary: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const MemberCardScreen(standalone: true))),
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Prikaži kartu'),
          ),
        ),
      );
    }

    // 3) Član je na listi čekanja
    if (reservation != null) {
      final pos = store.waitlistPosition(book.id) ?? 0;
      return _StateBox(
        icon: Icons.people_outline,
        color: AppColors.waiting,
        title: 'Na listi si: $pos. mjesto',
        subtitle: pos == 1
            ? 'Sljedeći vraćeni primjerak je tvoj. Javit ćemo ti.'
            : 'Ispred tebe ${pos - 1 == 1 ? 'je 1 osoba' : 'su ${pos - 1} osobe'}. Javit ćemo ti kad knjiga bude slobodna.',
        action: OutlinedButton(
          onPressed: () => cancelReservationFlow(context, reservation),
          child: const Text('Izađi sa liste čekanja'),
        ),
      );
    }

    // 4) Slobodna knjiga → Rezerviši ; zauzeta → Lista čekanja
    if (book.isAvailable) {
      return FilledButton.icon(
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('Rezerviši'),
        onPressed: () async {
          final ok = await confirmSheet(
            context,
            title: 'Rezervisati „${book.title}“?',
            lines: [
              (Icons.inventory_2_outlined,
                  'Primjerak se odvaja za tebe i čuva ${LibraryStore.pickupDays} dana.'),
              (Icons.qr_code_2,
                  'Na šalteru samo pokažeš QR kartu iz aplikacije.'),
              (Icons.notifications_none,
                  'Dobit ćeš obavijest i podsjetnik prije isteka roka.'),
            ],
            confirmLabel: 'Potvrdi rezervaciju',
          );
          if (!ok || !context.mounted) return;
          final result = store.reserve(book.id);
          showResult(context, result);
        },
      );
    }
    final next = book.waitlist.length + 1;
    return FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: AppColors.waiting),
      icon: const Icon(Icons.group_add_outlined),
      label: const Text('Stani na listu čekanja'),
      onPressed: () async {
        final ok = await confirmSheet(
          context,
          title: 'Lista čekanja',
          lines: [
            (Icons.format_list_numbered, 'Bit ćeš $next. na listi.'),
            (Icons.notifications_active_outlined,
                'Kad knjiga bude vraćena, odvaja se za tebe i dobiješ obavijest.'),
            (Icons.logout, 'Sa liste možeš izaći bilo kada.'),
          ],
          confirmLabel: 'Upiši me',
        );
        if (!ok || !context.mounted) return;
        showResult(context, store.joinWaitlist(book.id));
      },
    );
  }
}

class _StateBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget action;

  const _StateBox({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        action,
      ],
    );
  }
}

/// Otkazivanje rezervacije ili izlazak s liste, uz potvrdu i "Poništi".
Future<void> cancelReservationFlow(
    BuildContext context, Reservation reservation) async {
  final book = store.bookById(reservation.bookId);
  final waiting = reservation.status == ReservationStatus.waiting;
  final ok = await confirmSheet(
    context,
    title: waiting ? 'Izaći sa liste čekanja?' : 'Otkazati rezervaciju?',
    lines: [
      (Icons.menu_book_outlined, book.title),
      (Icons.info_outline,
          waiting
              ? 'Izgubit ćeš svoje mjesto na listi.'
              : 'Primjerak ide sljedećem članu ili nazad na policu.'),
    ],
    confirmLabel: waiting ? 'Izađi sa liste' : 'Otkaži rezervaciju',
    destructive: true,
  );
  if (!ok || !context.mounted) return;
  final position = store.waitlistPosition(book.id);
  final result = store.cancelReservation(reservation.id);
  showResult(
    context,
    result,
    actionLabel: 'Poništi',
    onAction: () =>
        store.restoreReservation(reservation, waitlistPosition: position),
  );
}
