module http_server

require daslib/network public
require daslib/strings_boost
require engine_natives

let MAX_HEAD = 16 * 1024
let MAX_BODY = 1024 * 1024
let MAX_READS = 4096
let MAX_IDLE_MS = 5000
let MAX_REQUESTS_PER_FRAME = 32

struct HttpRequest {
    method : string
    path : string
    headers : table<string; string>
    body : array<uint8>

    function const header(name : string) : string {
        return headers?[name] ?? ""
    }

    function const has_header(name : string) : bool {
        return headers.key_exists(name)
    }

    function read_head(head : string) : int {
        var lines <- split(head, "\r\n")
        var start <- split(lines[0], " ")
        if (length(start) != 3 || !start[2].starts_with("HTTP/1.")) {
            return 400
        }
        method = start[0]
        path = split(start[1], "?")[0]
        for (i in range(1, length(lines))) {
            let colon = find(lines[i], ":")
            if (colon <= 0) {
                return 400
            }
            headers.insert(to_lower(slice(lines[i], 0, colon)), strip(slice(lines[i], colon + 1)))
        }
        return self.has_header("transfer-encoding") ? 411 : 0
    }
}

class HttpServer : Server {
    input : array<uint8>
    request : HttpRequest <- HttpRequest()
    body_start : int
    body_size : int
    refusal : int
    last_input : int
    frame_ends : bool

    function HttpServer() {
        Server`Server(cast<Server>(self))
    }

    function abstract handle() : void

    function override onConnect() {
        self.forget_request()
        last_input = game_time_millis()
    }

    function override onDisconnect() {
        self.forget_request()
    }

    function override onData(data : uint8?; size : int) {
        let end = length(input)
        input.resize(end + size)
        unsafe {
            memcpy(addr(input[end]), data, size)
        }
        last_input = game_time_millis()
    }

    function override onError(message : string; code : int) {
        print("[mcp] {message} ({code})\n")
    }

    function override onLog(message : string) {
    }

    function open(port : int) : bool {
        self.make_server_adapter()
        if (!self.init(port)) {
            error("[mcp] port {port} is taken, --mcp-port PORT names another one\n")
            return false
        }
        print("[mcp] on, http://127.0.0.1:{port}/mcp\n")
        return true
    }

    function serve() {
        frame_ends = false
        for (_ in range(MAX_REQUESTS_PER_FRAME)) {
            if (frame_ends || !self.receive()) {
                return
            }
            if (refusal != 0) {
                self.reply(refusal, "")
            } else {
                self.handle()
            }
        }
    }

    function receive() : bool {
        for (_ in range(MAX_READS)) {
            let connected = self.is_connected()
            let size = length(input)
            self.tick()
            if (!self.is_connected()) {
                if (!connected) {
                    return false
                }
            } elif (length(input) > size) {
                if (self.is_complete()) {
                    return true
                }
            } elif (connected) {
                if (game_time_millis() - last_input > MAX_IDLE_MS) {
                    self.drop_client()
                }
                return false
            }
        }
        return false
    }

    function is_complete() : bool {
        if (body_start == 0) {
            let size = self.head_size()
            if (size < 0) {
                refusal = length(input) > MAX_HEAD ? 431 : 0
                return refusal != 0
            }
            body_start = size + 4
            self.read_head(size)
        }
        if (refusal == 0 && length(input) < body_start + body_size) {
            return false
        }
        if (refusal == 0) {
            request.body.resize(body_size)
            for (i in range(body_size)) {
                request.body[i] = input[body_start + i]
            }
        }
        return true
    }

    function head_size() : int {
        for (i in range(length(input) - 3)) {
            if (input[i] == '\r'u8 && input[i + 1] == '\n'u8 && input[i + 2] == '\r'u8 && input[i + 3] == '\n'u8) {
                return i
            }
        }
        return -1
    }

    function read_head(size : int) {
        var head : array<uint8>
        head.reserve(size)
        for (i in range(size)) {
            head.push(input[i])
        }
        refusal = request.read_head(string(head))
        if (refusal != 0) {
            return
        }
        body_size = to_int(request.header("content-length"))
        if (body_size < 0 || body_size > MAX_BODY) {
            refusal = 413
        } elif (to_lower(request.header("expect")) == "100-continue") {
            self.send_text("HTTP/1.1 100 Continue\r\n\r\n")
        }
    }

    function reply(status : int; body : string; headers : string = "") {
        let result = status < 300 ? "OK" : "Error"
        let kind = empty(body) ? "" : "Content-Type: application/json\r\n"
        let head = "HTTP/1.1 {status} {result}\r\n{kind}Content-Length: {length(body)}\r\n{headers}Connection: close\r\n\r\n"
        if (self.send_text("{head}{body}")) {
            self.drop_client()
        }
    }

    function send_text(text : string) : bool {
        var sent = false
        peek_data(text) $(bytes) {
            sent = self.send(unsafe(reinterpret<uint8?>(addr(bytes[0]))), length(bytes))
        }
        return sent
    }

    function drop_client() {
        self.disconnect()
        self.forget_request()
    }

    function forget_request() {
        input.clear()
        delete request
        request <- HttpRequest()
        body_start = 0
        body_size = 0
        refusal = 0
    }
}
