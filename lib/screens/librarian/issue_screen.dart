import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'member_lookup.dart';

/// HTA 3.3: Potvrda izdavanja (bibliotekar).
/// Tok: skeniraj kartu → vidi spremne rezervacije → "Izdaj" jednim dodirom.
class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  Member? _member;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final member = _member;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (member == null) ...[
              MemberLookup(onFound: (m) => setState(() => _member = m)),
              SectionTitle('Spremne rezervacije',
                  count: store.allReadyReservations.length),
              if (store.allReadyReservations.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Nema rezervacija koje čekaju preuzimanje.',
                      style: TextStyle(color: AppColors.muted)),
                ),
              for (final r in store.allReadyReservations)
                _ReservationOverviewTile(
                  reservation: r,
                  onTap: () => setState(
                      () => _member = store.memberById(r.memberId)),
                ),
            ] else ...[
              MemberHeader(
                member: member,
                onClear: () => setState(() => _member = null),
              ),
              _buildReady(member),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _issueFromShelf(member),
                icon: const Icon(Icons.library_add_outlined),
                label: const Text('Izdaj knjigu sa police (bez rezervacije)'),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildReady(Member member) {
    final ready = store.readyReservationsOf(member.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Za preuzimanje', count: ready.length),
        if (ready.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Član nema rezervisanih knjiga za preuzimanje.',
                  style: TextStyle(color: AppColors.muted)),
            ),
          ),
        for (final r in ready)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    BookCover(book: store.bookById(r.bookId), width: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(store.bookById(r.bookId).title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('Rezervisano · čuva se do ${formatDate(r.readyUntil!)}',
                              style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () =>
                          showResult(context, store.issueReservation(r.id)),
                      child: const Text('Izdaj'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _issueFromShelf(Member member) async {
    final book = await showModalBottomSheet<Book>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => const _ShelfPicker(),
    );
    if (book == null || !mounted) return;
    showResult(context, store.issueFromShelf(book.id, member.id));
  }
}

class _ReservationOverviewTile extends StatelessWidget {
  final Reservation reservation;
  final VoidCallback onTap;

  const _ReservationOverviewTile(
      {required this.reservation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final book = store.bookById(reservation.bookId);
    final member = store.memberById(reservation.memberId);
    final left = daysUntil(reservation.readyUntil!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: onTap,
          leading: BookCover(book: book, width: 32),
          title: Text(book.title),
          subtitle: Text('${member.fullName} · ${member.cardNumber}'),
          trailing: Text(
            left <= 0 ? 'zadnji dan' : '$left ${dayWord(left)}',
            style: TextStyle(
                color: left <= 1 ? AppColors.danger : AppColors.muted),
          ),
        ),
      ),
    );
  }
}

/// Izbor knjige sa police (samo dostupne knjige) s pretragom.
class _ShelfPicker extends StatefulWidget {
  const _ShelfPicker();

  @override
  State<_ShelfPicker> createState() => _ShelfPickerState();
}

class _ShelfPickerState extends State<_ShelfPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final books = store.searchBooks(query: _q, onlyAvailable: true);
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                hintText: 'Naslov ili autor…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  for (final b in books)
                    ListTile(
                      leading: BookCover(book: b, width: 30),
                      title: Text(b.title),
                      subtitle: Text(b.author),
                      trailing: AvailabilityBadge(book: b, compact: true),
                      onTap: () => Navigator.pop(context, b),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
