
# ============================================
# STAGE 1: Official Metabase application
# ============================================
FROM metabase/metabase:v0.65.6 AS metabase-source

# ============================================
# STAGE 2: Secure Java 25 runtime
# ============================================
FROM eclipse-temurin:25-jre-alpine

LABEL maintainer="DevOps"
LABEL application="Metabase"
LABEL version="0.65.6"

WORKDIR /app

# ============================================
# Install and patch Alpine packages
# ============================================

# Install and update Alpine security packages
RUN apk update && \
    apk upgrade --no-cache && \
    apk add --no-cache \
        ca-certificates \
        fontconfig \
        ttf-dejavu && \
    apk info -v | grep -i expat

# ============================================
# Create non-root application user
# ============================================
RUN addgroup -S -g 2000 metabase && \
    adduser -S -D -H -u 2000 \
        -G metabase metabase && \
    mkdir -p /app /plugins /tmp && \
    chown -R 2000:2000 /app /plugins /tmp

# ============================================
# Copy official Metabase application
# ============================================
COPY --from=metabase-source \
     --chown=2000:2000 \
     /app/metabase.jar /app/metabase.jar

# ============================================
# Security: Non-root execution
# ============================================
USER 2000:2000

# Metabase port
EXPOSE 3000

# ============================================
# Start Metabase
# ============================================
ENTRYPOINT ["java", "--add-opens=java.base/java.nio=ALL-UNNAMED", "-jar", "/app/metabase.jar"]
