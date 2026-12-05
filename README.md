# Fight club

Statistikk for Fight club i Gambino Mafia. Siden kobles til din egen konto og henter kamper, rating og resten av spillet live. Du kan også lime inn skjermbilder av Fight club.

Alt kjører på din egen maskin. Ingenting sendes noe annet sted enn til gambinomafia.no.

---

## Oppsett, steg for steg

Gjør stegene i rekkefølge. Det tar 5–10 minutter første gang.

### Steg 1: Last ned Fight club

Velg én av måtene.

**A. Som ZIP-fil (enklest)**
1. Gå til repoet på GitHub og logg inn. Repoet er privat, så du må ha fått tilgang.
2. Trykk den grønne knappen **Code** og velg **Download ZIP**.
3. Pakk ut ZIP-filen der du vil ha programmet, for eksempel i Dokumenter. Windows: høyreklikk og velg **Pakk ut alle**. macOS og Linux: dobbeltklikk.

**B. Med Git**
1. Installer Git fra <https://git-scm.com/downloads> hvis du ikke har det.
2. Åpne et terminalvindu og kjør:
   ```
   git clone https://github.com/mania080/fightclub.git
   ```

### Steg 2: Installer Python

Fight club trenger **Python 3.9 eller nyere**. Sjekk først om du allerede har det, i et terminalvindu (Windows: **Ledetekst** eller **PowerShell**, macOS: **Terminal**):

| System | Kommando | Riktig svar |
|---|---|---|
| Windows | `py --version` | `Python 3.9` eller høyere |
| macOS / Linux | `python3 --version` | `Python 3.9` eller høyere |

Får du en feilmelding eller en lavere versjon: last ned og installer siste versjon fra **<https://www.python.org/downloads/>**. Siden har installasjonsprogram for Windows og macOS, og lenker til instruksjoner for Linux.

- **Windows:** kryss av for **Add python.exe to PATH** nederst i det første vinduet i installasjonen.
- **macOS:** åpne den nedlastede `.pkg`-filen og følg stegene.

Startskriptet viser deg også til den siden hvis Python mangler.

### Steg 3: Start Fight club

Åpne mappen du lastet ned i steg 1.

| System | Slik starter du |
|---|---|
| **Windows** | Dobbeltklikk `Start Fight club.bat`. Advarer Windows om ukjent program, velger du **Mer informasjon** og så **Kjør likevel**. |
| **macOS** | Høyreklikk `Start Fight club.command` og velg **Åpne**, og bekreft med **Åpne**. Fra neste gang holder det å dobbeltklikke. |
| **Linux** | Åpne et terminalvindu i mappen og kjør `sh start.sh`. |

Virker ikke det, kan du starte det samme fra et terminalvindu i mappen på alle systemer:

```
python3 start.py        (macOS / Linux)
py start.py             (Windows)
```

Første gang lager skriptet et eget Python-miljø i mappen `.venv` og laster ned to pakker (Pillow og tzdata). Ingenting annet på maskinen endres. Etterpå åpnes **<http://localhost:8090>** i nettleseren.

Vinduet som åpnes må stå åpent mens du bruker siden. Lukk det, eller trykk Ctrl+C, for å stoppe.

### Steg 4: Koble til kontoen din

Fight club bruker innloggingen din fra nettleseren for å lese tallene dine. Det leser bare og trykker aldri noe i spillet for deg.

1. Logg inn på gambinomafia.no og åpne **Fight club** i spillet.
2. Trykk **F12** (macOS: **Cmd + Alt + I**) for å åpne utviklerverktøyene, og velg fanen **Nettverk** / **Network**.
3. Last inn siden på nytt (**F5**, macOS: **Cmd + R**).
4. Skriv `fightClub` i filterfeltet. Høyreklikk på raden **state**, og velg:
   - **Firefox:** **Kopier verdi** → **Kopier som cURL**. På Windows virker både «(Windows)» og «(POSIX)».
   - **Chrome / Edge:** **Copy** → **Copy as cURL (bash)**.
5. Gå tilbake til Fight club på `localhost:8090`, åpne **Innstillinger**, lim inn og trykk **Koble til**.

Innloggingen lagres bare i mappen `data/` på din egen maskin. Logger du ut av spillet, slutter hentingen, og du kobler til på nytt på samme måte.

### Steg 5 (valgfritt): Lese skjermbilder

Live-hentingen i steg 4 virker uten dette. Vil du også kunne lime inn skjermbilder, trenger du programmet **Tesseract OCR**. Instruksjoner for hvert system finner du på:

**<https://tesseract-ocr.github.io/tessdoc/Installation.html>**

Start Fight club på nytt etterpå. Skriptet finner Tesseract selv hvis det ligger i PATH eller på standardstedet. Ligger det et annet sted, setter du miljøvariabelen `TESSERACT` til full sti til programfilen.

---

## Oppdatere

Dataene dine ligger i mappen `data/`. Den må du ta vare på.

- **Lastet ned som ZIP:** last ned ny ZIP og pakk den ut. Kopier mappen `data/` fra den gamle mappen over i den nye.
- **Med Git:** kjør `git pull` i mappen.

Start som vanlig etterpå.

## Valg ved oppstart

```
python3 start.py --lan          la andre på hjemmenettet åpne siden
python3 start.py --port 8091    bruk en annen port
python3 start.py --no-browser   ikke åpne nettleseren
```

(På Windows: `py` i stedet for `python3`.)

## Når noe ikke virker

| Melding / problem | Løsning |
|---|---|
| «Python 3 mangler» eller «trenger Python 3.9 eller nyere» | Steg 2 |
| «Port 8090 er i bruk» | Start med `--port 8091` og åpne `http://localhost:8091` |
| «Installasjonen feilet» | Første start må ha internett for å laste ned pakkene. Prøv igjen. |
| «mangler modulen venv» | Installer Python på nytt fra <https://www.python.org/downloads/> |
| «Tesseract mangler» | Gjelder bare skjermbilder, se steg 5 |
| Siden henter ikke lenger fra spillet | Du er logget ut av spillet. Koble til på nytt (steg 4). |

Kampene kan lastes ned som regneark fra `http://localhost:8090/api/export.csv`.

---

## På en server med Docker

Krever Docker med Compose, se <https://docs.docker.com/get-docker/>.

```
docker compose up -d --build
```

Åpne `http://<serverens-ip>:8090`. Dataene ligger i `data/` ved siden av `docker-compose.yml`. Tesseract er med i Docker-bildet.

| Variabel | Standard | Hva den gjør |
|---|---|---|
| `FC_PASSWORD` | tom | Passord for siden (bruk det hvis den skal nås utenfra) |
| `FC_PLAYER` | kontoen som er koblet til | Spillernavnet ditt, for å skille deg fra motstanderen i skjermbilder |
| `FC_SEED` | av | `1` legger inn HellFire123s gamle kamper når databasen er tom |
| `FC_TZ` | `Europe/Oslo` | Tidssone |
