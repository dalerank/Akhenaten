#include "settings_vars.h"

#include <algorithm>
#include <cstring>
#include <map>
#include <optional>
#include <unordered_map>
#include <vector>

#include "core/bstring.h"
#include "core/vfs/vfs.h"
#include "core/log.h"
#include "core/text_file.h"
#include "core/config_registry.h"
#include "core/fixed_memory_resource.h"

class settings_vars_impl_t {
	friend class settings_vars_t;
	settings_vars_impl_t() {
	}

	using variants_map_t = std::unordered_map<xstring, setting_variant>;

public:
	size_t get_count() {
		return _variants.size();
	}

	bool is_defined(xstring name) {
		return _variants.find(name) != _variants.end();
	}

	std::optional<setting_variant> get_variant(const xstring &name) {
		auto it = _variants.find(name);
		if (it == _variants.end()) {
			return {};
		}
		return it->second;
	}

	setting_variant get(const xstring &name, const setting_variant &def) {
		auto it = _variants.find(name);
		if (it == _variants.end()) {
			return def;
		}

		return it->second;
	}

	template<typename T>
	std::optional<T> get(const xstring &name) {
		auto it = _variants.find(name);
		if (it == _variants.end()) {
			return {};
		}

		if (!std::holds_alternative<T>(it->second)) {
		    return {};
        }

		return std::get<T>(it->second);
	}

	template<typename T>
	void set(const xstring &name, const T& value) {
		auto it = _variants.find(name);
		if (it != _variants.end()) {
			if (it->second == setting_variant(value)) {
				return;
			}
		}

		_variants[name] = setting_variant(value);
		if (_sync_task) {
            _sync_task(name);
        }
	}

	const variants_map_t& get_variants() const {
		return _variants;
	}

private:
	variants_map_t _variants;
	std::function<void(xstring)> _sync_task;
};

settings_vars_t::settings_vars_t() {
	static_assert(sizeof(settings_vars_impl_t) <= sizeof(_data), "settings_vars_t size is not 88 bytes");
	_impl = new(_data) settings_vars_impl_t();
}

bool settings_vars_t::is_defined(const xstring &name) {
	return impl().is_defined(name);
}

void settings_vars_t::clear() {
	impl()._variants.clear();
}

setting_variant_type settings_vars_t::type(const xstring &name) {
	auto var = impl().get_variant(name);
	return (var.has_value() ? (setting_variant_type)var.value().index() : setting_none);
}

void settings_vars_t::set_sync_task(std::function<void(xstring)> task) {
	impl()._sync_task = task;
}

void settings_vars_t::foreach_vars(std::function<void(xstring, const setting_variant &)> task) {
	for (const auto& it: impl()._variants) {
		task(it.first, it.second);
	}
}

bool settings_vars_t::get_bool(const xstring &name, bool def) {
	auto v = impl().get<bool>(name);
	return v.value_or(def);
}

void settings_vars_t::set_bool(const xstring &name, bool value) {
	impl().set(name, value);
}

int settings_vars_t::get_int(const xstring &name, int def) {
	auto v = impl().get<float>(name);
	return int(v.value_or(def));
}

void settings_vars_t::set_int(const xstring &name, int value) {
	float v = float(value);
	impl().set(name, v);
}

int64_t settings_vars_t::get_int64(const xstring &name, int64_t def) {
	auto v = impl().get<float>(name);
	return int64_t(v.value_or(def));
}

void settings_vars_t::set_int64(const xstring &name, int64_t value) {
	float v = float(value);
	impl().set(name, v);
}

float settings_vars_t::get_float(const xstring &name, float def) {
	auto v = impl().get<float>(name);
	return v.value_or(def);
}

void settings_vars_t::set_float(const xstring &name, float value) {
	impl().set(name, value);
}

void settings_vars_t::set(const xstring &name, const setting_variant &value) {
    impl().set(name, value);
}

setting_variant settings_vars_t::get(const xstring &name, const setting_variant &def) {
	return impl().get(name, def);
}

xstring settings_vars_t::get_string(const xstring &name, const xstring &def) {
	auto v = impl().get<xstring>(name);
	return v.value_or(def);
}

void settings_vars_t::set_string(const xstring &name, const xstring &value) {
	impl().set(name, value);
}

void settings_vars_t::insert(const settings_vars_t &vars) {
	for (const auto &v : vars.impl()._variants) {
		impl()._variants.insert({ v.first, v.second });
	}
}

std::string settings_vars_t::save() const {
	std::string result;
	result.reserve(1024);

    // Sorted so the saved bytes do not depend on hash-map iteration order.
    std::vector<const settings_vars_impl_t::variants_map_t::value_type*> entries;
    entries.reserve(impl().get_variants().size());
    for (const auto& entry : impl().get_variants()) {
        entries.push_back(&entry);
    }
    std::sort(entries.begin(), entries.end(),
      [](auto a, auto b) { return strcmp(a->first.c_str(), b->first.c_str()) < 0; });

    for (const auto* entry : entries) {
        const auto& key = entry->first;
        const auto& value = entry->second;
        result += key.c_str();
        result += "=";

        switch (value.index()) {
        case setting_bool: {
            result += "b:";
            result += std::get<bool>(value) ? "1" : "0";
            break;
        }
        case setting_float: {
            result += "f:";
            result += std::to_string(std::get<float>(value));
            break;
        }
        case setting_vec2i: {
            const vec2i& v = std::get<vec2i>(value);
            result += "v:";
            result += std::to_string(v.x);
            result += ",";
            result += std::to_string(v.y);
            break;
        }
        case setting_string: {
            const xstring& s = std::get<xstring>(value);
            result += "s:";
            for (size_t i = 0; i < s.size(); ++i) {
                char c = s.c_str()[i];
                if (c == '\\' || c == '\n' || c == '=') {
                    result += '\\';
                }
                result += c;
            }
            break;
        }
        }
        result += "\n";
    }

    return result;
}

void settings_vars_t::load(const std::string& data) {
	if (data.empty()) {
		return;
	}
	
	size_t pos = 0;
	size_t line_start = 0;
	
	while (pos <= data.size()) {
		fixed_memory_resource<char, 1024> string_alloc;

		size_t line_end = data.find('\n', pos);
		if (line_end == std::string::npos) {
			line_end = data.size();
		}
		
		if (line_end > line_start) {
			size_t eq_pos = data.find('=', line_start);
			if (eq_pos != std::string::npos && eq_pos < line_end) {
				std::pmr::string key(&string_alloc);
				key = data.substr(line_start, eq_pos - line_start).c_str();
				
				size_t colon_pos = data.find(':', eq_pos);
				if (colon_pos != std::string::npos && colon_pos < line_end) {
					char type = data[eq_pos + 1];
					std::pmr::string value_str(&string_alloc);
					value_str  = data.substr(colon_pos + 1, line_end - colon_pos - 1);
					
					switch (type) {
					case 'b': { // bool
							bool val = (value_str == "1");
							set(key.c_str(), setting_variant(val));
							break;
						}
					case 'f': { // float
							float val = atof(value_str.c_str());
							set(key.c_str(), setting_variant(val));
							break;
						}
					case 'v': { // vec2i
							size_t comma = value_str.find(',');
							if (comma != std::string::npos) {
								int x = atoi(value_str.substr(0, comma).c_str());
								int y = atoi(value_str.substr(comma + 1).c_str());
								set(key.c_str(), setting_variant(vec2i{x, y}));
							}
							break;
						}
					case 's': { // string
							std::pmr::string unescaped(&string_alloc);
							unescaped.reserve(value_str.size());
							for (size_t i = 0; i < value_str.size(); ++i) {
								if (value_str[i] == '\\' && i + 1 < value_str.size()) {
									++i;
								}
								unescaped += value_str[i];
							}
							xstring unescaped_xx = unescaped.c_str();
							set(key.c_str(), setting_variant(unescaped_xx));
							break;
						}
					}
				}
			}
		}
		
		pos = line_end + 1;
		line_start = pos;
	}
}

static constexpr pcstr settings_table = "game_settings";

globals_settings_t::globals_settings_t() {
    set_sync_task([this](xstring) { _dirty = true; });
}

bool globals_settings_t::load_file(pcstr path) {
    if (!_file_backed || !path || !*path) {
        return false;
    }
    vfs::reader file = vfs::file_open(path, "rb");
    if (!file) {
        return false;
    }

    text_file_t text;
    text_value table;
    const bool found = text.read({(const char*)file->data(), (size_t)file->size()}, settings_table, table);
    text.log_issues(path);
    if (!found) {
        return false;
    }

    drop_run_values();
    for (size_t i = 0; i < table.keys.size(); ++i) {
        const xstring name = table.keys[i].c_str();
        const text_value& value = table.items[i];
        switch (value.kind) {
        case text_value::kind_bool:
            set(name, value.number != 0);
            break;
        case text_value::kind_number:
        case text_value::kind_real:
            set(name, (float)value.real);
            break;
        case text_value::kind_string:
            set(name, xstring(value.text.c_str()));
            break;
        case text_value::kind_object:
            if (value.find("x") && value.find("y")) {
                set(name, vec2i{value.r_int("x"), value.r_int("y")});
            }
            break;
        default:
            break;
        }
    }
    _dirty = false;
    logs::info("Loaded settings from %s", path);
    return true;
}

std::string globals_settings_t::file_text(const setting_variant& value) {
    bstring128 number;
    switch (value.index()) {
    case setting_bool:
        return std::get<bool>(value) ? "true" : "false";

    case setting_float:
        number.printf("%.9g", std::get<float>(value));
        return number.c_str();

    case setting_vec2i: {
        const vec2i size = std::get<vec2i>(value);
        number.printf("{ x: %d, y: %d }", size.x, size.y);
        return number.c_str();
    }

    default:
        break;
    }

    std::string text = "'";
    const xstring string = std::get<xstring>(value);
    for (pcstr c = string.empty() ? "" : string.c_str(); *c; ++c) {
        if (*c == '\n') {
            text += "\\n";
            continue;
        }
        if (*c == '\\' || *c == '\'') {
            text += '\\';
        }
        text += *c;
    }
    return text + "'";
}

bool globals_settings_t::save_file(pcstr path) {
    if (!_file_backed || !path || !*path) {
        return false;
    }

    std::map<std::string, std::string> lines;
    foreach_vars([this, &lines](xstring name, const setting_variant& value) {
        lines[name.c_str()] = file_text(value_to_save(name, value));
    });

    const vfs::path fs_file = vfs::path(path).resolve();
    FILE* fp = vfs::file_open_os(fs_file, "wt");
    if (!fp) {
        logs::error("Unable to write settings file %s", fs_file.c_str());
        return false;
    }
    fprintf(fp, "var %s = {\n", settings_table);
    for (const auto& [name, value] : lines) {
        fprintf(fp, "\t%s: %s,\n", name.c_str(), value.c_str());
    }
    fprintf(fp, "}\n");
    vfs::file_close_os(fp);
    _dirty = false;
    return true;
}

void globals_settings_t::save_changes(pcstr path) {
    if (_dirty) {
        save_file(path);
    }
}

void globals_settings_t::set_for_this_run(const xstring& name, const setting_variant& value) {
    const bool dirty = _dirty;
    const setting_variant current = get(name);
    const setting_variant file_value = value_to_save(name, current);
    _run_values[name] = {value, file_value};
    set(name, value);
    _dirty = dirty;
}

const setting_variant& globals_settings_t::value_to_save(const xstring& name, const setting_variant& value) const {
    const auto run = _run_values.find(name);
    return run != _run_values.end() && run->second.value == value ? run->second.file_value : value;
}

void globals_settings_t::drop_run_values() {
    for (const auto& [name, run] : _run_values) {
        if (get(name) == run.value) {
            set(name, run.file_value);
        }
    }
    _run_values.clear();
}

const e_setting_variant_type_tokens_t ANK_CONFIG_ENUM(e_setting_variant_type_tokens);
