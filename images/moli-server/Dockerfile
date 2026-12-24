# Use the upstream prebuilt Moli release instead of compiling the Rust workspace.
FROM debian:bookworm-slim AS release

ARG TARGETARCH
ARG MOLI_VERSION=1.1.35
ARG MOLI_X86_64_SHA256=e159031746519639418e8f608d7fd5eb87000832e8298bdd3ba1896f106b7df0
ARG MOLI_AARCH64_SHA256=9145a555f9cc2134d50cd3df8fe05a2cef3d83306a61341eb1a328ee185e3453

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
