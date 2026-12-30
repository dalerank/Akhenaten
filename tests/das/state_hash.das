module state_hash shared public

require tests/integral_test public
require daslib/strings_boost

function hash_parts(hash : string) : table<string; string> {
    var parts : table<string; string>
    for (part in split(hash, ";")) {
        let equals = find(part, "=")
        if (equals > 0) {
            parts[slice(part, 0, equals)] = slice(part, equals + 1)
        }
    }
    return <- parts
}

function changed_chunks(before, after : string) : string {
    let was <- hash_parts(before)
    let now <- hash_parts(after)
    var changed : array<string>
    for (name, hash in keys(was), values(was)) {
        if (name != "total" && (!key_exists(now, name) || now?[name] ?? "" != hash)) {
            changed.push(name)
        }
    }
    for (name in keys(now)) {
        if (!key_exists(was, name)) {
            changed.push(name)
        }
    }
    sort(changed)
    return join(changed, " ")
}

function check_same_state(before, after, what : string) {
    check(!empty(before) && !empty(after), "the state hash is read")
    check_equal(changed_chunks(before, after), "", "the chunks changed by {what}")
    check_equal(after, before, "the state hash after {what}")
}
