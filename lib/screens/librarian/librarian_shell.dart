import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../main.dart';
import '../../theme.dart';
import 'issue_screen.dart';
import 'overdue_screen.dart';
import 'return_screen.dart';
import 'suggestions_admin_screen.dart';

/// Dio aplikacije za bibliotekara (use-case: izdavanje, vraćanje,
/// pregled kašnjenja, obrada prijedloga nabavke).
class LibrarianShell extends StatefulWidget {
  const LibrarianShell({super.key});

  @override
  State<LibrarianShell> createState() => _LibrarianShellState();
}

class _LibrarianShellState extends State<LibrarianShell> {
  int _index = 0;

  static const _titles = ['Izdavanje', 'Vraćanje', 'Kašnjenja', 'Prijedlozi'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final overdue = store.overdueLoans.length;
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: [
              if (MediaQuery.of(context).size.width >= 380)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Chip(
                  avatar: const Icon(Icons.badge_outlined, size: 18),
                  label: const Text('Bibliotekar'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: AppColors.accent.withAlpha(50),
                  side: BorderSide.none,
                ),
              ),
              IconButton(
                tooltip: 'Promijeni ulogu',
                icon: const Icon(Icons.swap_horiz),
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const RoleSelectScreen()),
                  (_) => false,
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _index,
            children: const [
              IssueScreen(),
              ReturnScreen(),
              OverdueScreen(),
              SuggestionsAdminScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.outbox_outlined), label: 'Izdavanje'),
              const NavigationDestination(
                  icon: Icon(Icons.move_to_inbox_outlined), label: 'Vraćanje'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: overdue > 0,
                  label: Text('$overdue'),
                  child: const Icon(Icons.warning_amber_rounded),
                ),
                label: 'Kašnjenja',
              ),
              const NavigationDestination(
                  icon: Icon(Icons.lightbulb_outline), label: 'Prijedlozi'),
            ],
          ),
        );
      },
    );
  }
}
