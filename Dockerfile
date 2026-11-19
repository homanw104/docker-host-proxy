FROM alpine:latest AS build

RUN apk add --no-cache \
    build-base \
    git \
    libevent-dev \
    linux-headers \
    openssl-dev

RUN git clone --depth 1 --branch release-0.72 https://github.com/semigodking/redsocks.git /src
WORKDIR /src
RUN make DISABLE_SHADOWSOCKS=true

FROM alpine:latest

RUN grep -q '^redsocks:' /etc/group || addgroup -S redsocks; \
    grep -q '^redsocks:' /etc/passwd || adduser -S redsocks -G redsocks
RUN apk add --no-cache \
    iproute2-ss \
    libevent \
    openssl \
    iptables

COPY --from=build /src/redsocks2 /usr/bin/redsocks
COPY redsocks.conf /etc/redsocks/redsocks.conf
COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
