FROM nginxinc/nginx-unprivileged:alpine

USER 0
RUN apk update && apk upgrade --no-cache

COPY --chown=101:101 index.html /usr/share/nginx/html/index.html

USER 101
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/ || exit 1
