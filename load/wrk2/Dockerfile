FROM debian:trixie-20261005-slim AS builder
RUN apt-get update && apt-get install -y --no-install-recommends build-essential git ca-certificates libssl-dev zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*
# pinned master commit (no releases); bytecode emitted as C because modern ld rejects old LuaJIT's .o
RUN git clone https://github.com/giltene/wrk2.git /wrk2 \
 && cd /wrk2 && git checkout 44a94c17d8e6a0bac8559b53da76848e430cb7a7 \
 && sed -i 's#./luajit -b $(CURDIR)/$< $(CURDIR)/$@#./luajit -b -n wrk $(CURDIR)/$< $(CURDIR)/$@.c \&\& cc -c $(CURDIR)/$@.c -o $(CURDIR)/$@#' Makefile \
 && make -j"$(nproc)"

FROM debian:trixie-20261005-slim
RUN apt-get update && apt-get install -y --no-install-recommends libssl3t64 zlib1g ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=builder /wrk2/wrk /usr/local/bin/wrk2
ENTRYPOINT ["wrk2"]
