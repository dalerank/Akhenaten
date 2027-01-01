options gc = true

require mcp/build_tools
require mcp/city_tools
require mcp/game_tools
require mcp/mcp_server
require mcp/record_tools

[export]
function mcp_start(port : int; token : string) : McpServer? {
    var server = new McpServer()
    server.token = clone_string(token)
    add_game_tools(server.tools)
    add_city_tools(server.tools)
    add_record_tools(server.tools)
    add_build_tools(server.tools)
    return server.open(port) ? server : null
}

[export]
function mcp_frame(var server : McpServer?) {
    server.serve()
}

[export]
function mcp_failed(var server : McpServer?; reason : string) {
    server.fail(reason)
}

[export]
function mcp_stop(var server : McpServer?) {
    print("[mcp] off\n")
    unsafe {
        delete server
    }
}
