FROM node:22-alpine

WORKDIR /app

COPY services/order-service/package*.json ./

RUN npm ci --omit=dev

COPY services/order-service/src ./src

EXPOSE 3003

CMD ["npm", "start"]
