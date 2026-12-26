# Ölboken i TestFlight – utan egen Mac

Appen byggs och laddas upp automatiskt av GitHub, på en Mac hos GitHub. Du gör
inställningarna en gång, sedan trycker du på en knapp varje gång du vill skicka ut en ny version.

Det här behöver du:

| Vad | Kostnad | Tid |
|---|---|---|
| Apple Developer Program | 99 USD/år | upp till 48 h innan Apple godkänt |
| GitHub-konto | gratis | 2 min |
| Supabase-projekt (för vänner) | gratis | 10 min, se LAS-MIG.md del 1 |

---

## 1. Gå med i Apple Developer Program

1. Gå till **developer.apple.com/programs/enroll** och logga in med ditt Apple-ID
   (tvåstegsverifiering måste vara på).
2. Välj **Individual** och betala. Vänta på mejlet om att medlemskapet är aktivt.

## 2. Registrera appens ID

1. Gå till **developer.apple.com/account › Certificates, IDs & Profiles › Identifiers** och tryck **+**.
2. Välj **App IDs** › **App**. Beskrivning: `Ölboken`.
   Bundle ID: **Explicit**, t.ex. `se.dittnamn.olboken` (måste vara unikt, bara a–z, siffror och punkter).
3. Tryck **Continue › Register**. Inga extra funktioner behövs.

Skriv upp: **Bundle ID**.

## 3. Skapa appen i App Store Connect

1. Gå till **appstoreconnect.apple.com › Appar › +** › **Ny app**.
2. Plattform **iOS**, namn **Ölboken** (är namnet upptaget, prova t.ex. "Ölboken – betyg & vänner"),
   primärt språk **Svenska**, välj ditt Bundle ID, SKU `olboken`, åtkomst **Full åtkomst**.

## 4. Skapa en API-nyckel (så att GitHub får ladda upp åt dig)

1. I App Store Connect: **Användare och åtkomst › Integrationer › App Store Connect API › Teamnycklar**.
   (Första gången: tryck **Begär åtkomst** och godkänn.)
2. Tryck **+**, namn `GitHub`, åtkomst **Admin**. Admin behövs för att GitHub ska kunna skapa
   signeringscertifikatet åt dig.
3. **Ladda ned** nyckeln (filen `AuthKey_XXXXXXXXXX.p8`). Den kan bara laddas ned en gång.

Skriv upp: **Nyckel-ID** (Key ID) och **Utfärdar-ID** (Issuer ID, står ovanför listan).

## 5. Hitta ditt Team ID

**developer.apple.com/account › Membership details › Team ID** (10 tecken, t.ex. `A1B2C3D4E5`).

## 6. Lägg in allt i GitHub

Öppna ditt Ölboken-repo på github.com › **Settings › Secrets and variables › Actions**.

Fliken **Secrets** › **New repository secret**:

| Namn | Värde |
|---|---|
| `ASC_KEY_ID` | Nyckel-ID från steg 4 |
| `ASC_ISSUER_ID` | Utfärdar-ID från steg 4 |
| `ASC_KEY_P8` | Hela innehållet i `.p8`-filen, från `-----BEGIN PRIVATE KEY-----` till `-----END PRIVATE KEY-----` |
| `SUPABASE_KEY` | Supabase *Publishable key* (eller *anon public*) |

Fliken **Variables** › **New repository variable**:

| Namn | Värde |
|---|---|
| `APPLE_TEAM_ID` | Team ID från steg 5 |
| `BUNDLE_ID` | Bundle ID från steg 2 |
| `SUPABASE_URL` | Supabase Project URL, t.ex. `https://abcdefghijkl.supabase.co` |

## 7. Bygg och ladda upp

1. I repot: fliken **Actions › TestFlight › Run workflow › Run workflow**.
2. Efter ca 10–15 minuter blir körningen grön. Bygget syns i
   **App Store Connect › Ölboken › TestFlight** inom ytterligare 5–30 minuter
   (status *Bearbetas*, sedan *Klar att testa*).

Varje ny körning får automatiskt ett nytt byggnummer. Ändringar i `ios/` som pushas till `main`
byggs också automatiskt.

## 8. Installera på din egen iPhone (intern testning)

1. App Store Connect › TestFlight › **Intern testning** › **+** › skapa gruppen `Jag`, lägg till dig själv.
2. Installera appen **TestFlight** från App Store på iPhonen, logga in med samma Apple-ID
   och tryck **Installera** på Ölboken.

Interna testare kräver ingen granskning av Apple, men måste vara användare i ditt App Store
Connect-team (max 100).

## 9. Bjud in dina vänner (extern testning)

1. TestFlight › **Extern testning** › **+** › gruppen `Vänner`. Lägg till bygget.
2. Fyll i **Testinformation**:
   - *Beta-appbeskrivning*: "Ölboken låter dig betygsätta öl från hela världen, sortera efter
     stil, land och region och se vad dina vänner dricker."
   - *Vad ska testas*: "Betygsätt några öl, skapa konto under Vänner och lägg till en vän."
   - *E-post för feedback*: din e-post.
   - *Inloggningsinformation*: Apple granskar appen och behöver ett testkonto. Skapa ett konto
     i appen (t.ex. `granskning@...`) och skriv in e-post och lösenord här.
   - *Integritetspolicy*, om den efterfrågas: se `PRIVACY.md` (den behöver ligga på en publik webbadress).
3. Tryck **Skicka för granskning**. Första granskningen tar oftast under ett dygn. Senare byggen
   av samma version går oftast igenom direkt.
4. När gruppen är godkänd: lägg till vännerna med e-post, eller slå på **Offentlig länk**
   och skicka länken. De installerar TestFlight och trycker på länken.

Varje bygge fungerar i 90 dagar. Kör flödet igen för att förlänga.

---

## Om något går fel

Öppna den röda körningen i **Actions** och läs felet. Loggarna finns under **Artifacts › xcode-loggar**.

| Fel | Lösning |
|---|---|
| `Saknar inställningen ...` | Ett av namnen i steg 6 saknas eller är felstavat. |
| `No profiles for '...' were found` / `No Accounts` | API-nyckeln måste ha åtkomst **Admin**, och Team ID ska vara rätt. |
| `Cannot determine the Apple ID from Bundle ID` / `app record` | Appen i steg 3 saknas eller har ett annat Bundle ID än variabeln `BUNDLE_ID`. |
| `The bundle version must be higher` | Kör flödet en gång till; byggnumret ökar automatiskt. |
| `SDK version issue` / runnern `macos-26` finns inte | Ändra `runs-on:` i `.github/workflows/testflight.yml` till den senaste macOS-runnern som GitHub listar. |

Fastnar du: klistra in felmeddelandet i chatten.
