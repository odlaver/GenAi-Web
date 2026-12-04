# Satu container: build Vite, sajikan lewat vite preview
FROM node:22-alpine

# Jalan sebagai user node, bukan root
RUN mkdir -p /app && chown node:node /app
WORKDIR /app
USER node
ENV NODE_ENV=production

# Layer dependency terpisah agar ter-cache
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --include=dev

COPY --chown=node:node . .
RUN npm run build

# Port, healthcheck, dan perintah start
EXPOSE 4173
HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=3 \
  CMD wget -qO- http://127.0.0.1:4173/api/health || exit 1
CMD ["npm", "run", "preview", "--", "--host", "0.0.0.0", "--port", "4173"]
