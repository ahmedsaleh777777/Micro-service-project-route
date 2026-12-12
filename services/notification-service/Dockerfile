FROM node:22-alpine

WORKDIR /app

COPY services/notification-service/package*.json ./

RUN npm ci --omit=dev

COPY services/notification-service/src ./src

EXPOSE 3004

CMD ["npm", "start"]
