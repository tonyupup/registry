# Use the upstream prebuilt Moli release instead of compiling the Rust workspace.
FROM debian:bookworm-slim AS release

ARG TARGETARCH
ARG MOLI_VERSION=1.1.37
ARG MOLI_X86_64_SHA256=ed63ac9dcb83c8a0513fa6f3c5e0bf573eaf7e749555c8fe5dc42b9a48fa0203
ARG MOLI_AARCH64_SHA256=a5fba551a2085fab6d5e509ed514934047f28893843574c247399f383b0bf27e

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    rm -rf /var/lib/apt/lists/*; \
    case "$TARGETARCH" in \
        amd64) target=x86_64-unknown-linux-gnu; sha256="$MOLI_X86_64_SHA256" ;; \
        arm64) target=aarch64-unknown-linux-gnu; sha256="$MOLI_AARCH64_SHA256" ;; \
        *) echo "unsupported target architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    archive="moli-${target}.tar.gz"; \
    curl --proto '=https' --tlsv1.2 -fsSL --retry 3 \
        "https://github.com/lexmount/moli/releases/download/v${MOLI_VERSION}/${archive}" \
        -o "/tmp/${archive}"; \
    echo "${sha256}  /tmp/${archive}" | sha256sum -c -; \
    mkdir -p /opt/moli; \
    tar -xzf "/tmp/${archive}" -C /opt/moli --strip-components=1; \
    test -x /opt/moli/moli

FROM debian:bookworm-slim

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates fonts-dejavu-core fonts-noto-cjk libfontconfig1 libfreetype6 libstdc++6; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd --gid 10001 --system moli; \
    useradd --uid 10001 --gid moli --create-home --home-dir /home/moli --system moli

COPY --from=release /opt/moli/ /opt/moli/

USER moli
EXPOSE 9222
ENTRYPOINT ["/opt/moli/moli", "serve", "--host", "0.0.0.0"]
