FROM node:24-alpine

RUN apk add --no-cache socat && \
    npm install -g codex-multi-auth@2.27.1

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV CODEX_HOME=/codex-home \
    ROUTER_PORT=44653 \
    PUBLIC_PORT=45678

EXPOSE 45678
CMD ["/entrypoint.sh"]
