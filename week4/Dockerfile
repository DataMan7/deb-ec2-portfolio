FROM debian:bookworm-slim
LABEL maintainer='ops@turing.com'
LABEL version='1.0.1'
LABEL description='Turing AI Training Coordinator'
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y bash coreutils \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN useradd -r -s /bin/false -d /nonexistent -c 'Turing' turing

COPY turing-coordinator_1.0.1-1_all.deb /tmp/
RUN dpkg -i /tmp/turing-coordinator_1.0.1-1_all.deb || true && \
    rm /tmp/*.deb

# CRITICAL: Ensure binary is executable
RUN chmod +x /usr/local/bin/turing-coordinator

RUN mkdir -p /var/log/turing && chown turing:turing /var/log/turing

USER turing
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD test -f /usr/local/bin/turing-coordinator && test -f /etc/turing/coordinator.conf

CMD ["/usr/local/bin/turing-coordinator"]
