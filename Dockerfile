FROM node:18-alpine
WORKDIR /app
COPY app/package.json app/package-lock.json* ./
RUN npm ci --omit=dev || npm install --omit=dev
COPY app/ ./
EXPOSE 3000
CMD ["npm","start"]
