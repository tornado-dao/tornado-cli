# FROM node 14.21.3-bullseye-slim
FROM node@sha256:0f5b374fae506741ff14db84daff2937ae788e88fb48a6c66d15de5ee808ccd3

# Debian 11 is EOL, its packages are only on archive.debian.org now
RUN sed -i 's/deb.debian.org/archive.debian.org/g' /etc/apt/sources.list && \
  apt update && apt install --yes --no-install-recommends wget git apt-transport-https ca-certificates && rm -rf /var/lib/apt/lists/*

WORKDIR /home/root/tornado-cli

# Builds the latest master, use --build-arg GIT_REF=<commit hash> to build another commit
ARG GIT_REPOSITORY=https://github.com/tornado-dao/tornado-cli
ARG GIT_REF=master

RUN git init && \
  git remote add origin $GIT_REPOSITORY && \
  git fetch --depth 1 origin $GIT_REF && \
  git checkout FETCH_HEAD

RUN npm ci

# npm ci sometimes leaves directories group/world writable and pkg stores the mode, which changes the exe hash
RUN chmod -R go-w node_modules

RUN npm install -g pkg@5.8.1

RUN node scripts/createDeterministicExecutable.js
