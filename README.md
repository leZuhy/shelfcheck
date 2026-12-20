# ShelfCheck

Mobilna aplikacija za biblioteku: provjeri policu, rezerviši knjigu i samo dođi po nju.
Seminarski rad iz predmeta **Interakcija čovjek računar** (FIT, 2026/27) – tim T42, Amar Beganović.

> Ovo je prototip: podaci su demo (u memoriji), a prijava i registracija nisu uključene.

## Pokretanje

1. Instaliraj Flutter: <https://docs.flutter.dev/get-started/install> i provjeri sa `flutter doctor`.
2. U folderu projekta generiši platformske foldere (ne dira `lib/`, `pubspec.yaml` ni `test/`):

   ```bash
   flutter create . --project-name shelfcheck --org ba.fit --platforms android,ios,web,windows
   ```

3. Preuzmi pakete i pokreni:

   ```bash
   flutter pub get
   flutter run            # izaberi uređaj (telefon, emulator, Chrome...)
   flutter run -d chrome  # najbrže za prezentaciju i screenshotove
   ```

4. Testovi: `flutter test`

## Struktura

```
lib/
  main.dart                     # aplikacija, tema, izbor uloge
  theme.dart                    # boje i stil
  models/models.dart            # Book, Loan, Reservation, Suggestion, ...
  data/library_store.dart       # stanje i pravila biblioteke (kasnije API)
  data/mock_data.dart           # demo knjige, članovi, posudbe
  utils/format.dart             # datumi i "za 3 dana"
  widgets/common.dart           # zajedničke komponente
  screens/member/               # ekrani za člana
  screens/librarian/            # ekrani za bibliotekara
```

## Ekrani i veza s HTA

| Ekran | HTA zadatak |
|---|---|
| Katalog (pretraga, filteri) | 1.1, 1.2 |
| Detalji knjige (dostupnost, Rezerviši / Lista čekanja) | 1.3, 2.1–2.3 |
| Obavijesti | 3.1, 4.2 |
| Članska karta (QR) | 3.2 |
| Moje knjige (spremno, posuđeno, lista, historija, Produži) | 4.1, 4.3 |
| Prijedlozi (pregled, podrška, novi prijedlog) | 6.1–6.3 |
| Bibliotekar: Izdavanje | 3.3 |
| Bibliotekar: Vraćanje | 5.1 |
| Bibliotekar: Kašnjenja, Prijedlozi | use-case: pregled kašnjenja, obrada prijedloga |

## Obrasci dizajna u prototipu

- **Donja navigacija** (član: Katalog, Moje knjige, Prijedlozi, Karta; bibliotekar: Izdavanje, Vraćanje, Kašnjenja, Prijedlozi)
- **Pretraga uživo** – rezultati se mijenjaju dok korisnik kuca
- **Filter čipovi** – "Samo dostupne" i žanrovi
- **Kartice (cards)** za knjige i posudbe
- **Statusne oznake** – boja + ikona + tekst (zeleno dostupno, narandžasto čekanje, crveno kašnjenje)
- **Potvrda u donjem panelu (bottom sheet)** prije važnih akcija, sa sažetkom posljedica
- **Snackbar s "Poništi"** nakon otkazivanja rezervacije
- **Onemogućeno dugme s objašnjenjem** – "Produži" je sivo i piše zašto (neko čeka knjigu, iskorištena produženja)
- **Prazna stanja (empty states)** s jasnim sljedećim korakom ("Nema rezultata" → "Predloži nabavku")
- **Sprečavanje grešaka** – forma za prijedlog upozorava da knjiga već postoji u katalogu ili kao prijedlog
- **Badge brojač** na obavijestima, "Moje knjige" i kašnjenjima
- **Traka napretka** do roka vraćanja
- **Istaknuta kartica** "Spremno za preuzimanje" na vrhu kataloga
- **Pristupačnost** – opcija "Veći tekst" (meni ⋮), velika dugmad, visok kontrast QR karte
- **Rezervni put** – ako skeniranje QR-a ne uspije, bibliotekar ručno unosi broj karte

## Demo scenarij (za predstavljanje)

1. **Član** → Katalog: kucaj "andrić", uključi "Samo dostupne", otvori *Prokleta avlija* → **Rezerviši** → potvrdi.
2. Otvori *1984* (sve zauzeto) → **Stani na listu čekanja**.
3. **Moje knjige**: *Derviš i smrt* ističe za 2 dana → **Produži**; kod *1984* dugme je onemogućeno jer drugi čekaju.
4. Kucaj u katalogu knjigu koje nema (npr. "Dina") → **Predloži nabavku** → forma javlja da prijedlog već postoji → **Podrži**.
5. **Karta**: prikaži QR.
6. Meni ⋮ → **Promijeni ulogu** → **Bibliotekar** → Izdavanje → **Skeniraj** → Amar Beganović → **Izdaj** *Hobit*.
7. Vraćanje → skeniraj Kenana Mujića → vrati *Dizajn svakodnevnih stvari* → knjiga ide sljedećem na listi.
8. Kašnjenja → **Pošalji podsjetnik**. Prijedlozi → promijeni status.

## Sljedeći koraci

- Backend (API + baza) umjesto `mock_data.dart`
- Prijava i registracija
- Prava kamera za skeniranje QR-a (npr. paket `mobile_scanner`)
- Push notifikacije
