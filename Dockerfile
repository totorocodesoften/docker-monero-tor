FROM debian:bookworm-slim
RUN apt update && apt upgrade -y && apt install -y lbzip2 ca-certificates wget bash tor gnupg gnupg-agent curl
RUN useradd tor
RUN mkdir -p /var/lib/tor/monero_service/ && \
    chown -R tor:tor /var/lib/tor && \
    chmod 700 /var/lib/tor/monero_service && \
    chmod 700 /var/lib/tor

RUN <<EOF cat > /etc/tor/torrc 
DataDirectory /var/lib/tor
HiddenServiceDir /var/lib/tor/monero_service/ 
HiddenServicePort 18089 127.0.0.1:18089 
HiddenServicePort 9332 127.0.0.1:9332 
User tor
EOF

RUN <<EOF cat > /etc/tor/torsocks.conf 
TorAddress 127.0.0.1
TorPort 9050
OnionAddrRange 127.42.42.0/24
EOF
WORKDIR /tmp
RUN curl https://raw.githubusercontent.com/monero-project/monero/master/utils/gpg_keys/binaryfate.asc | gpg --import 
RUN gpg --list-key '81AC591FE9C4B65C5806AFC3F0AF4D462A0BDF92'
RUN wget https://downloads.getmonero.org/cli/linux64 -O monero-archive
RUN curl -A "Mozilla/5.0 (X11; Linux x86_64; rv:60.0) Gecko/20100101 Firefox/81.0" https://www.getmonero.org/downloads/hashes.txt -o hashes.txt
RUN cat hashes.txt && gpg --verify hashes.txt
RUN grep $(sha256sum monero-archive) hashes.txt 
RUN tar xvf monero-archive
RUN rm monero-archive hashes.txt
RUN mv monero-x86_64-linux-gnu-* monero-bin
RUN <<EOF cat > /usr/local/bin/entrypoint.sh
#!/bin/bash
tor -f /etc/tor/torrc --runasdaemon 1

echo "Waiting for Tor to generate hostname..."
while [ ! -f /var/lib/tor/monero_service/hostname ]; do
  sleep 1
done

ONION_ADDR=\$(cat /var/lib/tor/monero_service/hostname)
echo "Tor is up! Onion Address: \$ONION_ADDR"

chmod +x ./monero-bin/monerod
echo Log level:  \${LOG_LEVEL:-4}
exec ./monero-bin/monerod \\
  --p2p-bind-ip 127.0.0.1 \\
  --no-igd \\
  --hide-my-port \\
  --proxy 127.0.0.1:9050 \\
  --bootstrap-daemon-proxy 127.0.0.1:9050 \\
  --anonymous-inbound "\$ONION_ADDR:18089,127.0.0.1:18089,25" \\
  --tx-proxy tor,127.0.0.1:9050,16 \\
  --non-interactive
  --log-level \${LOG_LEVEL:-4}
EOF
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

