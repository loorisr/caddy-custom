ARG CADDY_VERSION=2

# Le builder tourne sur l'archi de la machine de build et cross-compile (pas d'émulation QEMU).
FROM --platform=$BUILDPLATFORM caddy:${CADDY_VERSION}-builder AS builder

ARG TARGETOS
ARG TARGETARCH
ARG OVH_VERSION=latest
ARG IPINFO_VERSION=latest
ARG SABLIER_VERSION=latest

RUN GOOS=${TARGETOS} GOARCH=${TARGETARCH} xcaddy build \
    --with github.com/caddy-dns/ovh@${OVH_VERSION} \
    --with github.com/oltdaniel/caddy-ipinfo-free@${IPINFO_VERSION} \
    --with github.com/sablierapp/sablier-caddy-plugin@${SABLIER_VERSION}

FROM caddy:${CADDY_VERSION}

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
