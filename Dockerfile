# cloudflared on Alpine, so a start script can read the target from config/url.txt
FROM cloudflare/cloudflared:2026.10.0 AS cf

FROM alpine:3.20
COPY --from=cf /usr/local/bin/cloudflared /usr/local/bin/cloudflared
COPY start.sh /start.sh
ENTRYPOINT ["/bin/sh", "/start.sh"]
