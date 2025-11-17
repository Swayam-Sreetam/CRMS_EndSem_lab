# ---------- builder ----------
FROM node:18-alpine AS builder
WORKDIR /app

# Copy lock and manifest first for better caching
COPY package*.json ./
# If you use pnpm/yarn, change this line accordingly
RUN npm ci --silent

# Copy source and build
COPY . .
# Vite builds into "dist" by default
RUN npm run build

# ---------- runtime ----------
FROM nginx:stable-alpine AS runtime

# Remove default site
RUN rm -rf /usr/share/nginx/html/*

# Copy built files from builder
COPY --from=builder /app/dist /usr/share/nginx/html

# Optional: copy custom nginx config for SPA routing (see nginx.conf below)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
