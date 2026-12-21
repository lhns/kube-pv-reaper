FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

# TARGETARCH is provided by buildx (amd64 / arm64).
ARG TARGETARCH
ARG KUBECTL_VERSION=v1.37.2

RUN apk add --no-cache jq curl ca-certificates \
 && KUBECTL_URL="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl" \
 && curl -fsSLo /usr/local/bin/kubectl "${KUBECTL_URL}" \
 && echo "$(curl -fsSL "${KUBECTL_URL}.sha256")  /usr/local/bin/kubectl" | sha256sum -c - \
 && chmod +x /usr/local/bin/kubectl

COPY reaper.sh /usr/local/bin/reaper.sh
RUN chmod +x /usr/local/bin/reaper.sh

# Only reads the mounted ServiceAccount token and calls the API — no local writes.
USER 65534:65534

ENTRYPOINT ["/bin/sh", "/usr/local/bin/reaper.sh"]
