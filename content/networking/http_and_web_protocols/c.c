// Vidya — HTTP and Web Protocols in C
//
// HTTP/1.1 request parser. Sequential parse: request line → headers → body.

#include <assert.h>
#include <ctype.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define HEADER_CAP 16
#define STR_CAP 256
#define BODY_CAP 1024

typedef struct {
    uint8_t method[16];   int method_len;
    uint8_t path[STR_CAP];   int path_len;
    uint8_t version[16];     int version_len;
    uint8_t headers_name[HEADER_CAP][STR_CAP];
    int headers_name_len[HEADER_CAP];
    uint8_t headers_value[HEADER_CAP][STR_CAP];
    int headers_value_len[HEADER_CAP];
    int header_count;
    uint8_t body[BODY_CAP];
    int body_len;
} Request;

static int find_crlf(const uint8_t *buf, int len, int start) {
    for (int i = start; i + 1 < len; i++) {
        if (buf[i] == '\r' && buf[i + 1] == '\n') return i;
    }
    return -1;
}

static const uint8_t *header_lookup(const Request *req, const char *name, int *out_len);

static int parse_request(const uint8_t *buf, int len, Request *req) {
    memset(req, 0, sizeof *req);
    int rl_end = find_crlf(buf, len, 0);
    if (rl_end < 0) return 0;

    int sp1 = -1, sp2 = -1;
    for (int i = 0; i < rl_end; i++) if (buf[i] == ' ') { sp1 = i; break; }
    if (sp1 < 0) return 0;
    for (int i = sp1 + 1; i < rl_end; i++) if (buf[i] == ' ') { sp2 = i; break; }
    if (sp2 < 0) return 0;

    /* Every length below is attacker-controlled — it comes from where the
     * spaces landed in the request line, not from anything we chose. A fixed
     * destination plus an unchecked length is the classic parser overflow, so
     * each field is bounds-checked against its own capacity BEFORE the copy.
     * Rejecting is what a real server does (414 for the URI, 431 for headers);
     * truncating silently would corrupt the request instead of refusing it. */
    int method_len = sp1;
    int path_len = sp2 - sp1 - 1;
    int version_len = rl_end - sp2 - 1;
    if (method_len > (int)sizeof req->method) return 0;   /* 501 */
    if (path_len > (int)sizeof req->path) return 0;       /* 414 URI Too Long */
    if (version_len > (int)sizeof req->version) return 0; /* 505 */
    /* Validate first, THEN commit — a request rejected here, at the request
     * line, leaves `req` as memset left it rather than holding a length that
     * outruns its own buffer. Later rejections (a bad header, no blank line)
     * leave the fields parsed so far in place, so the return value is the
     * only thing a caller may trust. */
    req->method_len = method_len;
    memcpy(req->method, buf, method_len);
    req->path_len = path_len;
    memcpy(req->path, buf + sp1 + 1, path_len);
    req->version_len = version_len;
    memcpy(req->version, buf + sp2 + 1, version_len);

    int pos = rl_end + 2;
    while (1) {
        if (pos + 1 >= len) return 0;
        if (buf[pos] == '\r' && buf[pos + 1] == '\n') {
            pos += 2;
            /* The body is exactly Content-Length bytes (RFC 9112 §6.3), not
             * "whatever follows the headers": the rest of the buffer may be
             * the next pipelined request. No Content-Length means no body. */
            int cl_len;
            const uint8_t *cl = header_lookup(req, "content-length", &cl_len);
            int bl = 0;
            if (cl != NULL) {
                if (cl_len == 0) return 0;                   /* 400 */
                for (int i = 0; i < cl_len; i++) {
                    if (cl[i] < '0' || cl[i] > '9') return 0; /* 400 */
                    bl = bl * 10 + (cl[i] - '0');
                    if (bl > BODY_CAP) return 0;             /* 413 Content Too Large */
                }
            }
            if (bl > len - pos) return 0;                    /* body not fully received */
            req->body_len = bl;
            if (bl > 0) memcpy(req->body, buf + pos, bl);
            return 1;
        }
        int line_end = find_crlf(buf, len, pos);
        if (line_end < 0) return 0;
        int colon = -1;
        for (int i = pos; i < line_end; i++) if (buf[i] == ':') { colon = i; break; }
        if (colon < 0) return 0;
        if (req->header_count >= HEADER_CAP) return 0;
        int name_len = colon - pos;
        if (name_len > STR_CAP) return 0;            /* 431: header name too long */
        for (int i = 0; i < name_len; i++) {
            req->headers_name[req->header_count][i] = (uint8_t)tolower(buf[pos + i]);
        }
        req->headers_name_len[req->header_count] = name_len;
        int vstart = colon + 1;
        while (vstart < line_end && buf[vstart] == ' ') vstart++;
        int value_len = line_end - vstart;
        if (value_len > STR_CAP) return 0;           /* 431: header value too long */
        memcpy(req->headers_value[req->header_count], buf + vstart, value_len);
        req->headers_value_len[req->header_count] = value_len;
        req->header_count++;
        pos = line_end + 2;
    }
}

static const uint8_t *header_lookup(const Request *req, const char *name, int *out_len) {
    int n = (int)strlen(name);
    if (n > STR_CAP) { *out_len = 0; return NULL; }  /* no stored name can match */
    uint8_t lower[STR_CAP];
    for (int i = 0; i < n; i++) lower[i] = (uint8_t)tolower((unsigned char)name[i]);
    for (int i = 0; i < req->header_count; i++) {
        if (req->headers_name_len[i] == n &&
            memcmp(req->headers_name[i], lower, n) == 0) {
            *out_len = req->headers_value_len[i];
            return req->headers_value[i];
        }
    }
    *out_len = 0;
    return NULL;
}

int main(void) {
    Request r;
    int hl;

    const char *req1 = "GET /index.html HTTP/1.1\r\nHost: example.com\r\n\r\n";
    // parse_request fills r, so it runs outside assert(): under -DNDEBUG
    // assert's expression is not evaluated and r would stay unparsed.
    int ok = parse_request((const uint8_t *)req1, 47, &r);
    assert(ok);
    assert(r.method_len == 3 && memcmp(r.method, "GET", 3) == 0);
    assert(r.path_len == 11 && memcmp(r.path, "/index.html", 11) == 0);
    assert(r.version_len == 8 && memcmp(r.version, "HTTP/1.1", 8) == 0);
    assert(r.header_count == 1);

    const uint8_t *v;
    v = header_lookup(&r, "host", &hl);
    assert(v && hl == 11 && memcmp(v, "example.com", 11) == 0);
    v = header_lookup(&r, "HOST", &hl);
    assert(v != NULL);
    v = header_lookup(&r, "Host", &hl);
    assert(v != NULL);

    const char *req3 = "GET / HTTP/1.1\r\nHost: x\r\nUser-Agent: test/1.0\r\nAccept: */*\r\n\r\n";
    ok = parse_request((const uint8_t *)req3, 62, &r);
    assert(ok);
    assert(r.header_count == 3);
    v = header_lookup(&r, "user-agent", &hl);
    assert(v && hl == 8 && memcmp(v, "test/1.0", 8) == 0);

    const char *req4 = "POST /api HTTP/1.1\r\nContent-Length: 11\r\n\r\nhello world";
    ok = parse_request((const uint8_t *)req4, 53, &r);
    assert(ok);
    assert(r.method_len == 4 && memcmp(r.method, "POST", 4) == 0);
    assert(r.body_len == 11 && memcmp(r.body, "hello world", 11) == 0);

    const char *req5 = "POST /a HTTP/1.1\r\nContent-Length: 13\r\n\r\nline1\r\nline2!";
    ok = parse_request((const uint8_t *)req5, 53, &r);
    assert(ok);
    assert(r.body_len == 13 && memcmp(r.body, "line1\r\nline2!", 13) == 0);

    const char *req6 = "GET / HTTP/1.1\r\nHost: x\r\n";
    ok = parse_request((const uint8_t *)req6, 25, &r);
    assert(!ok);

    parse_request((const uint8_t *)req1, 47, &r);
    v = header_lookup(&r, "authorization", &hl);
    assert(v == NULL);
    assert(r.body_len == 0);  /* no Content-Length, no body */

    /* Content-Length frames the body: trailing bytes are the next request */
    const char *req7 = "POST /x HTTP/1.1\r\nContent-Length: 5\r\n\r\nhelloGET / HTTP/1.1\r\n\r\n";
    ok = parse_request((const uint8_t *)req7, (int)strlen(req7), &r);
    assert(ok);
    assert(r.body_len == 5 && memcmp(r.body, "hello", 5) == 0);
    const char *req8 = "POST /x HTTP/1.1\r\nContent-Length: 20\r\n\r\nshort";
    ok = parse_request((const uint8_t *)req8, (int)strlen(req8), &r);
    assert(!ok);
    /* Over the body cap, with the whole body there: only the cap can refuse it */
    char req9[2100];
    int head9 = snprintf(req9, sizeof req9, "POST /x HTTP/1.1\r\nContent-Length: 2000\r\n\r\n");
    memset(req9 + head9, 'x', 2000);
    ok = parse_request((const uint8_t *)req9, head9 + 2000, &r);
    assert(!ok);

    printf("http_and_web_protocols: 23/23 ok\n");
    return 0;
}
