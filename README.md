# Ölboken

Betygsätt världens öl: 324 öl från 44 länder, 82 stilar i 9 huvudtyper, sortering efter
land och region, betyg med kommentarer, och vänner som ser vad varandra dricker.

**Gratis på iPhone:** se **[WEBBAPP.md](WEBBAPP.md)**. Installeras från Safari till hemskärmen.

- `index.html` – appen (webbapp, claude.ai-sida och inuti iPhone-appen)
- `webapp/` + `scripts/build-web.py` – gör webbappen installerbar (ikon, offline)
- `.github/workflows/webbapp.yml` – publicerar webbappen gratis på GitHub Pages
- `ios/` – riktig iPhone-app (Xcode), för TestFlight se `ios/TESTFLIGHT.md`
- `ios/supabase.sql` – databasen för vänner, `ios/PRIVACY.md` – integritetspolicy
