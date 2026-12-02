#include <boost/asio.hpp>
#include <boost/beast.hpp>
#include <libpq-fe.h>

#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <string>
#include <thread>
#include <vector>

namespace asio = boost::asio;
namespace beast = boost::beast;
namespace http = beast::http;
using tcp = asio::ip::tcp;

namespace {

std::string env_or(const char* key, const char* fallback) {
    const char* value = std::getenv(key);
    return value == nullptr || *value == '\0' ? fallback : value;
}

bool database_ready() {
    const std::string dsn = env_or("DATABASE_URL", "");
    if (dsn.empty()) {
        return false;
    }

    std::string bounded_dsn = dsn;
    bounded_dsn += dsn.find('?') == std::string::npos ? "?connect_timeout=2" : "&connect_timeout=2";

    PGconn* connection = PQconnectdb(bounded_dsn.c_str());
    if (connection == nullptr) {
        return false;
    }
    const bool ready = PQstatus(connection) == CONNECTION_OK;
    PQfinish(connection);
    return ready;
}

http::response<http::string_body> make_response(
    http::status status,
    unsigned version,
    std::string body) {
    http::response<http::string_body> response{status, version};
    response.set(http::field::server, "vibecodeGram-cpp");
    response.set(http::field::content_type, "application/json; charset=utf-8");
    response.set(http::field::cache_control, "no-store");
    response.keep_alive(false);
    response.body() = std::move(body);
    response.prepare_payload();
    return response;
}

void handle_connection(tcp::socket socket) {
    beast::error_code error;
    beast::flat_buffer buffer;

    http::request<http::string_body> request;
    http::read(socket, buffer, request, error);
    if (error) {
        socket.shutdown(tcp::socket::shutdown_both, error);
        return;
    }

    http::response<http::string_body> response;
    if (request.method() != http::verb::get) {
        response = make_response(http::status::method_not_allowed, request.version(),
                                 R"({"error":"method_not_allowed"})");
        response.set(http::field::allow, "GET");
    } else if (request.target() == "/healthz") {
        if (database_ready()) {
            response = make_response(http::status::ok, request.version(),
                                     R"({"status":"ok","service":"vibecodegram-api","runtime":"cpp20"})");
        } else {
            response = make_response(http::status::service_unavailable, request.version(),
                                     R"({"status":"degraded","database":"unavailable"})");
        }
    } else if (request.target() == "/v1/system/info") {
        response = make_response(http::status::ok, request.version(),
                                 R"({"service":"vibecodegram-api","runtime":"C++20","c_core":"C17","api_version":"v1","stage":"foundation"})");
    } else {
        response = make_response(http::status::not_found, request.version(),
                                 R"({"error":"not_found"})");
    }

    http::write(socket, response, error);
    socket.shutdown(tcp::socket::shutdown_both, error);
}

} // namespace

int main() {
    const std::string address = env_or("HTTP_ADDR", "0.0.0.0");
    const std::string port = env_or("PORT", "8080");

    try {
        asio::io_context context{1};
        const auto endpoint = tcp::endpoint{asio::ip::make_address(address), static_cast<unsigned short>(std::stoi(port))};
        tcp::acceptor acceptor{context};
        acceptor.open(endpoint.protocol());
        acceptor.set_option(asio::socket_base::reuse_address(true));
        acceptor.bind(endpoint);
        acceptor.listen(asio::socket_base::max_listen_connections);

        std::cout << "vibecodeGram C++20 API listening on " << address << ':' << port << std::endl;
        for (;;) {
            tcp::socket socket{context};
            beast::error_code error;
            acceptor.accept(socket, error);
            if (error) {
                std::cerr << "accept failed: " << error.message() << std::endl;
                continue;
            }
            std::thread{handle_connection, std::move(socket)}.detach();
        }
    } catch (const std::exception& exception) {
        std::cerr << "fatal: " << exception.what() << std::endl;
        return EXIT_FAILURE;
    }
}
