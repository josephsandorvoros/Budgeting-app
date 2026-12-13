# Stage 1: Build the React/Vite frontend
FROM node:20-bookworm-slim AS frontend-builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2: Slim Python runtime for FastAPI + built frontend
FROM python:3.11-slim-bookworm
WORKDIR /app

RUN pip install --no-cache-dir "fastapi>=0.100.0" "uvicorn[standard]>=0.23.0"

COPY backend/ ./backend/
COPY --from=frontend-builder /app/dist ./dist

ENV BUDGET_HOST=0.0.0.0
ENV BUDGET_PORT=8765
EXPOSE 8765

CMD ["python", "backend/main.py"]

