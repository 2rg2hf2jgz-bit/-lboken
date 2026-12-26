# Ölboken – iPhone-app med vänner

Appen fungerar direkt utan konto: betygen sparas i telefonen. För att lägga till vänner
och se vad de dricker behöver appen en server. Den sätter du upp gratis hos Supabase en gång,
och sedan använder du och alla dina vänner samma server.

## Del 1 – Sätt upp servern (ca 10 minuter, görs en gång)

1. Gå till **supabase.com**, skapa ett gratis konto och tryck **New project**.
   Välj ett namn (t.ex. "olboken"), ett databaslösenord och regionen närmast dig
   (t.ex. *Stockholm* eller *Frankfurt*). Vänta tills projektet är klart.
2. Öppna **SQL Editor** i vänstermenyn → **New query**. Öppna filen `supabase.sql`
   från zip-filen, kopiera allt, klistra in och tryck **Run**. Det ska stå *Success*.
3. Gå till **Authentication › Sign In / Providers › Email** och stäng av
   **Confirm email**. Då kommer man in direkt efter att man skapat konto.
   (Låter du det vara på måste alla bekräfta sin e-post via en länk först, och Supabases
   gratis e-post klarar bara några få mejl i timmen.)
4. Gå till **Project Settings › API Keys** (eller **Settings › API**) och kopiera
   - **Project URL** – ser ut som `https://abcdefghijkl.supabase.co`
   - **Publishable key** (eller den äldre **anon public**-nyckeln)

   Kopiera **aldrig** *secret* eller *service_role*-nyckeln – den ska inte in i appen.

## Del 2 – Lägg in servern i appen

1. Packa upp zip-filen och öppna **Olboken.xcodeproj** i Xcode 16 eller senare.
2. Öppna filen **Config.swift** och klistra in de två värdena:
   ```swift
   static let supabaseURL = "https://abcdefghijkl.supabase.co"
   static let supabaseKey = "sb_publishable_..."
   ```

## Del 3 – Installera på iPhonen

1. Klicka på projektet **Olboken** högst upp i vänsterspalten, välj målet **Olboken**
   och fliken **Signing & Capabilities**. Vid **Team**: välj ditt Apple-ID.
   Klagar Xcode på **Bundle Identifier**: ändra `se.olboken.app` till något eget,
   t.ex. `se.dittnamn.olboken`.
2. Anslut iPhonen. På telefonen: **Inställningar › Integritet och säkerhet › Utvecklarläge** → slå på.
3. Välj din iPhone högst upp i Xcode och tryck på ▶.
4. Första gången: **Inställningar › Allmänt › VPN och enhetshantering** → ditt Apple-ID → **Lita på**.

## Använda vänfunktionen

1. Öppna fliken **Vänner** → **Skapa konto**. Välj användarnamn, ditt namn, e-post och lösenord.
   Betyg du redan satt följer med till kontot.
2. Sök på din väns användarnamn och tryck **Lägg till**. Vännen får en vänförfrågan
   under Vänner och trycker **Godkänn**.
3. Nu ser ni varandras betyg, kommentarer och plats i flödet "Vad vännerna dricker",
   kan trycka **Skål!**, jämföra betyg på vännens profil och se en topplista för bara er.

Bara de du är vän med ser dina betyg. Topplistan "Alla" visar bara snittbetyg, aldrig vem
som gett vad. Under **Vänner › Konto** kan man logga ut eller radera sitt konto.

## Få appen till dina vänner

Dina vänner behöver samma app, med samma Config.swift, på sina telefoner:

- **TestFlight utan egen Mac:** se **TESTFLIGHT.md**. GitHub bygger och laddar upp appen åt dig.
- **Enklast för några få vänner (99 USD/år):** gå med i **Apple Developer Program**.
  I Xcode: **Product › Archive › Distribute App › TestFlight**. Bjud sedan in vännerna
  med e-post i App Store Connect. De installerar via appen TestFlight, och appen håller i 90 dagar
  per version.
- **Utan avgift:** vännen tar med sin iPhone till din Mac och du installerar som i del 3.
  Med ett gratis Apple-ID slutar appen starta efter 7 dagar och måste installeras om
  (betygen finns kvar på servern).
- **App Store:** med Developer Program kan du lägga ut appen publikt. Appen har redan
  radering av konto, som Apple kräver.

## Bra att veta

- **Glömt lösenord** finns inte i appen än. Ägaren av Supabase-projektet kan hjälpa till
  under Authentication › Users.
- Supabases gratisnivå pausar projekt som inte används på en vecka. Logga in på
  supabase.com och tryck **Restore** om appen slutar synka efter ett uppehåll.
- Utan internet fungerar appen som vanligt och synkar när nätet är tillbaka.
- En kopia av dina betyg finns i Filer-appen: *På min iPhone › Ölboken › olboken.json*.

## Filer

- `supabase.sql` – databasen: tabeller och regler för vem som ser vad
- `Olboken/Config.swift` – här fyller du i serverns adress och nyckel
- `Olboken/index.html` – hela appen: katalog, betyg, vänner
- `Olboken/BeerWebView.swift` – visar appen, sparar betyg i telefonen
- `Olboken/Keychain.swift` – sparar inloggningen säkert i iPhonens nyckelring
- `Olboken/OlbokenApp.swift` – appens startpunkt
- `Olboken/Assets.xcassets` – appikonen
