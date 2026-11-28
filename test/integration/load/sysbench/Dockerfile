# severalnines/sysbench (ashraf-s9s/sysbench-docker), rebuilt on a current
# Debian release instead of the floating debian:latest tag. The upstream
# image's client library (libmariadb3, pulled in transitively by `apt-get
# install sysbench`) is missing the caching_sha2_password.so client auth
# plugin, so it can't connect to caching_sha2_password-only servers (e.g.
# MySQL 9.x). That's Debian package drift from whatever snapshot the
# upstream image last built against, not a deliberate upstream choice -
# rebuilding on current Debian pulls in a libmariadb3 that already bundles
# the plugin. Verified: full sysbench prepare+run cycle against
# caching_sha2_password succeeds unmodified otherwise.
#
# The image runs one sysbench command and exits: there is nothing for a
# HEALTHCHECK to check.
# checkov:skip=CKV_DOCKER_2: one-off client, no HEALTHCHECK needed
FROM debian:13
LABEL maintainer="Severalnines <ashraf@severalnines.com>"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# ca-certificates: curl needs it for https, and --no-install-recommends
# no longer pulls it in. gnupg: the packagecloud script installs it itself
# only if the apt lists are still present.
RUN apt-get update && \
	apt-get -y install --no-install-recommends ca-certificates curl gnupg && \
	rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://packagecloud.io/install/repositories/akopytov/sysbench/script.deb.sh | bash

RUN apt-get -y install --no-install-recommends sysbench git make gcc unzip lua5.1 lua5.1-dev && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/*

WORKDIR /usr/local/src
RUN curl -fsSL -o luarocks-2.4.3.tar.gz https://luarocks.org/releases/luarocks-2.4.3.tar.gz && \
	tar zxpf luarocks-2.4.3.tar.gz
WORKDIR /usr/local/src/luarocks-2.4.3
RUN ./configure && make bootstrap

RUN useradd --uid 10001 --create-home --shell /usr/sbin/nologin sysbench
USER 10001
WORKDIR /home/sysbench
