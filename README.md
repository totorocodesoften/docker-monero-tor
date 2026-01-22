# Docker monero tor
Runs a basic monero over tor node using docker
## Using it
To use it simply pull it:

```bash
docker pull ghcr.io/totorocodesoften/docker-monero-tor:latest
```

Then run it

```bash
docker run -v tor-data:/var/lib/tor/monero_service -v monero-data:/root/.bitmonero -e LOG_LEVEL=4 ghcr.io/totorocodesoften/docker-monero-tor:latest
```
## Building it
First clone the repo:
```bash
git clone https://github.com/totorocodesoften/docker-monero-tor.git
```

Build it
```bash
git buildx build -t ghcr.io/totorocodesoften/docker-monero-tor:latest .
```

Run it
```bash
docker run -v tor-data:/var/lib/tor/monero_service -v monero-data:/root/.bitmonero -e LOG_LEVEL=4 ghcr.io/totorocodesoften/docker-monero-tor:latest
```
