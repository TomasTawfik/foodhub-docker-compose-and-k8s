FROM node:24-alpine@sha256:da569d43a16b0fb87cfd57abdbf55e8bf7175a19683ebca4328bbddb68061a4c

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY --chown=1000:1000 . .

USER 1000:1000

EXPOSE 3000

CMD ["npm", "start"]
