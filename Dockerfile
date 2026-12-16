FROM node:22-alpine AS builder

WORKDIR /app

COPY package.json yarn.lock .yarnrc.yml ./
COPY .yarn/releases ./.yarn/releases
COPY prisma ./prisma
RUN yarn install --immutable

COPY tsconfig.json nest-cli.json ./
COPY src ./src
RUN yarn build

FROM node:22-alpine

WORKDIR /app

COPY package.json yarn.lock .yarnrc.yml ./
COPY .yarn/releases ./.yarn/releases
COPY prisma ./prisma
# The Prisma CLI is a dev dependency, so copy in the client the builder generated
RUN yarn workspaces focus --production && yarn cache clean --all
COPY --from=builder /app/node_modules/.prisma ./node_modules/.prisma
COPY --from=builder /app/dist ./dist

CMD ["node", "dist/main"]
