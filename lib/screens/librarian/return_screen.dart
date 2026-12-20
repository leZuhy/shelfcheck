import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'member_lookup.dart';

/// HTA 5: Vraćanje knjige (5.1 predaja na šalteru).
/// Ako neko čeka knjigu, sistem je automatski odvaja za sljedećeg na listi.
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  Member? _member;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final member = _member;
        if (member == null) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              MemberLookup(onFound: (m) => setState(() => _member = m)),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Skeniraj kartu člana koji vraća knjigu. Prikazat će se sve knjige koje ima kod sebe.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ],
          );
        }
        final loans = store.activeLoansOf(member.id);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            MemberHeader(
              member: member,
              onClear: () => setState(() => _member = null),
            ),
            SectionTitle('Knjige kod člana', count: loans.length),
            if (loans.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Član trenutno nema posuđenih knjiga.',
                      style: TextStyle(color: AppColors.muted)),
                ),
              ),
            for (final l in loans) _ReturnTile(loan: l),
          ],
        );
      },
    );
  }
}

class _ReturnTile extends StatelessWidget {
  final Loan loan;
  const _ReturnTile({required this.loan});

  @override
  Widget build(BuildContext context) {
    final book = store.bookById(loan.bookId);
    final overdue = store.isOverdue(loan);
    final left = daysUntil(loan.dueDate);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BookCover(book: book, width: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(
                      overdue
                          ? 'Kasni ${-left} ${dayWord(-left)}'
                          : 'Rok: ${formatDate(loan.dueDate)}',
                      style: TextStyle(
                          color: overdue ? AppColors.danger : AppColors.muted),
                    ),
                    if (book.waitlist.isNotEmpty)
                      Text('Čeka je: ${book.waitlist.length}',
                          style: const TextStyle(color: AppColors.waiting)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => _return(context, book),
                child: const Text('Vrati'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _return(BuildContext context, Book book) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _ReturnDialog(title: book.title),
    );
    if (note == null || !context.mounted) return; // odustao
    showResult(context, store.returnLoan(loan.id, note: note));
  }
}

/// Potvrda vraćanja s opcionalnom napomenom (npr. oštećenje).
class _ReturnDialog extends StatefulWidget {
  final String title;
  const _ReturnDialog({required this.title});

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  bool _damaged = false;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Potvrdi vraćanje'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('„${widget.title}“'),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _damaged,
            onChanged: (v) => setState(() => _damaged = v ?? false),
            title: const Text('Knjiga je oštećena'),
          ),
          if (_damaged)
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Napomena',
                hintText: 'npr. pocijepana korica',
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Odustani')),
        FilledButton(
          onPressed: () => Navigator.pop(
              context, _damaged ? 'Oštećena: ${_note.text}' : ''),
          child: const Text('Vrati'),
        ),
      ],
    );
  }
}
