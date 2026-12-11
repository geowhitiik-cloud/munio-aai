FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends rsyslog logrotate \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/log/munio

COPY rsyslog.conf /etc/rsyslog.conf
COPY logrotate.conf /etc/logrotate.d/munio
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod 755 /usr/local/bin/entrypoint.sh \
    && chmod 644 /etc/logrotate.d/munio

EXPOSE 514/tcp

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
