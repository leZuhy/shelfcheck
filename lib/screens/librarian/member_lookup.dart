import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';

/// Pronalaženje člana: skeniranje QR karte (simulirano u prototipu)
/// ili ručni unos broja karte kad skeniranje ne uspije.
class MemberLookup extends StatefulWidget {
  final ValueChanged<Member> onFound;

  const MemberLookup({super.key, required this.onFound});

  @override
  State<MemberLookup> createState() => _MemberLookupState();
}

class _MemberLookupState extends State<MemberLookup> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final m = store.memberByCard(_controller.text);
    if (m == null) {
      setState(() => _error = 'Nema člana s tim brojem karte.');
      return;
    }
    setState(() => _error = null);
    _controller.clear();
    widget.onFound(m);
  }

  Future<void> _scan() async {
    final m = await showDialog<Member>(
      context: context,
      builder: (_) => const _ScanDialog(),
    );
    if (m != null) widget.onFound(m);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner, size: 26),
              label: const Text('Skeniraj QR člansku kartu'),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('ili', style: TextStyle(color: AppColors.muted)),
                ),
                Expanded(child: Divider()),
              ]),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      labelText: 'Broj karte',
                      hintText: 'npr. SC-000142',
                      errorText: _error,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 14)),
                      onPressed: _search,
                      child: const Text('Traži')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Simulacija kamere: u prototipu bibliotekar bira koju karticu "skenira".
class _ScanDialog extends StatelessWidget {
  const _ScanDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Skeniranje'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFF1D2321),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.accent, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.qr_code_2,
                      color: Colors.white54, size: 64),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Prototip: izaberi karticu koja se skenira',
                style: TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 4),
            for (final m in store.members)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text(m.initials)),
                title: Text(m.fullName),
                subtitle: Text(m.cardNumber),
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Zatvori')),
      ],
    );
  }
}

/// Zaglavlje s podacima o pronađenom članu + upozorenje ako nešto kasni.
class MemberHeader extends StatelessWidget {
  final Member member;
  final VoidCallback onClear;

  const MemberHeader({super.key, required this.member, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final lateCount = store
        .activeLoansOf(member.id)
        .where((l) => store.isOverdue(l))
        .length;
    return Card(
      color: const Color(0xFFEAF3EE),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary,
                  child: Text(member.initials,
                      style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.fullName,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(member.cardNumber,
                          style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Drugi član',
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (lateCount > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppColors.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        lateCount == 1
                            ? 'Član kasni s vraćanjem 1 knjige.'
                            : 'Član kasni s vraćanjem $lateCount knjige.',
                        style: const TextStyle(color: AppColors.danger)),
                  ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
