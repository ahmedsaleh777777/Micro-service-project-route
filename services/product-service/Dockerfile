FROM node:22-alpine

WORKDIR /app

COPY services/product-service/package*.json ./

RUN npm ci --omit=dev

COPY services/product-service/src ./src

EXPOSE 3002

CMD ["npm", "start"]
