import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/library_store.dart';
import '../../models/models.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import 'member_shell.dart';

/// HTA 3.2: Pokazivanje QR članske karte na šalteru.
/// Veliki QR kod, visok kontrast, bez suvišnih elemenata (gužva na šalteru).
class MemberCardScreen extends StatelessWidget {
  /// true kad se ekran otvara preko rute (npr. iz detalja knjige).
  final bool standalone;

  const MemberCardScreen({super.key, this.standalone = false});

  @override
  Widget build(BuildContext context) {
    final member = store.currentMember;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Članska karta'),
        actions: standalone ? null : memberAppBarActions(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final ready = store.myReservations(ReservationStatus.ready);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded,
                            color: AppColors.accent),
                        const SizedBox(width: 8),
                        const Text('ShelfCheck',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)),
                        const Spacer(),
                        Text('Član',
                            style:
                                TextStyle(color: Colors.white.withAlpha(180))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // FittedBox: na uskom ekranu QR se smanji umjesto da "pukne".
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: QrImageView(
                          data: member.cardNumber,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(member.fullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    SelectableText(member.cardNumber,
                        style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 18,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.light_mode_outlined, color: AppColors.muted, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pokaži kod bibliotekaru. Ako ne može skenirati, reci broj karte.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
              if (ready.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text('Preuzimaš danas',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final r in ready)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2_outlined,
                          color: AppColors.primary),
                      title: Text(store.bookById(r.bookId).title),
                      subtitle:
                          Text('Čuva se do ${formatDate(r.readyUntil!)}'),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
