# Fight club-logg: overlevering fra Claude-chat

Svar brukeren på norsk. PC-en (magn, bruker `magnil`) kjører CachyOS med **fish**-skall, så unngå bash-heredocs i forslag til kommandoer der. Serveren heter `homeserv`, brukeren der er `magnus`, den styres med Cockpit og kjører apper med Docker (`docker compose`) i bash.

## Hva dette er
En liten webapp for Fight club i nettspillet Gambino Mafia (spillernavn i Fight club: HellFire123). Brukeren limer inn et skjermbilde, og appen leser kampen med Tesseract OCR, lagrer den i SQLite og viser statistikk per motstander.

- `app/ocr.py`: leser to typer bilder.
  - **Resultatvinduet** («DU VANT!» / «DU TAPTE») gir motstander, metode (KO/Poeng/Submission), beløp, rating før og etter. Sats = beløp / 2 ved seier og beløp ved tap.
  - **Historikk-siden** gir 30 rader med rolle, resultat, metode, sats, rating og tidspunkt («Idag»/«Igår» eller dato).
  - Bildebehandlingen går i to passeringer: lyseste fargekanal invertert (historikk og beskårne popuper) og lysstyrketerskel 150/115 (popup oppå hele spillsiden).
- `app/server.py`: stdlib `ThreadingHTTPServer` med SQLite i `DATA_DIR`. Seeder 398 kamper fra `app/seed.csv` når databasen er tom.
  - Endepunkter: `GET /api/state`, `POST /api/upload` (rå bildebytes), `POST /api/fights` (JSON, manuell), `DELETE /api/fights/<id>`, `DELETE /api/batch/<batch>` (angre), `GET /api/export.csv`.
  - Duplikatsjekk: popup mot popup via rating/rating_after innen 6 timer. Historikk mot eksisterende via motstander + tidspunkt. En historikkrad innen ±20 min fra en popup oppdaterer popupens tidspunkt.
- `app/index.html`: én side uten byggesteg. Oppsett: toppstripe med knapp til Innstillinger (`#innstillinger`: konto som vises + tilkobling/bytt konto, hva nettleseren viser i localStorage `gmHide` med deler av siden `sec:*`, tall og handlinger, og varsler). Én konto om gangen for hele serveren; visningen er per nettleser og bare for hjemmenettet, rating/belte, kortene Akkurat nå, Veien til Proff/Mester (valg i localStorage `goalOpt`: mål, grunnlag 10/20/50/alle, alle/ute nå, sortering; regnes i nettleseren fra alle kamper), I dag i Fight club, Siste kamper, Motstandere og Kamper inn og tilkobling. Viser rating og belte (Proff 580, Mester 700), lim-inn-felt, råd om hvem som er best og verst å slå nå (forventet rating per kamp ut fra de siste 20), tabell per motstander, siste kamper og manuell registrering.
- `app/gm_sync.py`: henter kamper rett fra gambinomafia.no med brukerens innlogging (cURL limt inn i panelet, lagret i `settings`-tabellen). Bare lesing: `POST api/fightClub/state` (rating + siste kamper) og `api/fightClub/history {page}` (30 per side). Fletter på `match_id`, ellers motstander+resultat innen ±20 min. Live mens dashbordet er åpent: serveren lytter på spillets SSE (`/sse/LiveStream`, hendelsen `fightClubUpdate`) og henter state ved hver hendelse (minst 4 s mellom), med henting hvert 3. min som sikkerhetsnett. Nettleseren får beskjed via `GET /api/events` (SSE). Uten åpen side: henting hvert 10. min (`GM_INTERVAL`, `GM_INTERVAL_IDLE`). Stopper ved antibot (§20 i spillreglene forbyr bot som spiller), 401/403 eller utlogging.
  - «Gambinomafia nå»: `liveDataUpdate` (penger, bank, helse, kuler, poeng, `actionReady` for crime/extortion/robPlayer/carTheft/fightClub/travel, firmautbetaling, pokerresultat, flyangrep) og `menuCountersUpdate` fra den samme strømmen, bare i minnet. Ingen ekstra kall. Endring i penger i dag måles fra første verdi etter midnatt (`gm_cash_day`). Brukeren vil ikke ha meldinger, logg, forum eller chat.
  - Sperret inne: `actionReadyMenu: false` i strømmen. Da henter serveren Fight club-siden (låst når man er inne) hvert 2. min, fjerner `<script>` (oversettelsene inneholder alle sperretekstene) og leter etter spillets egne `shell.ACCESS_DENIED_*`-tekster (fengsel, sykehus, privatklinikk, bunker, helbreding, for svak). Viser spillets tekst og gjetter aldri. Sidene lagres i `data/sider/` (maks 10).
  - Nedtellinger for alle handlinger: `?side=my_page` (ingen k-nøkkel) har `<div class="countPlace">` med én `<div class="box">` per handling, `datasec="N"` = sekunder igjen og `m_msg`/`v_msg` = venter/klar (også Fengsel, Sykehus, Reise, Daglig oppdrag). Hentes ved oppstart, når penger på hånd går ned (lottolodd o.l.), hvert 15. s mens siden er åpen (`MYPAGE_EVERY`; leser også menytellerne `data-menu-counter` fra siden, raskere enn strømmens 30 s-tikk), når en handling går fra klar til brukt (`actionReady` true→false) og ved inn/ut av sperring, minst 5 s mellom. Bruk denne i stedet for handlingssidene, som har antibot-nøkler (`k=`).
  - Menyen «Vis» i panelet velger hvilke tall og handlinger som vises (localStorage `gmHide`, Daglig oppdrag skjult som standard).
  - Narkotikahandel: serveren leser `?side=drug_trafficking` ved oppstart, etter reise (`actionReady.travel` true→false) og når penger går ned i Medellin (kjøp), minst 5 s mellom. By fra sidefeltet (`By: <a href="/?side=travel">…`). «Alt kjøpt» = Kjøp-knappen (`action[buy]`) har `disabled` fra serveren. Da vises nedtelling til reise er klar, og varselet «du kan reise til Dubai nå» (lyd) kommer først når reise er klar (`actionReady.travel` eller Reise-nedtellingen på Min side). Ingen lenke. Brukeren reiser selv: ikke automatiser handlinger i spillet (§20).
  - Varsler i nettleseren (lyd + blinkende fanetittel; Notification krever https) for «FightClub kamp» og «FightClub trening». Kamp krever både at `fightReadyAt` er passert og at lobbyen har minst én motstander med `!isMine && !blocked`. Serveren henter state i det `fightReadyAt` passeres og hvert 30. s mens du er klar og siden er åpen, siden sparringpartnere kan forsvinne uten lobby-hendelse.
  - Fighter-data (level, XP, belte, `daily` treninger/XP-kamper, nedtellinger) lagres i `gm_fighter`. XP i dag = XP minus første verdi etter døgnskiftet (`gm_xp_day`).
  - Endepunkter: `POST /api/gm/connect {curl}`, `POST /api/gm/sync {full}`, `DELETE /api/gm`.
- Valgfri innstilling `FC_PASSWORD` gir HTTP Basic-auth. `FC_PLAYER` (standard HellFire123) brukes til å finne motstandernavnet.

## Installere lokalt på alle OS
`start.py` (Python 3.9+, bare stdlib) lager `.venv`, installerer requirements (Pillow, tzdata), setter `DATA_DIR=./data`, `HOST=127.0.0.1` (`--lan` = 0.0.0.0), `PYTHONUTF8=1`, finner Tesseract (PATH, `TESSERACT`, vanlige stier på Windows/macOS) og åpner nettleseren. Innpakninger: `Start Fight club.bat` (Windows, CRLF, winget-installerer Python om det mangler), `Start Fight club.command` (macOS), `start.sh` (Linux). Uten Tesseract virker alt unntatt skjermbilder (`ocr.TesseractMissing`). Startdata fra `seed.csv` bare med `FC_SEED=1` (satt i docker-compose for homeserv). Spillernavnet i OCR er `FC_PLAYER`, ellers kontoen som er koblet til.

## Testet i skyøkten
- Alle 390 rader fra 13 historikkbilder og 5 av 5 resultatvinduer ble lest riktig (Tesseract 5.3.4, eng).
- Duplikater, angre, sletting, manuell registrering, historikkfletting og CSV-eksport fungerte. Siden er sjekket med skjermbilder på desktop og mobil.
- Selve `docker build` er **ikke** testet. Basebildet er `python:3.12-slim-bookworm` med `tesseract-ocr`.

## Neste steg: få den opp på homeserv
Første forsøk feilet fordi `scp` ble kjørt på serveren i stedet for på PC-en.
1. På PC-en: `scp -r ~/Prosjekter/fightclub magnus@homeserv:~/` (bruk IP-en hvis `homeserv` ikke slås opp; finn den med `hostname -I` på serveren).
2. På serveren: `cd ~/fightclub && docker compose up -d --build`.
3. Åpne `http://<server-ip>:8090` og sjekk at ratingen viser 554 og at det står 213–185 totalt.
4. Be brukeren lime inn første side av Historikk én gang. Da får de tre kampene 05.12 15:53–15:55 (Frank Cali T, Salvatore D T, Mario Cassarino S) riktig tidspunkt og rating, som mangler i seed-dataene.

Hvis OCR-en bommer på serveren (en annen Tesseract-versjon), kjør `docker compose logs` og test med et bilde via `curl -X POST --data-binary @bilde.png http://localhost:8090/api/upload`.

## Bakgrunn
- Brukerens mål er Mester-ligaen (700). Ratingen var 554 kl. 17:22 den 05.12.2026.
- Ukespremien deles ut fredager kl. 20:00, og høyeste liga nådd i perioden gjelder. Brukeren ligger som Proff #1 for inneværende uke, så det kan lønne seg å ikke passere 700 før premien er delt ut.
- Det finnes også et Claude Sheets-regneark med de samme kampene. Det er erstattet av denne appen.
