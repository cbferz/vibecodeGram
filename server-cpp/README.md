# vibecodeGram C++ backend foundation

This is the opt-in C++20 backend foundation. It is intentionally not wired into the production Compose stack by default.

## Build and test

Requirements: CMake 3.22+, C++20 compiler, Boost.System, libpq, and pthreads.

```sh
cmake -S server-cpp -B build/server-cpp -DCMAKE_BUILD_TYPE=Release
cmake --build build/server-cpp --parallel
ctest --test-dir build/server-cpp --output-on-failure
```

## Run locally

Set `DATABASE_URL` to a PostgreSQL connection URI, then run:

```sh
HTTP_ADDR=127.0.0.1 PORT=8080 DATABASE_URL='postgresql://user:pass@127.0.0.1:5432/vibecodegram' ./build/server-cpp/vibecodegram-api
```

Endpoints in this foundation:
- `GET /healthz`: checks PostgreSQL connectivity and reports readiness.
- `GET /v1/system/info`: reports runtime and implementation stage.

All other routes intentionally return 404 until implemented and tested. This is not yet a replacement for the existing Go API.

## Compose opt-in

After building and testing the image, the C++ backend can be selected with an additional Compose file:

```sh
docker compose -f docker-compose.yml -f docker-compose.cpp.yml up -d --build
```

Do not switch production traffic until endpoint parity, auth/session behavior, migration compatibility, WebSocket behavior, and Android integration are complete.
