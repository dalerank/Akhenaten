#include "jsi.h"
#include "jsparse.h"
#include "jscompile.h"
#include "jsvalue.h"
#include "jsrun.h"
#include "jsbuiltin.h"

#include "core/xstring.h"

#include <assert.h>
#include <cstdint>
#include <new>

static void* js_defaultalloc(void* actx, void* ptr, int size) {
    if (size == 0) {
        free(ptr);
        return NULL;
    }
    if (!ptr)
        return malloc((size_t)size);
    return realloc(ptr, (size_t)size);
}

static void js_defaultpanic(js_State* J) {
    fprintf(stderr, "uncaught exception: %s\n", js_strnode_cstr(js_tostring(J, -1)));
    /* return to javascript to abort */
}

int js_ploadstring(js_State* J, const char* filename, const char* source) {
    if (js_try(J))
        return 1;
    js_loadstring(J, filename, source);
    js_endtry(J);
    return 0;
}

int js_ploadfile(js_State* J, const char* filename) {
    if (js_try(J))
        return 1;
    js_loadfile(J, filename);
    js_endtry(J);
    return 0;
}

static void js_loadstringx(js_State* J, const char* filename, const char* source, int iseval) {
    js_Ast* P;
    js_Function* F;

    if (js_try(J)) {
        jsP_freeparse(J);
        js_throw(J);
    }

    P = jsP_parse(J, filename, source);
    F = jsC_compile(J, P);
    jsP_freeparse(J);
    js_newscript(J, F, iseval ? (J->strict ? J->E : NULL) : J->GE);

    js_endtry(J);
}

void js_loadeval(js_State* J, const char* filename, const char* source) {
    js_loadstringx(J, filename, source, 1);
}

void js_loadstring(js_State* J, const char* filename, const char* source) {
    js_loadstringx(J, filename, source, 0);
}

void js_loadfile(js_State* J, const char* filename) {
    FILE* f;
    char* s;
    int n, t;

    f = fopen(filename, "rb");
    if (!f) {
        js_error(J, "cannot open file: '%s'", filename);
    }

    if (fseek(f, 0, SEEK_END) < 0) {
        fclose(f);
        js_error(J, "cannot seek in file: '%s'", filename);
    }

    n = static_cast<int>(ftell(f));
    if (n < 0) {
        fclose(f);
        js_error(J, "cannot tell in file: '%s'", filename);
    }

    if (fseek(f, 0, SEEK_SET) < 0) {
        fclose(f);
        js_error(J, "cannot seek in file: '%s'", filename);
    }

    s = (char*)js_malloc(J, n + 1); /* add space for string terminator */
    if (!s) {
        fclose(f);
        js_error(J, "cannot allocate storage for file contents: '%s'", filename);
    }

    t = static_cast<int>(fread(s, 1, (size_t)n, f));
    if (t != n) {
        js_free(J, s);
        fclose(f);
        js_error(J, "cannot read data from file: '%s'", filename);
    }

    s[n] = 0; /* zero-terminate string containing file data */

    if (js_try(J)) {
        js_free(J, s);
        fclose(f);
        js_throw(J);
    }

    js_loadstring(J, filename, s);

    js_free(J, s);
    fclose(f);
    js_endtry(J);
}

void js_importfile(js_State* J, const char* filename) {
    if (J->jscimport) {
        J->jscimport(J, filename);
    }
}

js_Import js_registerimport(js_State* J, js_Import importFunc) {
    js_Import old = J->jscimport;
    J->jscimport = importFunc;
    return old;
}

void js_emit(js_State* J, const char* name) {
    if (J->jscemit) {
        J->jscemit(J, name);
    }
}

js_Emit js_registeremit(js_State* J, js_Emit emitFunc) {
    js_Emit old = J->jscemit;
    J->jscemit = emitFunc;
    return old;
}

int js_dostring(js_State* J, const char* source) {
    if (js_try(J)) {
        fprintf(stderr, "%s\n", js_strnode_cstr(js_tostring(J, -1)));
        js_pop(J, 1);
        return 1;
    }
    js_loadstring(J, "[string]", source);
    js_pushglobal(J);
    J->call(0);
    js_pop(J, 1);
    js_endtry(J);
    return 0;
}

int js_dofile(js_State* J, const char* filename) {
    if (js_try(J)) {
        fprintf(stderr, "%s\n", js_strnode_cstr(js_tostring(J, -1)));
        js_pop(J, 1);
        return 1;
    }
    js_loadfile(J, filename);
    js_pushglobal(J);
    J->call(0);
    js_pop(J, 1);
    js_endtry(J);
    return 0;
}

js_Panic js_atpanic(js_State* J, js_Panic panic) {
    js_Panic old = J->panic;
    J->panic = panic;
    return old;
}

void js_setcontext(js_State* J, void* uctx) {
    J->uctx = uctx;
}

void* js_getcontext(js_State* J) {
    return J->uctx;
}

void js_State::bind_global(const js_StringNode name, void *ptr, js_CPtrType ptype) {
    js_Object *obj = jsV_newobject(this, JS_CPTR, NULL);
    obj->u.p.ptr = ptr;
    obj->u.p.ptype = ptype;
    js_pushobject(this, obj);
    js_defglobal(this, name, 0);
}

void js_State::bind_property(const js_StringNode name, void *ptr, js_CPtrType ptype) {
    js_Object *obj = jsV_newobject(this, JS_CPTR, NULL);
    obj->u.p.ptr = ptr;
    obj->u.p.ptype = ptype;
    js_pushobject(this, obj);
    js_setproperty(this, -2, name);
}

void js_State::set_cobj_ptr(void *cpp_object) {
    /* Receiver is stack top: e.g. pushobject, push value, setproperty(-2) pops value — instance remains at -1. */
    toobject(-1)->cobj_ptr = cpp_object;
}

void js_State::bind_offset_property(const js_StringNode name, size_t byte_offset, js_CPtrType ptype) {
    js_Object *obj = jsV_newobject(this, JS_CPTROFF, NULL);
    obj->u.poff.off = byte_offset;
    obj->u.poff.ptype = ptype;
    js_pushobject(this, obj);
    js_setproperty(this, -2, name);
}

void js_set_framealloc(js_State* J, js_Alloc frame_alloc, void* frame_actx) {
    J->frame_alloc = frame_alloc;
    J->frame_actx = frame_actx;
}

void js_set_frame_arena_release(js_State* J, js_FrameArenaRelease fn, void* actx) {
    J->frame_arena_release = fn;
    J->frame_arena_release_actx = actx;
}

void js_enter_frame_zone(js_State* J) {
    if (!J) {
        return;
    }
    ++J->frame_zone_depth;
}

void js_leave_frame_zone(js_State* J) {
    if (!J || J->frame_zone_depth <= 0) {
        return;
    }
    --J->frame_zone_depth;
    if (J->frame_zone_depth == 0 && J->frame_arena_release) {
        J->frame_arena_release(J->frame_arena_release_actx);
    }
}

int js_in_frame_zone(js_State* J) {
    return J && J->frame_zone_depth > 0;
}

unsigned js_frame_escape_count(js_State* J) {
    return J ? J->frame_escape_count : 0;
}

js_State* js_newstate(js_Alloc alloc, void* actx, int flags) {
    js_State* J;

    assert(sizeof(js_Value) == 16);
    assert(soffsetof(js_Value, type) == 15);

    if (!alloc)
        alloc = js_defaultalloc;

    J = (js_State*)alloc(actx, NULL, sizeof *J);
    if (!J)
        return NULL;

    memset(J, 0, sizeof(*J));
    J->text = nullptr;
    J->actx = actx;
    J->alloc = alloc;
    J->frame_actx = actx;
    J->frame_alloc = alloc;

    if (flags & JS_STRICT)
        J->strict = 1;

    J->trace[0].name = "-top-";
    J->trace[0].file = "native";
    J->trace[0].line = 0;

    J->panic = js_defaultpanic;

    J->stack = (js_Value*)alloc(actx, NULL, JS_STACKSIZE * sizeof *J->stack);
    if (!J->stack) {
        alloc(actx, NULL, 0);
        return NULL;
    }

    J->gc_generation = 0;
    J->nextref = 0;

    J->R = jsV_newobject(J, JS_COBJECT, NULL);
    J->G = jsV_newobject(J, JS_COBJECT, NULL);
    J->E = jsR_newenvironment(J, J->G, NULL);
    J->GE = J->E;

    jsB_init(J);

    return J;
}
