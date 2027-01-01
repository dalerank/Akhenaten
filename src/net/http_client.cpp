#include "net/http_client.h"

#include "core/log.h"

#include <atomic>

#ifdef GAME_HAVE_CURL
#include <curl/curl.h>
#include <chrono>
#include <cstdio>
#endif

static std::atomic<bool> g_http_closed{false};

#ifdef GAME_HAVE_CURL
static size_t http_write_body_callback(void* contents, size_t size, size_t nmemb, std::string* data) {
    const size_t total_size = size * nmemb;
    data->append((char*)contents, total_size);
    return total_size;
}

static size_t http_write_header_callback(char* buffer, size_t size, size_t nitems, std::string* headers) {
    const size_t total_size = size * nitems;
    headers->append(buffer, total_size);
    return total_size;
}

struct http_transfer {
    using clock = std::chrono::steady_clock;
    static constexpr std::chrono::seconds silence_after_close{5};

    http_progress* progress = nullptr;
    bool outlives_close = false;
    curl_off_t moved = 0;
    clock::time_point moved_at = clock::now();

    void report(curl_off_t total, curl_off_t received) {
        const bool received_changed = progress->received.exchange((int64_t)received) != (int64_t)received;
        const bool total_changed = progress->total.exchange((int64_t)total) != (int64_t)total;
        if ((received_changed || total_changed) && progress->changed) {
            progress->changed();
        }
    }

    bool must_stop(curl_off_t moved_now) {
        if (moved_now != moved) {
            moved = moved_now;
            moved_at = clock::now();
        }
        return g_http_closed && (!outlives_close || clock::now() - moved_at > silence_after_close);
    }

    static int on_progress(void* data, curl_off_t dltotal, curl_off_t dlnow, curl_off_t, curl_off_t ulnow) {
        http_transfer& transfer = *(http_transfer*)data;
        if (transfer.progress) {
            transfer.report(dltotal, dlnow);
        }
        return transfer.must_stop(dlnow + ulnow) ? 1 : 0;
    }
};

static bool http_is_readable(pcstr path) {
    std::FILE* fp = path && *path ? std::fopen(path, "r") : nullptr;
    if (fp) {
        std::fclose(fp);
    }
    return fp != nullptr;
}

static void http_setup_request(CURL* curl, pcstr url, long timeout_sec, std::string& response,
  http_transfer& transfer) {
    curl_easy_setopt(curl, CURLOPT_URL, url);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, http_write_body_callback);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &response);
    curl_easy_setopt(curl, CURLOPT_FOLLOWLOCATION, 1L);
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYPEER, 1L);
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYHOST, 2L);
    curl_easy_setopt(curl, CURLOPT_NOSIGNAL, 1L);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, timeout_sec);
    curl_easy_setopt(curl, CURLOPT_XFERINFOFUNCTION, http_transfer::on_progress);
    curl_easy_setopt(curl, CURLOPT_XFERINFODATA, &transfer);
    curl_easy_setopt(curl, CURLOPT_NOPROGRESS, 0L);

    // Some platforms (e.g. Ubuntu/Debian) store CA certificates in locations
    // that libcurl's built-in auto-detection does not check, causing SSL
    // verification failures at runtime.  Try to locate a CA bundle file if
    // libcurl was built without a default, or the default is inaccessible.
    const char* cainfo = nullptr;
    curl_easy_getinfo(curl, CURLINFO_CAINFO, &cainfo);
    if (http_is_readable(cainfo)) {
        return;
    }
    for (pcstr path : {"/etc/ssl/certs/ca-certificates.crt", "/etc/pki/tls/certs/ca-bundle.crt",
           "/usr/share/ssl/certs/ca-bundle.crt", "/usr/local/share/certs/ca-root-nss.crt"}) {
        if (http_is_readable(path)) {
            curl_easy_setopt(curl, CURLOPT_CAINFO, path);
            return;
        }
    }
}
#endif

void http_close() {
    g_http_closed = true;
}

bool http_supported() {
#ifdef GAME_HAVE_CURL
    return true;
#else
    return false;
#endif
}

http_get_result http_get(pcstr url, long timeout_sec, bool capture_headers, http_progress* progress) {
    http_get_result result;

#ifdef GAME_HAVE_CURL
    if (!url || !*url) {
        logs::error("http_get: empty url");
        return result;
    }

    CURL* curl = curl_easy_init();
    if (!curl) {
        logs::error("http_get: curl_easy_init failed");
        return result;
    }

    http_transfer transfer{progress};
    http_setup_request(curl, url, timeout_sec, result.body, transfer);
    if (capture_headers) {
        curl_easy_setopt(curl, CURLOPT_HEADERFUNCTION, http_write_header_callback);
        curl_easy_setopt(curl, CURLOPT_HEADERDATA, &result.headers);
    }
    curl_easy_setopt(curl, CURLOPT_USERAGENT, "Akhenaten/1.0");

    const CURLcode res = curl_easy_perform(curl);
    curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &result.http_code);
    curl_easy_cleanup(curl);

    if (res != CURLE_OK) {
        logs::error("http_get failed for %s: %s", url, curl_easy_strerror(res));
        return result;
    }

    result.ok = (result.http_code == 200);
#else
    (void)url;
    (void)timeout_sec;
    (void)capture_headers;
    (void)progress;
#endif

    return result;
}

http_post_result http_post(pcstr url, const std::string& body, pcstr content_type, long timeout_sec) {
    http_post_result result;

#ifdef GAME_HAVE_CURL
    CURL* curl = curl_easy_init();
    if (!curl) {
        result.error = "curl_easy_init failed";
        return result;
    }

    std::string response;
    http_transfer transfer{nullptr, true};
    http_setup_request(curl, url, timeout_sec, response, transfer);

    curl_slist* headers = curl_slist_append(nullptr, bstring256("Content-Type: ", content_type).c_str());
    headers = curl_slist_append(headers, "User-Agent: Akhenaten/1.0");
    curl_easy_setopt(curl, CURLOPT_HTTPHEADER, headers);
    curl_easy_setopt(curl, CURLOPT_POST, 1L);
    curl_easy_setopt(curl, CURLOPT_POSTFIELDS, body.c_str());
    curl_easy_setopt(curl, CURLOPT_POSTFIELDSIZE_LARGE, (curl_off_t)body.size());

    const CURLcode res = curl_easy_perform(curl);
    curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &result.http_code);
    curl_slist_free_all(headers);
    curl_easy_cleanup(curl);

    if (res != CURLE_OK) {
        result.error = std::string("curl error: ") + curl_easy_strerror(res);
    }
#else
    (void)url;
    (void)body;
    (void)content_type;
    (void)timeout_sec;
    result.error = "libcurl is not available";
#endif

    return result;
}
