# Usa un'immagine base di Node.js
FROM node:24

# Imposta la directory di lavoro nel container
WORKDIR /app

# Copia i file package.json e package-lock.json
COPY backend/package*.json ./backend/

WORKDIR /app/backend

# Installa le dipendenze
RUN npm install

WORKDIR /app

# Copia il resto dell'applicazione
COPY . .

# Espone la porta su cui il server Node.js sarà in ascolto
EXPOSE 3000

# Comando per avviare l'applicazione
CMD ["node", "backend/src/server.js"]

