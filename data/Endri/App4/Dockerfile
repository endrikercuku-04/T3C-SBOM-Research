FROM docker.io/node:22-alpine

ENV HOST=0.0.0.0
ENV PORT=3000

WORKDIR /app

RUN apk add --no-cache openssl

RUN addgroup --system api && \
    adduser --system -G api api

COPY dist/api api
COPY src/prisma/schema.prisma api/prisma/schema.prisma

RUN chown -R api:api .

RUN npm --prefix api --omit=dev -f install

WORKDIR /app/api

RUN npx --yes prisma@4.16.2 generate --schema=prisma/schema.prisma

CMD ["node", "main.js"]