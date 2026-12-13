FROM node:20-bookworm-slim

# Install Python 3, pip, and procps (so concurrently doesn't crash on `ps`)
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    procps \
    && ln -s /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Node dependencies & build frontend
COPY package*.json ./
RUN npm ci

# Install Python backend dependencies (if backend/requirements.txt exists)
COPY backend/requirements.txt ./backend/requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r backend/requirements.txt

# Copy full repo and build Vite production bundle
COPY . .
RUN npm run build

# Expose Vite/app port (adjust if vite.config.js uses a different port)
EXPOSE 5173

# Start backend and frontend (make sure vite listens on 0.0.0.0)
CMD ["npx", "concurrently", "-k", "python backend/main.py", "npx vite preview --host 0.0.0.0 --port 5173"]
