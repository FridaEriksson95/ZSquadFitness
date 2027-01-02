<div align="center">
<img src="assets/images/LogoBlack.PNG" width="320" alt="ZSquad logo" />

En Flutter-app för att boka Zumba- och träningspass. 

Byggd med ❤️ för Z Squad fitness i Västerås.

<img src="assets/images/ZSquad_screenshots.png" width="600" alt="App screenshots" />
</div>

## 📋 Projektplanering
Projektets uppgifter, roadmap och planering finns på Trello:

**[→ Öppna ZSquad Fitness på Trello](https://trello.com/b/tYig1N1V/zsquadfitness)**

---
## ✨ Funktioner

- Boka och avboka Zumba- och andra träningspass
- Veckokalender med tydlig överblick över kommande pass
- Personlig profil med namn, telefon, e-post + bokningsstatistik
- Inloggning med e-post/lösenord eller Google
- Realtidsuppdateringar via **Firebase Firestore**
- Mörkt neon-tema (grönt/pink/turkos)
- Admin vy för att skapa, redigera och hantera pass

---

## 🛠 Teknikstack

- **Flutter** (Dart)
- **Firebase**  
  - Authentication (Email + Google Sign-In)
  - Firestore (pass, bokningar, användardata)
  - Cloud Functions (ex. epostbekräftelser)
- **intl** för svensk datumformatering
- **PageView** + **GestureDetector** för smidig kalender

---

## 🚀 Kom igång

### Förutsättningar

- [Flutter SDK](https://flutter.dev) (3.24+ rekommenderas 2025/2026)
- Dart SDK 
- Android Studio / Xcode / VS Code
- Firebase-projekt (med Authentication och Firestore aktiverat)

### Steg-för-steg

1. Klona repot

   ```bash
   git clone https://github.com/FridaEriksson95/ZSquadFitness.git
   cd ZSquadFitness
   flutter pub get
   dart pub global activate flutterfire_cli
   flutterfire configure --project=(projekt namn)
   flutter run

### 🔧 Konfigurera Firebase
- Gå till Firebase Console
- Skapa nytt projekt (eller använd befintligt)
- Lägg till Android- och/eller iOS-app
- Ladda ner google-services.json (Android) → placera i android/app/
- Ladda ner GoogleService-Info.plist (iOS) → placera i ios/Runner/
- Aktivera Email/Password och Google i Authentication
- Skapa Firestore-databas (välj en EU-region, t.ex. `europe-west1`)
- Gör dig själv till admin: Firestore → `users/{ditt uid}` → lägg till fältet `isAdmin` (boolean) = `true`.
  Fältet kan bara ändras i konsolen, appen och deltagarna kan inte skriva det.

## 🔐 Säkerhetsregler och index
Reglerna för Firestore ligger i `firestore.rules` och indexen i `firestore.indexes.json`.

```bash
npm install -g firebase-tools
firebase login
firebase deploy --only firestore
```

Reglerna kräver att en bokning har passets id som dokument-id (`users/{uid}/bookings/{classId}`).
Gamla testbokningar med slumpade id kan inte avbokas av deltagaren, rensa dem i konsolen innan lansering.

### Testa reglerna
Kräver Java 25+ för Firestore-emulatorn.

```bash
cd test/firestore_rules
npm install
npm test
```

### Enhetstester för appen
```bash
flutter test
```

### Testa appen lokalt med påhittad data
Kör appen mot emulatorerna i stället för de riktiga Firebase-tjänsterna:
```bash
firebase emulators:start --only auth,firestore,hosting --project zsquadfitness
cd test/emulator && npm install && npm run seed   # i ett annat fönster
flutter run -d chrome --dart-define=USE_EMULATORS=true
```
Seed-skriptet skapar `admin@test.se` (admin) och tre deltagare, alla med lösenordet `test1234`, plus pass och bokningar.
Bygg aldrig den publicerade webbversionen med `USE_EMULATORS`.

## ☁️ Cloud Functions
```bash
firebase functions:secrets:set RESEND_API_KEY
firebase deploy --only functions
```
- `sendBookingConfirmation` – bokningsbekräftelse via Resend
- `deleteUserAccountData` – raderar konto och bokningar
- `onClassDeleted` – tar bort bokningar och mejlar deltagarna när ett kommande pass raderas
- `onClassUpdated` – uppdaterar titel, tid och plats på bokningarna när ett pass ändras
- `applyBookingPass` – sätter hur en ny bokning betalas (`paidWith`): medlemskap om det gäller passets datum (även eventpass), eventpass betalas annars på plats och drar aldrig klipp, klipp om kunden har fler klipp i `passes/{uid}` än kommande bokningar som räknar med ett, annars Swish på plats
- `applyAttendance` – drar ett klipp när admin markerar en bokning på ett vanligt pass (inte event) som deltagit (eller sätter Swish på plats om klippen är slut) och ger tillbaka klippet om markeringen tas bort
- `syncYoutubeVideos` – hämtar de 15 senaste klippen från YouTube-kanalens öppna flöde var 30:e minut till `settings/youtube`, som *Koreografier* i appen och på hemsidan läser. Första deployen frågar efter `YOUTUBE_CHANNEL_ID` (börjar med `UC`, står efter `/channel/` i adressfältet i YouTube Studio) och sparar det i `functions/.env.zsquadfitness`.

## 🌐 Hemsida och webbapp
Firebase Hosting har två sajter i projektet:

| Mål | Mapp | Firebase-sajt | Domän |
|---|---|---|---|
| `website` | `website/` (vanlig HTML) | `zsquadfitness` | `zsquadfitness.se` och `www` |
| `app` | `build/web` (Flutter) | `zsquadfitness-app` | `app.zsquadfitness.se` |

```bash
firebase deploy --only hosting:website        # hemsidan och integritetspolicyn
flutter build web --release
firebase deploy --only hosting:app            # bokningsappen
```
Hemsidan behöver inget byggsteg: ändra i `website/index.html` och deploya.
Priserna redigeras i appen under *Admin → Redigera priser* och sparas i `settings/prices` i Firestore. Både appen och hemsidan läser därifrån; siffrorna i `index.html` visas bara om hämtningen misslyckas.

Koppla en domän till en sajt:
1. Firebase Console → Hosting → välj sajten → *Add custom domain*.
2. Lägg in DNS-posterna Firebase visar i Cloudflare och sätt dem till *DNS only* (grått moln), annars kan Firebase inte utfärda certifikatet.
3. Firebase Console → Authentication → Settings → *Authorized domains* → lägg till domänen, annars fungerar inte Google-inloggning på den.

## 🚀 Inför release i App Store och Google Play
- Byt app-id från `com.example.zsquadfitness` (Android `applicationId`/`namespace`, iOS `PRODUCT_BUNDLE_IDENTIFIER`)
  innan första uppladdningen, registrera de nya apparna i Firebase och kör `flutterfire configure` igen.
- Android: skapa en release-nyckel och lägg till dess SHA-1 i Firebase (krävs för Google-inloggning).
- iOS: lägg till *Sign in with Apple* (krävs av Apple när Google-inloggning erbjuds).
- Integritetspolicy: `website/integritetspolicy.html`, publicerad på https://zsquadfitness.se/integritetspolicy.html.
  Ange länken i App Store Connect och Google Play Console.

## 📌 Status
Detta är ett aktivt examensarbete/projekt under vidareutveckling.
### Framtidsplaner  
  - Gemensam chatt för alla deltagare för pepp, tips och önskemål
  - Köpa 10 kort som klipper direkt i appen efter utfört pass - digital kvitto
  - Köpa engångspass direkt i appen
  - Synka sina bokningar till sin kalender i telefonen
  - Se spotifylistor
  - Se youtube videos från min kanal

<h2 align="center">ZSquad Fitness – Boka pass, svettas loss, ha kul! 💃🔥🕺</h2>
