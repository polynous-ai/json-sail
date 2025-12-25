FROM fluent/fluent-bit:4.0.7-debug AS debug

RUN mkdir -p /workspace
# cjsonのインストール
RUN apt-get update \
    && apt-get install -y luarocks \
    && luarocks install lua-cjson

# busybox-staticを利用できるようにインストール
FROM alpine:latest AS bb
RUN apk add --no-cache busybox-static
RUN cp /bin/busybox.static /busybox

FROM fluent/fluent-bit:4.0.7

# シェルがfluent-bitに含まれないためbusyboxを入れる
COPY --from=bb /busybox /busybox
COPY --from=debug /usr/local/lib/lua/ /usr/local/lib/lua/

COPY conf/ /fluent-bit/etc/conf.d
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/

ENTRYPOINT ["/busybox", "sh", "/usr/local/bin/docker-entrypoint.sh"]