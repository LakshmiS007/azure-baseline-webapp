FROM node:24-alpine
ENV NODE_ENV=production
WORKDIR /app

# 4. Copy ONLY package files first (lets Docker cache the npm install step)
COPY package*.json ./

# 5. Install exact versions from the lock file, skip dev tools, clean the cache
RUN npm ci --omit=dev && npm cache clean --force

# 6. Copy the app code, owned by the non-root 'node' user
COPY --chown=node:node src ./src

# 7. Run as the 'node' user, not root (security)
USER node

# 8. Document that the app listens on port 3000
EXPOSE 3000

# 9. Docker checks /health every 30s; if it fails 3 times the container is "unhealthy"
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

# 10. Command that starts the app
CMD ["node", "src/server.js"]
