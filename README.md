# Esercizio Docker – Meteofinder

Sito web con server Node.js (Express) e pagine HTML: home, login, registrazione, about e una pagina meteo che interroga l'API di [OpenWeatherMap](https://openweathermap.org/).
Il server viene impacchettato in un'immagine Docker e avviato in un container, come nella parte 2 della dispensa su Docker.

## Struttura

```
esercizio 4/
├── frontend/public/      pagine HTML, CSS e JS (originale, usato da "node" in locale)
└── backend/
    ├── src/server.js     server Express sulla porta 3000
    ├── frontend/public/  copia del frontend, inclusa nell'immagine Docker
    ├── dockerfile        istruzioni per costruire l'immagine
    ├── .dockerignore     file esclusi dall'immagine (node_modules, .env)
    └── package.json
```

La build Docker vede solo i file dentro `backend/`, per questo il frontend è copiato anche lì.
Se modifichi una pagina in `frontend/`, ricopiala in `backend/frontend/` prima di rifare la build.

## Pagine

| Percorso   | Metodo | Cosa fa                                                  |
|------------|--------|----------------------------------------------------------|
| `/`        | GET    | home                                                     |
| `/login`   | GET    | pagina di login                                          |
| `/login`   | POST   | controllo dimostrativo (utente `admin`, password `1234`) |
| `/signin`  | GET    | pagina di registrazione                                  |
| `/about`   | GET    | pagina about                                             |
| `/weather` | GET    | pagina meteo                                             |
| `/weather` | POST   | riceve `city` e restituisce il meteo in JSON             |

## Chiave API

La pagina meteo richiede una chiave gratuita di OpenWeatherMap.
La chiave **non** è nel codice: va messa in un file `backend/.env` (escluso da git e dall'immagine):

```
OPENWEATHER_KEY=la_tua_chiave
```

## Avvio senza Docker

```
cd backend
npm install
node --env-file=.env src/server.js
```

Poi apri http://localhost:3000

## Avvio con Docker

Serve Docker in esecuzione, in uno dei due modi della dispensa:

- **Strada a – Docker Desktop:** avvia l'applicazione e aspetta che il motore sia pronto.
- **Strada b – Ubuntu (WSL):** apri `bash` e avvia il servizio con `sudo systemctl start docker`.

Dalla cartella `backend`:

```
docker build -t meteofinder:1.0 .
docker run -d -p 3000:3000 --env-file .env meteofinder:1.0
```

Poi apri http://localhost:3000

Comandi utili:

```
docker ps -a                 # container presenti e il loro stato
docker stop <nome>           # ferma un container
docker rm <nome>             # cancella un container fermo
docker images                # immagini presenti
docker rmi <image_id>        # cancella un'immagine
sudo systemctl stop docker docker.socket   # spegne Docker in Ubuntu
```

Docker Desktop e il Docker di Ubuntu sono separati: ognuno ha le sue immagini e i suoi container.
Non avviare container sulla porta 3000 in entrambi contemporaneamente.

## Il Dockerfile

```dockerfile
FROM node:24                 # immagine base con Node.js
WORKDIR /backend             # cartella di lavoro nel container
COPY package*.json ./        # copia package.json e package-lock.json
RUN npm install              # installa le dipendenze
COPY . .                     # copia il resto dell'applicazione
COPY frontend /frontend      # server.js cerca le pagine in ../../frontend/public
EXPOSE 3000                  # porta su cui ascolta il server
CMD ["node", "src/server.js"]
```

Differenze dalla dispensa:
- `node:24` invece di `node:17`, perché Express 5 richiede Node 18 o superiore.
- `src/server.js` invece di `server.js`, perché il server sta nella cartella `src`.
- la riga `COPY frontend /frontend`, perché il server serve anche le pagine HTML.
