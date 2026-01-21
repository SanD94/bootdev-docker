FROM debian:stable-slim
# COPY source destination
COPY bootdev-go-docker /bin/goserver

CMD ["/bin/goserver"]

ENV PORT=8991
