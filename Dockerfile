# Standalone Freenet node for CapRover: one node, shared by the apps on the same VPS (Radica attester, FreeTunes bot, ...).
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
# Freenet's official installer: a prebuilt binary, no compiling
RUN curl -fsSL https://freenet.org/install.sh -o /tmp/install.sh \
 && FREENET_INSTALL_DIR=/usr/local/bin FREENET_NO_SERVICE=1 bash /tmp/install.sh && rm /tmp/install.sh
# The client API has no authentication: listen on the container's interfaces so other CapRover apps reach it over the
# private overlay network (the node accepts RFC1918 sources only by default). Never publish port 7509 on the host.
ENV FREENET_WS_API_ADDRESS=0.0.0.0
EXPOSE 7509
COPY start.sh /start.sh
CMD ["bash", "/start.sh"]
