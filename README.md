# Fight club

Statistikk for Fight club i Gambino Mafia. Kobles til din egen konto og henter kamper, rating og resten av spillet live. Skjermbilder av Fight club kan også limes inn.

## Installere på din egen maskin (Windows, macOS, Linux)

Du trenger **Python 3.9 eller nyere**. Resten ordner startskriptet selv: første gang lager det et eget Python-miljø i `.venv` og installerer det som trengs der. Ingenting installeres i systemet ellers.

| System | Slik starter du |
|---|---|
| **Windows** | Dobbeltklikk `Start Fight club.bat`. Mangler Python, installeres det med winget, og så dobbeltklikker du på nytt. |
| **macOS** | Dobbeltklikk `Start Fight club.command`. Første gang: høyreklikk og velg **Åpne** hvis macOS spør. Virker ikke dobbeltklikk, kjør `sh "Start Fight club.command"` i Terminal. |
| **Linux** | Kjør `./start.sh` (eller `sh start.sh`). |

Siden åpnes i nettleseren på `http://localhost:8090`. Trykk **Koble til kontoen din** og følg stegene i Innstillinger.

Vinduet som åpnes må stå åpent mens du bruker siden. Lukk det for å stoppe.

### Valg

```
python start.py --lan          la andre på hjemmenettet åpne siden
python start.py --port 8091    bruk en annen port
python start.py --no-browser   ikke åpne nettleseren
```

### Lese skjermbilder (valgfritt)

Innliming av skjermbilder krever Tesseract. Live-henting fra spillet virker uten.

| System | Kommando |
|---|---|
| Windows | `winget install UB-Mannheim.TesseractOCR` |
| macOS | `brew install tesseract` |
| Arch / CachyOS | `sudo pacman -S tesseract tesseract-data-eng` |
| Debian / Ubuntu | `sudo apt install tesseract-ocr` |

Start Fight club på nytt etterpå. Ligger Tesseract et annet sted, sett miljøvariabelen `TESSERACT` til full sti.

### Data

Alt lagres i mappen `data/` ved siden av startskriptet: kampene i `data/fightclub.db` og innloggingen til spillet. Ta vare på den mappen når du oppdaterer. `http://localhost:8090/api/export.csv` laster ned alle kamper.

## På en server med Docker

```
docker compose up -d --build
```

Åpne `http://<serverens-ip>:8090`. Dataene ligger i `data/` ved siden av `docker-compose.yml`.

| Variabel | Standard | Hva den gjør |
|---|---|---|
| `FC_PASSWORD` | tom | Passord for siden (bruk det hvis den skal nås utenfra) |
| `FC_PLAYER` | kontoen som er koblet til | Spillernavnet ditt, for å skille deg fra motstanderen i skjermbilder |
| `FC_SEED` | av | `1` legger inn HellFire123s gamle kamper når databasen er tom |
| `FC_TZ` | `Europe/Oslo` | Tidssone |
