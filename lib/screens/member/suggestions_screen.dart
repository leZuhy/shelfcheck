import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'book_detail_screen.dart';
import 'member_shell.dart';

/// HTA 6: Prijedlog nabavke (6.1 pregled, 6.2 podrška, 6.3 novi prijedlog).
class SuggestionsScreen extends StatelessWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prijedlozi'),
        actions: memberAppBarActions(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openSuggestionForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Predloži knjigu'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final list = [...store.suggestions]
            ..sort((a, b) => b.supporters.length.compareTo(a.supporters.length));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: Text(
                  'Nema knjige koju želiš? Predloži je ili podrži tuđi prijedlog. '
                  'Biblioteka prvo nabavlja najtraženije naslove.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
              for (final s in list) ...[
                SuggestionCard(suggestion: s),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class SuggestionCard extends StatelessWidget {
  final Suggestion suggestion;
  const SuggestionCard({super.key, required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final supported = s.supporters.contains(store.currentMember.id);
    final mine = s.createdBy == store.currentMember.id;
    final closed = s.status == SuggestionStatus.ordered ||
        s.status == SuggestionStatus.rejected;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(s.author,
                          style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                SuggestionStatusPill(status: s.status),
              ],
            ),
            if (s.librarianNote != null) ...[
              const SizedBox(height: 8),
              Text('Biblioteka: ${s.librarianNote}',
                  style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite, size: 18, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('${s.supporters.length} podrški'),
                    if (mine) ...[
                      const SizedBox(width: 10),
                      const Text('· tvoj prijedlog',
                          style: TextStyle(color: AppColors.muted)),
                    ],
                  ],
                ),
                if (!mine && !closed)
                  supported
                      ? OutlinedButton.icon(
                          onPressed: () => store.toggleSupport(s.id),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Podržano'),
                        )
                      : FilledButton.tonalIcon(
                          onPressed: () => store.toggleSupport(s.id),
                          icon: const Icon(Icons.favorite_border, size: 18),
                          label: const Text('Podrži'),
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SuggestionStatusPill extends StatelessWidget {
  final SuggestionStatus status;
  const SuggestionStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (status) {
      SuggestionStatus.pending => (Icons.hourglass_empty, AppColors.muted),
      SuggestionStatus.approved => (Icons.thumb_up_alt_outlined, AppColors.available),
      SuggestionStatus.ordered => (Icons.local_shipping_outlined, AppColors.primary),
      SuggestionStatus.rejected => (Icons.block, AppColors.danger),
    };
    return StatusPill(
        icon: icon, text: suggestionStatusLabel(status), color: color);
  }
}

/// Forma za novi prijedlog. Dok korisnik kuca, provjerava se da li
/// knjiga već postoji u katalogu ili kao prijedlog (sprečava duplikate).
Future<void> openSuggestionForm(BuildContext context, [String prefill = '']) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => _SuggestionForm(prefill: prefill, parentContext: context),
  );
}

class _SuggestionForm extends StatefulWidget {
  final String prefill;
  final BuildContext parentContext;
  const _SuggestionForm({required this.prefill, required this.parentContext});

  @override
  State<_SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends State<_SuggestionForm> {
  late final _title = TextEditingController(text: widget.prefill);
  final _author = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final similar = store.findSimilarSuggestion(_title.text);
    final inCatalog = store.findBookByTitle(_title.text);
    final titleEmpty = _submitted && _title.text.trim().isEmpty;
    final authorEmpty = _submitted && _author.text.trim().isEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Predloži knjigu',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            autofocus: widget.prefill.isEmpty,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Naslov *',
              errorText: titleEmpty ? 'Upiši naslov' : null,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _author,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Autor *',
              errorText: authorEmpty ? 'Upiši autora' : null,
            ),
          ),
          if (inCatalog != null) ...[
            const SizedBox(height: 12),
            _Hint(
              icon: Icons.menu_book_outlined,
              text: '„${inCatalog.title}“ već postoji u katalogu.',
              actionLabel: 'Otvori',
              onAction: () {
                Navigator.pop(context);
                Navigator.of(widget.parentContext).push(MaterialPageRoute(
                    builder: (_) => BookDetailScreen(bookId: inCatalog.id)));
              },
            ),
          ] else if (similar != null) ...[
            const SizedBox(height: 12),
            _Hint(
              icon: Icons.lightbulb_outline,
              text:
                  'Već postoji prijedlog „${similar.title}“ (${similar.supporters.length} podrški).',
              actionLabel:
                  similar.supporters.contains(store.currentMember.id)
                      ? 'Podržano'
                      : 'Podrži',
              onAction: () {
                if (!similar.supporters.contains(store.currentMember.id)) {
                  store.toggleSupport(similar.id);
                }
                Navigator.pop(context);
                memberTab.value = 2;
                showResult(widget.parentContext,
                    const ActionResult(true, 'Podržao si postojeći prijedlog.'));
              },
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: (similar != null || inCatalog != null)
                ? null
                : () {
                    setState(() => _submitted = true);
                    final result =
                        store.addSuggestion(_title.text, _author.text);
                    if (!result.ok) return;
                    Navigator.pop(context);
                    memberTab.value = 2;
                    showResult(widget.parentContext, result);
                  },
            child: const Text('Pošalji prijedlog'),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  const _Hint({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.waiting),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
