#!/bin/sh
set -eu

mkdir -p /var/log/munio
touch /var/log/munio/opnsense.log

rsyslogd -n &
RSYSLOG_PID=$!

cleanup() {
    kill "$RSYSLOG_PID" 2>/dev/null || true
    wait "$RSYSLOG_PID" 2>/dev/null || true
}

trap cleanup INT TERM

while kill -0 "$RSYSLOG_PID" 2>/dev/null; do
    sleep 300 &
    wait $! || true

    if kill -0 "$RSYSLOG_PID" 2>/dev/null; then
        logrotate -s /var/lib/logrotate/status /etc/logrotate.d/munio
    fi
done

wait "$RSYSLOG_PID"
