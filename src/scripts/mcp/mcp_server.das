module mcp_server

require daslib/json_boost
require daslib/strings_boost
require engine_natives
require http_server public
require tool_table public

let ENDPOINT = "/mcp"
let LATEST_VERSION = "2026-07-28"
let SESSION_VERSIONS = fixed_array("2025-11-25", "2025-06-18", "2025-03-26")
let META = "io.modelcontextprotocol"
let CACHE_MS = 60000

let PARSE_ERROR = -32700
let INVALID_REQUEST = -32600
let METHOD_NOT_FOUND = -32601
let INVALID_PARAMS = -32602
let HEADER_MISMATCH = -32020
let UNSUPPORTED_VERSION = -32022

let INSTRUCTIONS = "Akhenaten is a city builder in ancient Egypt, this server is inside the running game. Tiles are x, y; buildings and figures have ids that are reused after they are gone. 50 ticks are a day. Start with game_status and city_report. Pause the game (game_pause) and move the time with game_step to work without a hurry."

class McpServer : HttpServer {
    token : string
    tools : ToolTable <- ToolTable()
    call_id : string
    modern : bool

    function McpServer() {
        HttpServer`HttpServer(cast<HttpServer>(self))
    }

    function override handle() {
        if (!is_local_host(request.header("host")) || !self.is_origin_allowed()) {
            self.reply(403, "")
        } elif (request.path != ENDPOINT) {
            self.reply(404, "")
        } elif (!empty(token) && request.header("authorization") != "Bearer {token}") {
            self.reply(401, "", "WWW-Authenticate: Bearer\r\n")
        } elif (request.method != "POST") {
            self.reply(405, "", "Allow: POST\r\n")
        } else {
            self.read_message()
        }
    }

    function is_origin_allowed() : bool {
        let origin = request.header("origin")
        return !request.has_header("origin") || (origin.starts_with("http://") && is_local_host(slice(origin, 7)))
    }

    function read_message() {
        var problem : string
        var message = read_json_bounded(request.body, JsonReadLimits(max_bytes = MAX_BODY), problem)
        call_id = message.key_exists("id") ? write_json_compact(message?.id) : ""
        modern = false
        if (message == null) {
            self.refuse_call(400, PARSE_ERROR, problem)
        } elif (message.key_exists("method") && !empty(call_id)) {
            self.answer_call(message?.method ?? "", message?.params)
        } elif (message.key_exists("method") || message.key_exists("result") || message.key_exists("error")) {
            self.reply(202, "")
        } else {
            self.refuse_call(400, INVALID_REQUEST, "one JSON-RPC message is expected")
        }
    }

    function answer_call(method : string; params : JsonValue?) {
        let version = params?._meta?["{META}/protocolVersion"] ?? ""
        let header = request.header("mcp-protocol-version")
        modern = !empty(version) || header == LATEST_VERSION
        if (modern && !self.check_headers(method, params, version)) {
            return
        }
        if (!modern && !empty(header) && !is_session_version(header)) {
            self.refuse_version(header)
        } elif (method == "tools/list") {
            self.answer_result("\"tools\":[{tools.list()}]{self.cache_hint()}")
        } elif (method == "tools/call") {
            self.call_tool(params?.name ?? "", params?.arguments)
        } elif (modern && method == "server/discover") {
            self.answer_result("\"supportedVersions\":[{version_list()}],{server_facts()},\"_meta\":\{\"{META}/serverInfo\":{server_info()}}{self.cache_hint()}")
        } elif (!modern && method == "initialize") {
            let asked = params?.protocolVersion ?? ""
            let agreed = is_session_version(asked) ? asked : SESSION_VERSIONS[0]
            self.answer_result("\"protocolVersion\":\"{agreed}\",{server_facts()},\"serverInfo\":{server_info()}")
        } elif (!modern && method == "ping") {
            self.answer_result("")
        } else {
            self.refuse_call(modern ? 404 : 200, METHOD_NOT_FOUND, "there is no method {method}")
        }
    }

    function check_headers(method : string; params : JsonValue?; version : string) : bool {
        let name = method == "tools/call" ? params?.name ?? "" : ""
        if (request.header("mcp-protocol-version") != version) {
            self.refuse_call(400, HEADER_MISMATCH, "the header MCP-Protocol-Version and the version in _meta differ")
        } elif (version != LATEST_VERSION) {
            self.refuse_version(version)
        } elif (request.header("mcp-method") != method) {
            self.refuse_call(400, HEADER_MISMATCH, "the header Mcp-Method and the method differ")
        } elif (request.header("mcp-name") != name) {
            self.refuse_call(400, HEADER_MISMATCH, "the header Mcp-Name and the name differ")
        } else {
            return true
        }
        return false
    }

    function call_tool(name : string; params : JsonValue?) {
        let index = tools.find(name)
        if (index < 0) {
            self.refuse_call(200, INVALID_PARAMS, "there is no tool {name}")
            return
        }
        var no_values : table<string; JsonValue?>
        let values = params == null || params.value is _null ? JV(no_values) : params
        let tool & = unsafe(tools.tools[index])
        let problem = self.tool_problem(tool, values)
        if (!empty(problem)) {
            self.answer_tool(refuse(problem))
            return
        }
        if (tool.changes) {
            print("[mcp] {name} {write_json_compact(values)}\n")
            frame_ends = true
        }
        self.answer_tool(invoke(tool.run, Arguments(values = values)))
    }

    function tool_problem(tool : Tool; values : JsonValue?) : string {
        if (tool.city && !game_session_active()) {
            return "no city is open in the game"
        }
        if (tool.changes && game_session_active() && game_feature.gameopt_ironwill) {
            return "the city is played in the Ironwill mode, nothing may be changed from outside"
        }
        return tools.problem(tool.name, values)
    }

    function answer_tool(result : ToolReply) {
        let text = empty(result.text) ? "" : "\{\"type\":\"text\",\"text\":{quoted(result.text)}}"
        let image = empty(result.image) ? "" : "\{\"type\":\"image\",\"data\":\"{result.image}\",\"mimeType\":\"image/png\"}"
        self.answer_result("\"content\":[{text}{image}],\"isError\":{result.failed}")
    }

    function answer_result(fields : string) {
        let kind = modern ? "\"resultType\":\"complete\"," : ""
        self.reply(200, "\{\"jsonrpc\":\"2.0\",\"id\":{call_id},\"result\":\{{kind}{fields}}}")
        call_id = ""
    }

    function refuse_call(status, code : int; message : string; data : string = "") {
        let id = empty(call_id) ? "null" : call_id
        let extra = empty(data) ? "" : ",\"data\":{data}"
        self.reply(status, "\{\"jsonrpc\":\"2.0\",\"id\":{id},\"error\":\{\"code\":{code},\"message\":{quoted(message)}{extra}}}")
        call_id = ""
    }

    function refuse_version(version : string) {
        self.refuse_call(400, UNSUPPORTED_VERSION, "Unsupported protocol version",
            "\{\"supported\":[{version_list()}],\"requested\":{quoted(version)}}")
    }

    function cache_hint() : string {
        return modern ? ",\"ttlMs\":{CACHE_MS},\"cacheScope\":\"private\"" : ""
    }

    function fail(reason : string) {
        if (empty(call_id)) {
            self.drop_client()
        } else {
            self.answer_tool(refuse("the game could not do it: {reason}"))
        }
    }
}

function is_local_host(address : string) : bool {
    let name = split(address, ":")[0]
    return name == "127.0.0.1" || name == "localhost"
}

function is_session_version(version : string) : bool {
    for (known in SESSION_VERSIONS) {
        if (known == version) {
            return true
        }
    }
    return false
}

function version_list() : string {
    var versions <- [quoted(LATEST_VERSION)]
    for (version in SESSION_VERSIONS) {
        versions.push(quoted(version))
    }
    return join(versions, ",")
}

function server_facts() : string {
    return "\"capabilities\":\{\"tools\":\{}},\"instructions\":{quoted(INSTRUCTIONS)}"
}

function server_info() : string {
    return "\{\"name\":\"akhenaten\",\"title\":\"Akhenaten\",\"version\":{quoted(game_version())}}"
}
