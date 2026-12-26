# Ölboken som gratis app på iPhone

Ölboken kan installeras direkt från Safari, helt gratis och utan App Store, TestFlight eller dator.
Den får en egen ikon på hemskärmen, öppnas i helskärm och fungerar utan internet.

Appen behöver en webbadress. Den får den gratis via GitHub Pages och publiceras automatiskt.

## 1. Publicera appen (en gång, ca 5 minuter)

1. Skapa ett gratis konto på **github.com** om du inte har ett.
2. Lägg upp projektet i ett repo som heter `olboken`. Välj **Public**: gratis-GitHub publicerar
   bara publika repon. Koden blir synlig för andra, men inte era betyg.
3. Fliken **Actions › Webbapp › Run workflow**. Efter ungefär en minut blir den grön och visar
   länken, t.ex. `https://2rg2hf2jgz-bit.github.io/-lboken/`.
4. Syns sidan inte efter ett par minuter: **Settings › Pages › Source: Deploy from a branch**,
   välj grenen **gh-pages** och mappen **/ (root)**, tryck **Save**.

## 2. Installera på iPhonen

1. Öppna länken i **Safari**.
2. Tryck på **Dela** (fyrkanten med en pil uppåt) › **Lägg till på hemskärmen** › **Lägg till**.
3. Starta Ölboken från ikonen på hemskärmen.

Dina vänner gör likadant med samma länk. Nya versioner kommer automatiskt nästa gång appen öppnas med internet.

## 3. Slå på vänfunktionen (valfritt, gratis)

Utan det här fungerar allt utom vänner: betygen sparas i telefonen.

1. Sätt upp en gratis server hos Supabase enligt **ios/LAS-MIG.md, del 1** (ca 10 minuter).
2. I repot: **Settings › Secrets and variables › Actions**
   - fliken **Variables** › `SUPABASE_URL` = Project URL, t.ex. `https://abcdefghijkl.supabase.co`
   - fliken **Secrets** › `SUPABASE_KEY` = Publishable key (eller *anon public*)
3. **Actions › Webbapp › Run workflow** igen.

Nu finns **Vänner** i appen: skapa konto, sök upp vänner på användarnamn, skicka vänförfrågan,
eller tryck **Bjud in en vän** för att skicka länken och ditt användarnamn i ett meddelande.

## Bra att veta

- Ta inte bort appen från hemskärmen om du inte är inloggad: betyg som bara finns i telefonen
  försvinner då. Med konto ligger betygen kvar på servern.
- Appen på hemskärmen och Safari har var sin lagring. Använd ikonen på hemskärmen.
- Vill du hellre använda en annan gratis webbhost (t.ex. Netlify eller Cloudflare Pages):
  kör `python3 scripts/build-web.py` och ladda upp mappen `dist/`.
