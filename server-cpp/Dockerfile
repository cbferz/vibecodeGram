FROM debian:bookworm-slim AS build
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates cmake g++ libboost-system-dev libpq-dev make \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY shared /src/shared
COPY server-cpp /src/server-cpp
RUN cmake -S /src/server-cpp -B /src/build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON \
    && cmake --build /src/build --parallel 2 \
    && ctest --test-dir /src/build --output-on-failure \
    && cmake --install /src/build --prefix /out

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    libboost-system1.74.0 libpq5 ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --create-home app
COPY --from=build /out/bin/vibecodegram-api /usr/local/bin/vibecodegram-api
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/vibecodegram-api"]
