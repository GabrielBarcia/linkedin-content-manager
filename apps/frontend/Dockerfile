FROM node:18-alpine

WORKDIR /app

# Enable Next.js telemetry if desired, or disable it
ENV NEXT_TELEMETRY_DISABLED 1

# Install dependencies first (for better caching)
COPY package.json package-lock.json* ./
RUN npm ci

# Copy the rest of the application
COPY . .

# Build the Next.js application
RUN npm run build

EXPOSE 3000

CMD ["npm", "start"]
