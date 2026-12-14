#include "jsi.h"
#include "jsvalue.h"
#include "jsbuiltin.h"
#include "utf.h"
#include "regexp.h"

#include <limits.h>

js_StringNode empty_string = js_intern("");

static const char *checkstring(js_State *J, int idx)
{
    if (!J->iscoercible(idx)) {
        js_typeerror(J, "string function called on null or undefined");
    }

	return js_strnode_cstr(js_tostring(J, idx));
}

int js_runeat(js_State *J, const char *s, int i)
{
	Rune rune = 0;
	while (i-- >= 0) {
		rune = *(unsigned char*)s;
		if (rune < Runeself) {
			if (rune == 0)
				return 0;
			++s;
		} else
			s += chartorune(&rune, s);
	}
	return rune;
}

const char *js_utfidxtoptr(const char *s, int i)
{
	Rune rune;
	while (i-- > 0) {
		rune = *(unsigned char*)s;
		if (rune < Runeself) {
			if (rune == 0)
				return NULL;
			++s;
		} else
			s += chartorune(&rune, s);
	}
	return s;
}

int js_utfptrtoidx(const char *s, const char *p)
{
	Rune rune;
	int i = 0;
	while (s < p) {
		if (*(unsigned char *)s < Runeself)
			++s;
		else
			s += chartorune(&rune, s);
		++i;
	}
	return i;
}

static void jsB_new_String(js_State *J)
{
    J->newstring(J->gettop() > 1 ? js_strnode_cstr(js_tostring(J, 1)) : "");
}

static void jsB_String(js_State *J)
{
    J->pushstring(J->gettop() > 1 ? js_tostring(J, 1) : js_intern(""));
}

static void Sp_toString(js_State *J)
{
	js_Object *self = J->toobject(0);
	if (self->type != JS_CSTRING) js_typeerror(J, "not a string");
	J->pushliteral(self->u.s.string);
}

static void Sp_valueOf(js_State *J)
{
	js_Object *self = J->toobject(0);
	if (self->type != JS_CSTRING) js_typeerror(J, "not a string");
	J->pushliteral(self->u.s.string);
}

static void Sp_charAt(js_State *J)
{
	char buf[UTFmax + 1];
	const char *s = checkstring(J, 0);
	int pos = js_tointeger(J, 1);
	Rune rune = js_runeat(J, s, pos);
	if (rune > 0) {
		buf[runetochar(buf, &rune)] = 0;
		J->pushstring(buf);
	} else {
		J->pushliteral(js_intern(""));
	}
}

static void Sp_charCodeAt(js_State *J)
{
	const char *s = checkstring(J, 0);
	int pos = js_tointeger(J, 1);
	Rune rune = js_runeat(J, s, pos);
	if (rune > 0)
		js_pushnumber(J, rune);
	else
		js_pushnumber(J, NAN);
}

static void Sp_concat(js_State *J)
{
	int i, top = J->gettop();
	int n;
	char * volatile out;
	const char *s;

	if (top == 1)
		return;

	s = checkstring(J, 0);
    n = static_cast<int>(strlen(s));
    out = (char*)js_frame_alloc(J, n + 1);
    strcpy(out, s);

    if (js_try(J)) {
        js_frame_free(J, out);
        js_throw(J);
    }

    for (i = 1; i < top; ++i) {
        s = js_strnode_cstr(js_tostring(J, i));
		int old_n = n;
		n += strlen(s);
		char *new_out = (char*)js_frame_alloc(J, n + 1);
		memcpy(new_out, out, old_n + 1); /* copy including null terminator */
		strcat(new_out, s);
		out = new_out;
    }

    J->pushstring(out);
    js_endtry(J);
    js_frame_free(J, out);
}

static void Sp_indexOf(js_State *J)
{
	const char *haystack = checkstring(J, 0);
    const char* needle = js_strnode_cstr(js_tostring(J, 1));
	int pos = js_tointeger(J, 2);
    int len = static_cast<int>(strlen(needle));
    int k = 0;
    Rune rune;
    while (*haystack) {
        if (k >= pos && !strncmp(haystack, needle, len)) {
            js_pushnumber(J, k);
            return;
        }
        haystack += chartorune(&rune, haystack);
        ++k;
    }
    js_pushnumber(J, -1);
}

static void Sp_lastIndexOf(js_State *J)
{
	const char *haystack = checkstring(J, 0);
    const char* needle = js_strnode_cstr(js_tostring(J, 1));
    int pos = J->isdefined(2) ? js_tointeger(J, 2) : static_cast<int>(strlen(haystack));
    int len = static_cast<int>(strlen(needle));
    int k = 0, last = -1;
    Rune rune;
    while (*haystack && k <= pos) {
        if (!strncmp(haystack, needle, len))
            last = k;
        haystack += chartorune(&rune, haystack);
        ++k;
    }
    js_pushnumber(J, last);
}

static void Sp_localeCompare(js_State *J)
{
	const char *a = checkstring(J, 0);
    const char* b = js_strnode_cstr(js_tostring(J, 1));
	js_pushnumber(J, strcmp(a, b));
}

static void Sp_slice(js_State *J)
{
	const char *str = checkstring(J, 0);
	const char *ss, *ee;
	int len = utflen(str);
	int s = js_tointeger(J, 1);
	int e = J->isdefined(2) ? js_tointeger(J, 2) : len;

	s = s < 0 ? s + len : s;
	e = e < 0 ? e + len : e;

	s = s < 0 ? 0 : s > len ? len : s;
	e = e < 0 ? 0 : e > len ? len : e;

	if (s < e) {
		ss = js_utfidxtoptr(str, s);
		ee = js_utfidxtoptr(ss, e - s);
	} else {
		ss = js_utfidxtoptr(str, e);
		ee = js_utfidxtoptr(ss, s - e);
	}

    js_pushlstring(J, ss, static_cast<int>(ee - ss));
}

static void Sp_substring(js_State *J)
{
	const char *str = checkstring(J, 0);
	const char *ss, *ee;
	int len = utflen(str);
	int s = js_tointeger(J, 1);
	int e = J->isdefined(2) ? js_tointeger(J, 2) : len;

	s = s < 0 ? 0 : s > len ? len : s;
	e = e < 0 ? 0 : e > len ? len : e;

	if (s < e) {
		ss = js_utfidxtoptr(str, s);
		ee = js_utfidxtoptr(ss, e - s);
	} else {
		ss = js_utfidxtoptr(str, e);
		ee = js_utfidxtoptr(ss, s - e);
	}

    js_pushlstring(J, ss, static_cast<int>(ee - ss));
}

static void Sp_toLowerCase(js_State *J)
{
	const char *src = checkstring(J, 0);
    char* dst = (char*)js_frame_alloc(J, UTFmax * static_cast<int>(strlen(src)) + 1);
    const char* s = src;
    char* d = dst;
    Rune rune;
    while (*s) {
        s += chartorune(&rune, s);
        rune = tolowerrune(rune);
        d += runetochar(d, &rune);
    }
    *d = 0;
    if (js_try(J)) {
        js_frame_free(J, dst);
        js_throw(J);
    }
    J->pushstring(dst);
    js_endtry(J);
    js_frame_free(J, dst);
}

static void Sp_toUpperCase(js_State *J)
{
	const char *src = checkstring(J, 0);
    char* dst = (char*)js_frame_alloc(J, UTFmax * static_cast<int>(strlen(src)) + 1);
    const char* s = src;
    char* d = dst;
    Rune rune;
    while (*s) {
        s += chartorune(&rune, s);
        rune = toupperrune(rune);
        d += runetochar(d, &rune);
    }
    *d = 0;
    if (js_try(J)) {
        js_frame_free(J, dst);
        js_throw(J);
    }
    J->pushstring(dst);
    js_endtry(J);
    js_frame_free(J, dst);
}

static int istrim(int c)
{
	return c == 0x9 || c == 0xB || c == 0xC || c == 0x20 || c == 0xA0 || c == 0xFEFF ||
		c == 0xA || c == 0xD || c == 0x2028 || c == 0x2029;
}

static void Sp_trim(js_State *J)
{
	const char *s, *e;
	s = checkstring(J, 0);
	while (istrim(*s))
		++s;
	e = s + strlen(s);
	while (e > s && istrim(e[-1]))
		--e;
    js_pushlstring(J, s, static_cast<int>(e - s));
}

static void Sp_repeat(js_State* J) {
    const char* s = checkstring(J, 0);
    const int count = js_tointeger(J, 1);
    const size_t n = strlen(s);
    if (count <= 0 || n == 0 || n * (size_t)count >= (size_t)INT_MAX) {
        J->pushstring("");
        return;
    }

    char* out = (char*)js_malloc(J, n * count + 1);
    if (js_try(J)) {
        js_free(J, out);
        js_throw(J);
    }
    for (int i = 0; i < count; ++i)
        memcpy(out + n * i, s, n);
    out[n * count] = 0;
    J->pushstring(out);
    js_endtry(J);
    js_free(J, out);
}

static void S_fromCharCode(js_State *J)
{
	int i, top = J->gettop();
	Rune c;
	char *s, *p;

	s = p = (char *)js_malloc(J, (top-1) * UTFmax + 1);

	if (js_try(J)) {
		js_free(J, s);
		js_throw(J);
	}

	for (i = 1; i < top; ++i) {
		c = js_touint16(J, i);
		p += runetochar(p, &c);
	}
	*p = 0;
	J->pushstring(s);

	js_endtry(J);
	js_free(J, s);
}

static void Sp_match(js_State *J)
{
	js_Regexp *re;
	const char *text;
	int len;
	const char *a, *b, *c, *e;
	Resub m;

	text = checkstring(J, 0);

	if (J->isregexp(1))
		J->copy(1);
	else if (J->isundefined(1))
		J->newregexp("", 0);
	else
        J->newregexp(js_strnode_cstr(js_tostring(J, 1)), 0);

	re = js_toregexp(J, -1);
	if (!(re->flags & JS_REGEXP_G)) {
		js_RegExp_prototype_exec(J, re, text);
		return;
	}

	re->last = 0;

	J->newarray();

	len = 0;
	a = text;
	e = text + strlen(text);
	while (a <= e) {
		if (js_regexec((Reprog*)re->prog, a, &m, a > text ? REG_NOTBOL : 0))
			break;

		b = m.sub[0].sp;
		c = m.sub[0].ep;

        js_pushlstring(J, b, static_cast<int>(c - b));
        js_setindex(J, -2, len++);

        a = c;
        if (c - b == 0)
            ++a;
    }
}

static void Sp_search(js_State *J)
{
	js_Regexp *re;
	const char *text;
	Resub m;

	text = checkstring(J, 0);

	if (J->isregexp(1))
		J->copy(1);
	else if (J->isundefined(1))
		J->newregexp("", 0);
	else
        J->newregexp(js_strnode_cstr(js_tostring(J, 1)), 0);

	re = js_toregexp(J, -1);

	if (!js_regexec((Reprog *)re->prog, text, &m, 0))
		js_pushnumber(J, js_utfptrtoidx(text, m.sub[0].sp));
	else
		js_pushnumber(J, -1);
}

static void Sp_replace_regexp(js_State *J)
{
	js_Regexp *re;
	const char *source, *s, *r;
	js_Buffer *sb = NULL;
	int n, x;
	Resub m;

	source = checkstring(J, 0);
	re = js_toregexp(J, 1);

	if (js_regexec((Reprog *)re->prog, source, &m, 0)) {
		J->copy(0);
		return;
	}

	re->last = 0;

loop:
	s = m.sub[0].sp;
    n = static_cast<int>(m.sub[0].ep - m.sub[0].sp);

    if (J->iscallable(2)) {
        J->copy(2);
        J->pushundefined();
        for (x = 0; m.sub[x].sp; ++x) /* arg 0..x: substring and subexps that matched */
            js_pushlstring(J, m.sub[x].sp, static_cast<int>(m.sub[x].ep - m.sub[x].sp));
        js_pushnumber(J, s - source); /* arg x+2: offset within search string */
        J->copy(0);                   /* arg x+3: search string */
        J->call(2 + x);
        r = js_strnode_cstr(js_tostring(J, -1));
		js_putm(J, &sb, source, s);
		js_puts(J, &sb, r);
		js_pop(J, 1);
    } else {
        r = js_strnode_cstr(js_tostring(J, 2));
		js_putm(J, &sb, source, s);
		while (*r) {
			if (*r == '$') {
				switch (*(++r)) {
				case '$': js_putc(J, &sb, '$'); break;
				case '`': js_putm(J, &sb, source, s); break;
				case '\'': js_puts(J, &sb, s + n); break;
				case '&':
					js_putm(J, &sb, s, s + n);
					break;
				case '0': case '1': case '2': case '3': case '4':
				case '5': case '6': case '7': case '8': case '9':
					x = *r - '0';
					if (r[1] >= '0' && r[1] <= '9')
						x = x * 10 + *(++r) - '0';
					if (x > 0 && x < m.nsub) {
						js_putm(J, &sb, m.sub[x].sp, m.sub[x].ep);
					} else {
						js_putc(J, &sb, '$');
						if (x > 10) {
							js_putc(J, &sb, '0' + x / 10);
							js_putc(J, &sb, '0' + x % 10);
						} else {
							js_putc(J, &sb, '0' + x);
						}
					}
					break;
				default:
					js_putc(J, &sb, '$');
					js_putc(J, &sb, *r);
					break;
				}
				++r;
			} else {
				js_putc(J, &sb, *r++);
			}
		}
    }

    if (re->flags & JS_REGEXP_G) {
        source = m.sub[0].ep;
        if (n == 0) {
            if (*source)
                js_putc(J, &sb, *source++);
            else
                goto end;
        }
        if (!js_regexec((Reprog*)re->prog, source, &m, REG_NOTBOL))
            goto loop;
    }

end:
	js_puts(J, &sb, s + n);
	js_putc(J, &sb, 0);

	if (js_try(J)) {
		js_throw(J);
	}
	J->pushstring(sb ? sb->s : "");
	js_endtry(J);
}

static void Sp_replace_string(js_State *J)
{
    pcstr source, needle;
    pcstr s, r;
	js_Buffer *sb = NULL;
	int n;

	source = checkstring(J, 0);
	needle = js_strnode_cstr(js_tostring(J, 1));

	s = strstr(source, needle);
	if (!s) {
		J->copy(0);
		return;
	}
    n = static_cast<int>(strlen(needle));

    if (J->iscallable(2)) {
        J->copy(2);
        J->pushundefined();
        js_pushlstring(J, s, n);      /* arg 1: substring that matched */
        js_pushnumber(J, s - source); /* arg 2: offset within search string */
        J->copy(0);                   /* arg 3: search string */
        J->call(3);
        r = js_strnode_cstr(js_tostring(J, -1));
        js_putm(J, &sb, source, s);
        js_puts(J, &sb, r);
        js_puts(J, &sb, s + n);
        js_putc(J, &sb, 0);
        js_pop(J, 1);
    } else {
        r = js_strnode_cstr(js_tostring(J, 2));
		js_putm(J, &sb, source, s);
		while (*r) {
			if (*r == '$') {
				switch (*(++r)) {
				case '$': js_putc(J, &sb, '$'); break;
				case '&': js_putm(J, &sb, s, s + n); break;
				case '`': js_putm(J, &sb, source, s); break;
				case '\'': js_puts(J, &sb, s + n); break;
				default: js_putc(J, &sb, '$'); js_putc(J, &sb, *r); break;
				}
				++r;
			} else {
				js_putc(J, &sb, *r++);
			}
		}
		js_puts(J, &sb, s + n);
		js_putc(J, &sb, 0);
    }

    if (js_try(J)) {
        js_throw(J);
    }
    J->pushstring(sb ? sb->s : "");
    js_endtry(J);
}

static void Sp_replace(js_State *J)
{
	if (J->isregexp(1))
		Sp_replace_regexp(J);
	else
		Sp_replace_string(J);
}

static void Sp_split_regexp(js_State *J)
{
	js_Regexp *re;
	const char *text;
	int limit, len, k;
	const char *p, *a, *b, *c, *e;
	Resub m;

	text = checkstring(J, 0);
	re = js_toregexp(J, 1);
	limit = J->isdefined(2) ? js_tointeger(J, 2) : 1 << 30;

	J->newarray();
	len = 0;

	e = text + strlen(text);

	/* splitting the empty string */
	if (e == text) {
		if (js_regexec((Reprog *)re->prog, text, &m, 0)) {
			if (len == limit) return;
            J->pushliteral(empty_string);
			js_setindex(J, -2, 0);
		}
		return;
	}

	p = a = text;
	while (a < e) {
		if (js_regexec((Reprog *)re->prog, a, &m, a > text ? REG_NOTBOL : 0))
			break; /* no match */

		b = m.sub[0].sp;
		c = m.sub[0].ep;

		/* empty string at end of last match */
		if (b == p) {
			++a;
			continue;
		}

		if (len == limit) return;
        js_pushlstring(J, p, static_cast<int>(b - p));
        js_setindex(J, -2, len++);

        for (k = 1; k < m.nsub; ++k) {
            if (len == limit)
                return;
            js_pushlstring(J, m.sub[k].sp, static_cast<int>(m.sub[k].ep - m.sub[k].sp));
            js_setindex(J, -2, len++);
        }

        a = p = c;
    }

    if (len == limit)
        return;
    J->pushstring(p);
    js_setindex(J, -2, len);
}

static void Sp_split_string(js_State *J)
{
	const char *str = checkstring(J, 0);
    const char* sep = js_strnode_cstr(js_tostring(J, 1));
	int limit = J->isdefined(2) ? js_tointeger(J, 2) : 1 << 30;
	int i, n;

	J->newarray();

    n = static_cast<int>(strlen(sep));

    /* empty string */
    if (n == 0) {
        Rune rune;
        for (i = 0; *str && i < limit; ++i) {
            n = chartorune(&rune, str);
            js_pushlstring(J, str, n);
            js_setindex(J, -2, i);
            str += n;
        }
        return;
    }

    for (i = 0; str && i < limit; ++i) {
        const char* s = strstr(str, sep);
        if (s) {
            js_pushlstring(J, str, static_cast<int>(s - str));
            js_setindex(J, -2, i);
            str = s + n;
        } else {
            J->pushstring(str);
            js_setindex(J, -2, i);
            str = NULL;
        }
    }
}

static void Sp_split(js_State *J)
{
	if (J->isundefined(1)) {
		J->newarray();
		J->copy(0);
		js_setindex(J, -2, 0);
	} else if (J->isregexp(1)) {
		Sp_split_regexp(J);
	} else {
		Sp_split_string(J);
	}
}

void jsB_initstring(js_State *J)
{
	J->String_prototype->u.s.string = js_StringNode("");
	J->String_prototype->u.s.length = 0;

	js_pushobject(J, J->String_prototype);
	{
		jsB_propf(J, js_intern("String.prototype.toString"), Sp_toString, 0);
		jsB_propf(J, js_intern("String.prototype.valueOf"), Sp_valueOf, 0);
		jsB_propf(J, js_intern("String.prototype.charAt"), Sp_charAt, 1);
		jsB_propf(J, js_intern("String.prototype.charCodeAt"), Sp_charCodeAt, 1);
		jsB_propf(J, js_intern("String.prototype.concat"), Sp_concat, 0); /* 1 */
		jsB_propf(J, js_intern("String.prototype.indexOf"), Sp_indexOf, 1);
		jsB_propf(J, js_intern("String.prototype.lastIndexOf"), Sp_lastIndexOf, 1);
		jsB_propf(J, js_intern("String.prototype.localeCompare"), Sp_localeCompare, 1);
		jsB_propf(J, js_intern("String.prototype.match"), Sp_match, 1);
		jsB_propf(J, js_intern("String.prototype.replace"), Sp_replace, 2);
		jsB_propf(J, js_intern("String.prototype.search"), Sp_search, 1);
		jsB_propf(J, js_intern("String.prototype.slice"), Sp_slice, 2);
		jsB_propf(J, js_intern("String.prototype.split"), Sp_split, 2);
		jsB_propf(J, js_intern("String.prototype.substring"), Sp_substring, 2);
		jsB_propf(J, js_intern("String.prototype.toLowerCase"), Sp_toLowerCase, 0);
		jsB_propf(J, js_intern("String.prototype.toLocaleLowerCase"), Sp_toLowerCase, 0);
		jsB_propf(J, js_intern("String.prototype.toUpperCase"), Sp_toUpperCase, 0);
		jsB_propf(J, js_intern("String.prototype.toLocaleUpperCase"), Sp_toUpperCase, 0);

		/* ES5 */
        jsB_propf(J, js_intern("String.prototype.trim"), Sp_trim, 0);
        jsB_propf(J, js_intern("String.prototype.repeat"), Sp_repeat, 1);
    }
    J->newcconstructor(jsB_String, jsB_new_String, js_intern("String"), 0); /* 1 */
	{
        jsB_propf(J, js_intern("String.fromCharCode"), S_fromCharCode, 0); /* 1 */
	}
    js_defglobal(J, js_intern("String"), JS_DONTENUM);
}
