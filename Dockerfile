FROM ubuntu:24.04 AS release
ARG CLC2_VERSION=32.0.1
ARG CLC2_SHA256=3da81a249b5f879b7e153f6f2f9d58db26c442dad8d98962e97e2c9487f25bb6
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl tar \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL --retry 3 -o /tmp/clc2.tar.gz \
      "https://git.shears.co.uk/Shears-Mining/clc2/releases/download/v${CLC2_VERSION}/coiledcoin2-${CLC2_VERSION}-linux-x86_64.tar.gz" \
 && echo "${CLC2_SHA256}  /tmp/clc2.tar.gz" | sha256sum -c - \
 && mkdir /tmp/clc2 \
 && tar -xzf /tmp/clc2.tar.gz -C /tmp/clc2 --strip-components=1 \
 && install -m 0755 /tmp/clc2/bin/coiledcoin2d /tmp/coiledcoin2d \
 && install -m 0755 /tmp/clc2/bin/coiledcoin2-cli /tmp/coiledcoin2-cli \
 && install -m 0644 /tmp/clc2/COPYING.txt /tmp/COPYING.txt

FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates libevent-2.1-7t64 libboost-system1.83.0 \
      libboost-filesystem1.83.0 libboost-thread1.83.0 libsqlite3-0 \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --gid 10001 coiledcoin2 \
 && useradd --uid 10001 --gid 10001 --home-dir /home/coiledcoin2 \
      --create-home --shell /usr/sbin/nologin coiledcoin2 \
 && install -d -o 10001 -g 10001 /var/lib/coiledcoin2 /etc/coiledcoin2

COPY --from=release /tmp/coiledcoin2d /usr/local/bin/coiledcoin2d
COPY --from=release /tmp/coiledcoin2-cli /usr/local/bin/coiledcoin2-cli
COPY --from=release /tmp/COPYING.txt /usr/share/doc/coiledcoin2/COPYING
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

USER 10001:10001
VOLUME ["/var/lib/coiledcoin2"]
EXPOSE 8370/tcp
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["coiledcoin2d"]
