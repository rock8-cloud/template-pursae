FROM alpine:3.22

ARG TARGETARCH
ARG PURSAE_VERSION=0.6.6

RUN apk add --no-cache ca-certificates tzdata \
    && arch="${TARGETARCH:-amd64}" \
    && base="https://github.com/pursae/pursae/releases/download/v${PURSAE_VERSION}" \
    && wget -q -O /tmp/SHA256SUMS "${base}/SHA256SUMS" \
    && wget -q -O "/tmp/pursae-linux-${arch}" "${base}/pursae-linux-${arch}" \
    && (cd /tmp && grep " pursae-linux-${arch}\$" SHA256SUMS | sha256sum -c -) \
    && install -m 0755 "/tmp/pursae-linux-${arch}" /usr/local/bin/pursae \
    && rm /tmp/SHA256SUMS "/tmp/pursae-linux-${arch}" \
    && adduser -D -u 10001 pursae \
    && mkdir -p /data/uploads \
    && chown -R pursae /data

COPY entrypoint.sh /usr/local/bin/pursae-entrypoint
RUN chmod 0755 /usr/local/bin/pursae-entrypoint

USER pursae

# Container disk is wiped on every redeploy: core updates ship by bumping PURSAE_VERSION, media lives in S3.
ENV PURSAE_ADDR=:8080 \
    PURSAE_UPLOADS_DIR=/data/uploads \
    PURSAE_HUB=off

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/pursae-entrypoint"]
