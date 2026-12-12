FROM node:22-alpine

WORKDIR /app

COPY services/gateway/package*.json ./

RUN npm ci --omit=dev

COPY services/gateway/src ./src

COPY frontend ./frontend

ENV FRONTEND_DIR=/app/frontend

EXPOSE 8080

CMD ["npm", "start"]
