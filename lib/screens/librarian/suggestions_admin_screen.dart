import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../member/suggestions_screen.dart' show SuggestionStatusPill;

/// Obrada prijedloga nabavke: sortirano po broju podrški,
/// promjena statusa šalje obavijest članovima koji su podržali prijedlog.
class SuggestionsAdminScreen extends StatelessWidget {
  const SuggestionsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = [...store.suggestions]
          ..sort((a, b) => b.supporters.length.compareTo(a.supporters.length));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(
                'Najtraženiji prijedlozi su na vrhu – pomažu pri planiranju nabavke.',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            for (final s in list) ...[
              Card(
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
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                                Text(s.author,
                                    style: const TextStyle(
                                        color: AppColors.muted)),
                              ],
                            ),
                          ),
                          SuggestionStatusPill(status: s.status),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.favorite,
                              size: 18, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text('${s.supporters.length} podrški'),
                          const Spacer(),
                          PopupMenuButton<SuggestionStatus>(
                            tooltip: 'Promijeni status',
                            onSelected: (status) =>
                                _changeStatus(context, s, status),
                            itemBuilder: (_) => [
                              for (final st in SuggestionStatus.values)
                                if (st != s.status)
                                  PopupMenuItem(
                                    value: st,
                                    child: Text(suggestionStatusLabel(st)),
                                  ),
                            ],
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Status',
                                      style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600)),
                                  Icon(Icons.arrow_drop_down,
                                      color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }

  Future<void> _changeStatus(
      BuildContext context, Suggestion s, SuggestionStatus status) async {
    String? note;
    if (status == SuggestionStatus.rejected ||
        status == SuggestionStatus.ordered) {
      final controller = TextEditingController();
      note = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(status == SuggestionStatus.rejected
              ? 'Razlog odbijanja'
              : 'Napomena za članove'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: status == SuggestionStatus.rejected
                  ? 'npr. nije dostupna kod dobavljača'
                  : 'npr. stiže za dvije sedmice',
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Odustani')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, controller.text),
                child: const Text('Sačuvaj')),
          ],
        ),
      );
      if (note == null) return;
    }
    store.setSuggestionStatus(s.id, status, note: note);
    if (!context.mounted) return;
    showResult(
      context,
      ActionResult(true,
          '„${s.title}“: ${suggestionStatusLabel(status).toLowerCase()}. Članovi su obaviješteni.'),
    );
  }
}
