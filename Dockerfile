FROM node:25-alpine

RUN apk add --no-cache git

WORKDIR /app

# Clone NodeLink v3.9.0
RUN git clone --branch v3.9.0 --depth 1 https://github.com/PerformanC/NodeLink.git .

# Install dependencies (allow git-based packages and skip dev husky prepare hook)
RUN npm install --allow-git=all --ignore-scripts

# Copy custom configuration (YouTube & SoundCloud disabled; JioSaavn + Gaana + Spotify + Apple Music + Bandcamp + FloweryTTS)
COPY config.ts ./config.ts

EXPOSE 25582

ENV NODE_ENV=production \
    NODELINK_SERVER_HOST=0.0.0.0 \
    NODELINK_CLUSTER_ENABLED=false

CMD ["sh", "-c", "NODELINK_SERVER_PORT=${PORT:-25582} npm start"]
