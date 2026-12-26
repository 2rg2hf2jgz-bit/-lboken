# Ölboken

Betygsätt världens öl: 324 öl från 44 länder, 82 stilar i 9 huvudtyper, sortering efter
land och region, betyg med kommentarer, och vänner som ser vad varandra dricker.

- `index.html` – appen (används både som webbsida och inuti iPhone-appen)
- `ios/` – iPhone-appen (Xcode-projekt)
  - **`ios/TESTFLIGHT.md`** – så får du ut appen i TestFlight utan egen Mac
  - `ios/LAS-MIG.md` – server för vänner (Supabase) och installation med Xcode
  - `ios/supabase.sql` – databasen
  - `ios/PRIVACY.md` – integritetspolicy
- `.github/workflows/testflight.yml` – bygger och laddar upp till TestFlight
