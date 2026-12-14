FROM node:25-alpine

RUN apk add --no-cache git

WORKDIR /app

# Clone NodeLink v3.9.0 and apply ISRC-skip patch for JioSaavn/Gaana + Apple Music fallback
RUN git clone --branch v3.9.0 --depth 1 https://github.com/PerformanC/NodeLink.git .
COPY patch-isrc.mjs ./patch-isrc.mjs
RUN node patch-isrc.mjs && rm patch-isrc.mjs

# Install dependencies and update core packages at build time (runtime auto-update is disabled in patch-isrc.mjs)
RUN npm install --allow-git=all --ignore-scripts && \
    npm install @toddynnn/voice-opus@latest github:PerformanC/voice --no-save --allow-git=all --ignore-scripts

# Copy custom configuration (YouTube & SoundCloud disabled; JioSaavn + Gaana + Spotify + Apple Music + Bandcamp + FloweryTTS)
COPY config.ts ./config.ts

EXPOSE 25582

ENV NODE_ENV=production \
    NODELINK_SERVER_HOST=0.0.0.0 \
    NODELINK_CLUSTER_ENABLED=false

CMD ["sh", "-c", "NODELINK_SERVER_PORT=${PORT:-25582} node --dns-result-order=ipv4first --experimental-strip-types src/index.ts"]
