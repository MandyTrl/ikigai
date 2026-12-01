#### ÉTAPE 1 : installer les dépendances ####
# On ne copie que package.json et yarn.lock : cette couche n'est refaite que si ces deux fichiers changent (cache Docker)
FROM node:24-slim AS dependencies
WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn


#### ÉTAPE 2 : build de l'application (cette étape sera jetée) ####
FROM node:24-slim AS build
WORKDIR /app
# Récupère les dépendances installées à l'étape 1
COPY --from=dependencies /app/node_modules ./node_modules
# Copie le code (le .dockerignore empêche d'embarquer le node_modules local)
COPY . .
# Génère les fichiers de production dans .next (mode standalone)
RUN yarn build


#### ÉTAPE 3 : image finale (runtime), uniquement le nécessaire pour FAIRE TOURNER l'app ####
FROM node:24-slim AS run
WORKDIR /app
# Serveur Next.js autonome (server.js + dépendances minimales)
COPY --from=build /app/.next/standalone ./
# Fichiers statiques et dossier public, non inclus dans standalone
COPY --from=build /app/.next/static ./.next/static
COPY --from=build /app/public ./public
EXPOSE 3000 
# Lance le serveur standalone directement (pas de package.json, donc pas de yarn start)
CMD ["node", "server.js"]
