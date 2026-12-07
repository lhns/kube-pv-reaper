FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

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
