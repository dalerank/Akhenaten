module tool_table

require daslib/json_boost
require daslib/strings_boost

enum ArgumentKind {
    text
    integer
    flag
}

struct Arguments {
    values : JsonValue const?

    function const has(name : string) : bool {
        return values.key_exists(name)
    }

    function const integer(name : string; fallback : int = 0) : int {
        return values?[name] ?? fallback
    }

    function const text(name : string) : string {
        return values?[name] ?? ""
    }

    function const flag(name : string) : bool {
        return values?[name] ?? false
    }

    function const tile() : int2 {
        return int2(self.integer("x", -1), self.integer("y", -1))
    }
}

struct ToolReply {
    text : string
    image : string
    failed : bool
}

struct Argument {
    name : string
    parent : string
    kind : ArgumentKind
    about : string
    required : bool
    least : int = INT_MIN
    most : int = INT_MAX

    function const schema() : string {
        let type_name = (kind == ArgumentKind.text ? "string" : kind == ArgumentKind.integer ? "integer" : "boolean")
        let minimum = least != INT_MIN ? ",\"minimum\":{least}" : ""
        let maximum = most != INT_MAX ? ",\"maximum\":{most}" : ""
        return "{quoted(name)}:\{\"type\":\"{type_name}\",\"description\":{quoted(about)}{minimum}{maximum}}"
    }

    function const problem(value : JsonValue?) : string {
        if (kind == ArgumentKind.text) {
            return value.value is _string ? "" : "{name} must be a text"
        }
        if (kind == ArgumentKind.flag) {
            return value.value is _bool ? "" : "{name} must be true or false"
        }
        if (!(value.value is _longint)) {
            return "{name} must be a whole number"
        }
        let number = value.value as _longint
        if (number < int64(least)) {
            return "{name} must be at least {least}"
        }
        return number > int64(most) ? "{name} must be at most {most}" : ""
    }
}

struct Tool {
    name : string
    about : string
    city : bool
    changes : bool
    run : function<(args : Arguments) : ToolReply>
}

struct ToolTable {
    tools : array<Tool>
    arguments : array<Argument>

    function const find(name : string) : int {
        for (tool, i in tools, count()) {
            if (tool.name == name) {
                return i
            }
        }
        return -1
    }

    function const each_argument(tool : string; action : block<(argument : Argument) : void>) {
        for (argument in arguments) {
            if (argument.parent == tool) {
                invoke(action, argument)
            }
        }
    }

    function const schema(tool : Tool) : string {
        var properties, required : array<string>
        self.each_argument(tool.name) $(argument) {
            properties.push(argument.schema())
            if (argument.required) {
                required.push(quoted(argument.name))
            }
        }
        let fields = join(properties, ",")
        let needed = join(required, ",")
        let input = "\{\"type\":\"object\",\"properties\":\{{fields}},\"required\":[{needed}],\"additionalProperties\":false}"
        let hints = "\{\"readOnlyHint\":{!tool.changes},\"destructiveHint\":{tool.changes},\"openWorldHint\":false}"
        return "\{\"name\":{quoted(tool.name)},\"description\":{quoted(tool.about)},\"inputSchema\":{input},\"annotations\":{hints}}"
    }

    function const list() : string {
        var rows : array<string>
        for (tool in tools) {
            rows.push(self.schema(tool))
        }
        return join(rows, ",")
    }

    function const problem(tool : string; values : JsonValue?) : string {
        if (!(values.value is _object)) {
            return "the arguments must be an object"
        }
        var names : array<string>
        var found = ""
        self.each_argument(tool) $(argument) {
            names.push(argument.name)
            if (values.key_exists(argument.name)) {
                found = empty(found) ? argument.problem(values?[argument.name]) : found
            } elif (argument.required) {
                found = empty(found) ? "{argument.name} is missing" : found
            }
        }
        for (name in keys(values.value as _object)) {
            if (names.find_index(name) < 0) {
                let known = join(names, ", ")
                return "there is no argument {name}, {tool} takes: {known}"
            }
        }
        return found
    }
}

function add(var tools : ToolTable; name : string; tool : Tool) {
    tools.tools.push(tool)
    tools.tools[length(tools.tools) - 1].name = name
}

function add(var tools : ToolTable; name : string; argument : Argument) {
    tools.arguments.push(argument)
    tools.arguments[length(tools.arguments) - 1].name = name
}

function quoted(text : string) : string {
    return write_json_compact(JV(text))
}

function without_marks(text : string) : string {
    var plain = text
    for (mark, letter in fixed_array("@L", "@P", "@Y", "&"), fixed_array("\n", "\n", "", "")) {
        plain = replace(plain, mark, letter)
    }
    return plain
}

function answer(value) : ToolReply {
    return ToolReply(text = sprint_json(value, false))
}

function done(text : string) : ToolReply {
    return ToolReply(text = text)
}

function refuse(reason : string) : ToolReply {
    return ToolReply(text = reason, failed = true)
}
