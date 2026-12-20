import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'book_detail_screen.dart';
import 'member_shell.dart';
import 'suggestions_screen.dart';

/// HTA 1: Pronalaženje knjige (1.1 pretraga, 1.2 filtriranje, 1.3 detalji).
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _controller = TextEditingController();
  String? _genre;
  bool _onlyAvailable = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openBook(Book b) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: b.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog'),
        actions: memberAppBarActions(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final results = store.searchBooks(
            query: _controller.text,
            genre: _genre,
            onlyAvailable: _onlyAvailable,
          );
          final ready = store.myReservations(ReservationStatus.ready);
          return CustomScrollView(
            slivers: [
              if (ready.isNotEmpty)
                SliverToBoxAdapter(child: _ReadyBanner(reservations: ready)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _controller,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Naslov ili autor…',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Obriši',
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _controller.clear()),
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildFilters()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    results.isEmpty
                        ? ''
                        : '${results.length} ${bookWord(results.length)}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
              if (results.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: 'Nema rezultata',
                    message: _controller.text.isEmpty
                        ? 'Probaj ukloniti neki filter.'
                        : 'Provjeri da li je naziv tačno upisan. Ako knjige nema u biblioteci, možeš predložiti nabavku.',
                    action: _controller.text.isEmpty
                        ? null
                        : FilledButton.icon(
                            onPressed: () =>
                                openSuggestionForm(context, _controller.text),
                            icon: const Icon(Icons.lightbulb_outline),
                            label: const Text('Predloži nabavku'),
                          ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => BookTile(
                      book: results[i],
                      onTap: () => _openBook(results[i]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          FilterChip(
            label: const Text('Samo dostupne'),
            avatar: _onlyAvailable ? null : const Icon(Icons.check_circle_outline, size: 18),
            selected: _onlyAvailable,
            onSelected: (v) => setState(() => _onlyAvailable = v),
          ),
          const SizedBox(width: 8),
          for (final g in store.genres) ...[
            ChoiceChip(
              label: Text(g),
              selected: _genre == g,
              onSelected: (v) => setState(() => _genre = v ? g : null),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Jedna knjiga u listi kataloga.
class BookTile extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookTile({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final myReservation = store.reservationFor(book.id);
    final myLoan = store.activeLoanFor(book.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(book: book, width: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${book.author} · ${book.genre}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 8),
                    if (myLoan != null)
                      const StatusPill(
                          icon: Icons.auto_stories,
                          text: 'Kod tebe',
                          color: AppColors.primary)
                    else if (myReservation != null)
                      StatusPill(
                        icon: myReservation.status == ReservationStatus.ready
                            ? Icons.inventory_2_outlined
                            : Icons.people_outline,
                        text: myReservation.status == ReservationStatus.ready
                            ? 'Rezervisano za tebe'
                            : 'Na listi si: ${store.waitlistPosition(book.id)}. mjesto',
                        color: AppColors.primary,
                      )
                    else
                      AvailabilityBadge(book: book),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Istaknuta kartica na vrhu kataloga kad član ima knjigu spremnu za preuzimanje.
class _ReadyBanner extends StatelessWidget {
  final List<Reservation> reservations;

  const _ReadyBanner({required this.reservations});

  @override
  Widget build(BuildContext context) {
    final r = reservations.first;
    final book = store.bookById(r.bookId);
    final more = reservations.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => memberTab.value = 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined,
                    color: AppColors.accent, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Spremno za preuzimanje',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(
                        more > 0 ? '${book.title} i još $more' : book.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700),
                      ),
                      Text('Čuva se do ${formatDate(r.readyUntil!)}',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
