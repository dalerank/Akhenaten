#pragma once

#include <cstdint>
#include "core/core.h"
#include "core/xstring.h"
#include "core/bstring.h"
#include "core/vec2i.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/hvector.h"
#include "core/typename.h"
#include "core/stable_array.h"
#include "core/image_desc.h"

#include <vector>
#include <string>
#include <unordered_set>
#include <unordered_map>
#include <variant>
#include <optional>
#include <type_traits>
#include <typeinfo>
#include "core/variant.h"

struct animation_t;
struct token;

#define ANK_CONFIG_STRUCT_EXPAND( x ) x
#define ANK_CONFIG_STRUCT_GET_MACRO(_1, _2, _3, _4, _5, _6, _7, _8, _9, _10, _11, _12, _13, _14, _15, _16, _17, _18, _19, _20, _21, _22, _23, _24, _25, _26, _27, _28, _29, _30, _31, _32, _33, _34, _35, _36, _37, _38, _39, _40, _41, _42, _43, _44, _45, _46, _47, _48, _49, _50, _51, _52, _53, _54, _55, _56, _57, _58, _59, _60, _61, _62, _63, _64, NAME,...) NAME
#define ANK_CONFIG_STRUCT_PASTE(...) ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_GET_MACRO(__VA_ARGS__, \
        ANK_CONFIG_STRUCT_PASTE64, \
        ANK_CONFIG_STRUCT_PASTE63, \
        ANK_CONFIG_STRUCT_PASTE62, \
        ANK_CONFIG_STRUCT_PASTE61, \
        ANK_CONFIG_STRUCT_PASTE60, \
        ANK_CONFIG_STRUCT_PASTE59, \
        ANK_CONFIG_STRUCT_PASTE58, \
        ANK_CONFIG_STRUCT_PASTE57, \
        ANK_CONFIG_STRUCT_PASTE56, \
        ANK_CONFIG_STRUCT_PASTE55, \
        ANK_CONFIG_STRUCT_PASTE54, \
        ANK_CONFIG_STRUCT_PASTE53, \
        ANK_CONFIG_STRUCT_PASTE52, \
        ANK_CONFIG_STRUCT_PASTE51, \
        ANK_CONFIG_STRUCT_PASTE50, \
        ANK_CONFIG_STRUCT_PASTE49, \
        ANK_CONFIG_STRUCT_PASTE48, \
        ANK_CONFIG_STRUCT_PASTE47, \
        ANK_CONFIG_STRUCT_PASTE46, \
        ANK_CONFIG_STRUCT_PASTE45, \
        ANK_CONFIG_STRUCT_PASTE44, \
        ANK_CONFIG_STRUCT_PASTE43, \
        ANK_CONFIG_STRUCT_PASTE42, \
        ANK_CONFIG_STRUCT_PASTE41, \
        ANK_CONFIG_STRUCT_PASTE40, \
        ANK_CONFIG_STRUCT_PASTE39, \
        ANK_CONFIG_STRUCT_PASTE38, \
        ANK_CONFIG_STRUCT_PASTE37, \
        ANK_CONFIG_STRUCT_PASTE36, \
        ANK_CONFIG_STRUCT_PASTE35, \
        ANK_CONFIG_STRUCT_PASTE34, \
        ANK_CONFIG_STRUCT_PASTE33, \
        ANK_CONFIG_STRUCT_PASTE32, \
        ANK_CONFIG_STRUCT_PASTE31, \
        ANK_CONFIG_STRUCT_PASTE30, \
        ANK_CONFIG_STRUCT_PASTE29, \
        ANK_CONFIG_STRUCT_PASTE28, \
        ANK_CONFIG_STRUCT_PASTE27, \
        ANK_CONFIG_STRUCT_PASTE26, \
        ANK_CONFIG_STRUCT_PASTE25, \
        ANK_CONFIG_STRUCT_PASTE24, \
        ANK_CONFIG_STRUCT_PASTE23, \
        ANK_CONFIG_STRUCT_PASTE22, \
        ANK_CONFIG_STRUCT_PASTE21, \
        ANK_CONFIG_STRUCT_PASTE20, \
        ANK_CONFIG_STRUCT_PASTE19, \
        ANK_CONFIG_STRUCT_PASTE18, \
        ANK_CONFIG_STRUCT_PASTE17, \
        ANK_CONFIG_STRUCT_PASTE16, \
        ANK_CONFIG_STRUCT_PASTE15, \
        ANK_CONFIG_STRUCT_PASTE14, \
        ANK_CONFIG_STRUCT_PASTE13, \
        ANK_CONFIG_STRUCT_PASTE12, \
        ANK_CONFIG_STRUCT_PASTE11, \
        ANK_CONFIG_STRUCT_PASTE10, \
        ANK_CONFIG_STRUCT_PASTE9, \
        ANK_CONFIG_STRUCT_PASTE8, \
        ANK_CONFIG_STRUCT_PASTE7, \
        ANK_CONFIG_STRUCT_PASTE6, \
        ANK_CONFIG_STRUCT_PASTE5, \
        ANK_CONFIG_STRUCT_PASTE4, \
        ANK_CONFIG_STRUCT_PASTE3, \
        ANK_CONFIG_STRUCT_PASTE2, \
        ANK_CONFIG_STRUCT_PASTE1)(__VA_ARGS__))
#define ANK_CONFIG_STRUCT_PASTE2(func, v1) func(v1)
#define ANK_CONFIG_STRUCT_PASTE3(func, v1, v2) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE2(func, v2)
#define ANK_CONFIG_STRUCT_PASTE4(func, v1, v2, v3) ANK_CONFIG_STRUCT_PASTE2(func, v1)  ANK_CONFIG_STRUCT_PASTE3(func, v2, v3)
#define ANK_CONFIG_STRUCT_PASTE5(func, v1, v2, v3, v4) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE4(func, v2, v3, v4)
#define ANK_CONFIG_STRUCT_PASTE6(func, v1, v2, v3, v4, v5) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE5(func, v2, v3, v4, v5)
#define ANK_CONFIG_STRUCT_PASTE7(func, v1, v2, v3, v4, v5, v6) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE6(func, v2, v3, v4, v5, v6)
#define ANK_CONFIG_STRUCT_PASTE8(func, v1, v2, v3, v4, v5, v6, v7) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE7(func, v2, v3, v4, v5, v6, v7)
#define ANK_CONFIG_STRUCT_PASTE9(func, v1, v2, v3, v4, v5, v6, v7, v8) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE8(func, v2, v3, v4, v5, v6, v7, v8)
#define ANK_CONFIG_STRUCT_PASTE10(func, v1, v2, v3, v4, v5, v6, v7, v8, v9) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE9(func, v2, v3, v4, v5, v6, v7, v8, v9)
#define ANK_CONFIG_STRUCT_PASTE11(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE10(func, v2, v3, v4, v5, v6, v7, v8, v9, v10)
#define ANK_CONFIG_STRUCT_PASTE12(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE11(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11)
#define ANK_CONFIG_STRUCT_PASTE13(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE12(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12)
#define ANK_CONFIG_STRUCT_PASTE14(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE13(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13)
#define ANK_CONFIG_STRUCT_PASTE15(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE14(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14)
#define ANK_CONFIG_STRUCT_PASTE16(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE15(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15)
#define ANK_CONFIG_STRUCT_PASTE17(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE16(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16)
#define ANK_CONFIG_STRUCT_PASTE18(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE17(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17)
#define ANK_CONFIG_STRUCT_PASTE19(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE18(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18)
#define ANK_CONFIG_STRUCT_PASTE20(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE19(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19)
#define ANK_CONFIG_STRUCT_PASTE21(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE20(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20)
#define ANK_CONFIG_STRUCT_PASTE22(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE21(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21)
#define ANK_CONFIG_STRUCT_PASTE23(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE22(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22)
#define ANK_CONFIG_STRUCT_PASTE24(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE23(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23)
#define ANK_CONFIG_STRUCT_PASTE25(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE24(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24)
#define ANK_CONFIG_STRUCT_PASTE26(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE25(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25)
#define ANK_CONFIG_STRUCT_PASTE27(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE26(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26)
#define ANK_CONFIG_STRUCT_PASTE28(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE27(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27)
#define ANK_CONFIG_STRUCT_PASTE29(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE28(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28)
#define ANK_CONFIG_STRUCT_PASTE30(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE29(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29)
#define ANK_CONFIG_STRUCT_PASTE31(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE30(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30)
#define ANK_CONFIG_STRUCT_PASTE32(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE31(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31)
#define ANK_CONFIG_STRUCT_PASTE33(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE32(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32)
#define ANK_CONFIG_STRUCT_PASTE34(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE33(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33)
#define ANK_CONFIG_STRUCT_PASTE35(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE34(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34)
#define ANK_CONFIG_STRUCT_PASTE36(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE35(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35)
#define ANK_CONFIG_STRUCT_PASTE37(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE36(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36)
#define ANK_CONFIG_STRUCT_PASTE38(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE37(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37)
#define ANK_CONFIG_STRUCT_PASTE39(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE38(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38)
#define ANK_CONFIG_STRUCT_PASTE40(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE39(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39)
#define ANK_CONFIG_STRUCT_PASTE41(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE40(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40)
#define ANK_CONFIG_STRUCT_PASTE42(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE41(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41)
#define ANK_CONFIG_STRUCT_PASTE43(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE42(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42)
#define ANK_CONFIG_STRUCT_PASTE44(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE43(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43)
#define ANK_CONFIG_STRUCT_PASTE45(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE44(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44)
#define ANK_CONFIG_STRUCT_PASTE46(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE45(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45)
#define ANK_CONFIG_STRUCT_PASTE47(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE46(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46)
#define ANK_CONFIG_STRUCT_PASTE48(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE47(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47)
#define ANK_CONFIG_STRUCT_PASTE49(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE48(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48)
#define ANK_CONFIG_STRUCT_PASTE50(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE49(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49)
#define ANK_CONFIG_STRUCT_PASTE51(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE50(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50)
#define ANK_CONFIG_STRUCT_PASTE52(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE51(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51)
#define ANK_CONFIG_STRUCT_PASTE53(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE52(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52)
#define ANK_CONFIG_STRUCT_PASTE54(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE53(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53)
#define ANK_CONFIG_STRUCT_PASTE55(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE54(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54)
#define ANK_CONFIG_STRUCT_PASTE56(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE55(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55)
#define ANK_CONFIG_STRUCT_PASTE57(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE56(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56)
#define ANK_CONFIG_STRUCT_PASTE58(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE57(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57)
#define ANK_CONFIG_STRUCT_PASTE59(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE58(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58)
#define ANK_CONFIG_STRUCT_PASTE60(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE59(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59)
#define ANK_CONFIG_STRUCT_PASTE61(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE60(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60)
#define ANK_CONFIG_STRUCT_PASTE62(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE61(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61)
#define ANK_CONFIG_STRUCT_PASTE63(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE62(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62)
#define ANK_CONFIG_STRUCT_PASTE64(func, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63) ANK_CONFIG_STRUCT_PASTE2(func, v1) ANK_CONFIG_STRUCT_PASTE63(func, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63)

#define ANK_PROPERTY_FROM(v1) if (name == #v1) { return std::make_optional<bvariant>(bvariant(data.v1)); }
#define ANK_PROPERTY_SET(v1) if (name == #v1) { data.v1 = archive_helper::coerce<std::decay_t<decltype(data.v1)>>(value); return true; }
#define ANK_PROPERTY_NAME(v1) out.push_back(#v1);

namespace archive_helper {
    template<typename T>
    std::optional<bvariant> get(const T &data, const xstring &name, bool check);

    // Generic property write: declared here, specialized by ANK_CONFIG_PROPERTY.
    template<typename T>
    bool set(T &data, const xstring &name, const bvariant &value, bool check);

    // Generic property name enumeration: declared here, specialized by ANK_CONFIG_PROPERTY.
    template<typename T>
    void names(std::vector<xstring> &out);

    inline double bvariant_to_number(const bvariant &v) {
        switch (v.value_type()) {
        case bvariant::etype_bool: return v.as_bool() ? 1.0 : 0.0;
        case bvariant::etype_u16: return (double)v.as_u16();
        case bvariant::etype_int32: return (double)v.as_int32();
        case bvariant::etype_uint32: return (double)v.as_uint32();
        case bvariant::etype_uint64: return (double)v.as_uint64();
        case bvariant::etype_float: return (double)v.as_float();
        default: return 0.0;
        }
    }

    template<typename F>
    inline F coerce(const bvariant &v) {
        if constexpr (std::is_same_v<F, bool>) {
            return bvariant_to_number(v) != 0.0;
        } else if constexpr (std::is_same_v<F, xstring>) {
            return v.is_str() ? v.as_str() : xstring();
        } else if constexpr (std::is_same_v<F, vec2i>) {
            return v.is_vec2i() ? v.as_vec2i() : vec2i{};
        } else if constexpr (std::is_same_v<F, tile2i>) {
            return v.is_tile2i() ? v.as_tile2i() : tile2i{};
        } else if constexpr (std::is_floating_point_v<F>) {
            return (F)bvariant_to_number(v);
        } else if constexpr (std::is_integral_v<F> || std::is_enum_v<F>) {
            return (F)(int64_t)bvariant_to_number(v);
        } else {
            return F{};
        }
    }
}

template<typename, typename = void> struct class_has_init_function : std::false_type {};
template<typename T> struct class_has_init_function<T, std::void_t<decltype(std::declval<T &>().archive_init())>> : std::true_type {};
template<typename T> constexpr bool class_has_init_function_v = class_has_init_function<T>::value;

namespace config_reflect {
    enum e_kind : uint8_t { kind_int, kind_uint, kind_float, kind_bool, kind_struct, kind_custom };

    struct struct_info;
    struct container_info;

    struct field_info {
        pcstr name;
        uint32_t offset;
        e_kind kind;
        uint32_t size;
        const struct_info* nested;
        const std::type_info* custom;
        const container_info* container;
    };

    enum e_shape : uint8_t { shape_list, shape_array, shape_map, shape_keyed };

    struct container_info {
        using visit_fn = void(void* context, pcstr key, const void* item);
        using fill_fn = void(void* context, void* row);

        e_shape shape;
        uint32_t size;
        uint32_t align;
        uint32_t capacity;
        field_info item;
        const void* defaults;
        size_t (*count)(const void* container);
        void* (*at)(void* container, size_t index);
        void* (*add)(void* container, pcstr key);
        const void* (*find)(const void* container, pcstr key);
        void (*clear)(void* container);
        void (*each)(const void* container, void* context, visit_fn* visit);
        void* (*place)(void* container, void* context, fill_fn* fill);
    };

    struct struct_info {
        pcstr name;
        uint32_t size;
        uint32_t align;
        std::vector<field_info> fields;
    };

    template <typename T>
    struct reflect {
        static constexpr bool defined = false;
        template <typename R = T>
        static const struct_info* info() {
            return nullptr;
        }
    };

    template <typename F>
    const container_info* container_of();

    template <typename F>
    field_info describe(pcstr name, uint32_t offset) {
        field_info result{name, offset, kind_custom, uint32_t(sizeof(F)), nullptr, &typeid(F), nullptr};
        if constexpr (std::is_same_v<F, bool>) {
            result.kind = kind_bool;
        } else if constexpr (std::is_enum_v<F>) {
            result.kind = std::is_signed_v<std::underlying_type_t<F>> ? kind_int : kind_uint;
        } else if constexpr (std::is_integral_v<F>) {
            result.kind = std::is_signed_v<F> ? kind_int : kind_uint;
        } else if constexpr (std::is_floating_point_v<F>) {
            result.kind = kind_float;
        } else if constexpr (reflect<F>::defined) {
            result.kind = kind_struct;
            result.nested = reflect<F>::template info<>();
        } else {
            result.container = container_of<F>();
        }
        return result;
    }

    template <typename S, typename B, typename F>
    field_info field(pcstr name, F B::* member) {
        alignas(S) static unsigned char storage[sizeof(S)];
        S* object = reinterpret_cast<S*>(storage);
        const auto* address = reinterpret_cast<const unsigned char*>(&(static_cast<B*>(object)->*member));
        return describe<F>(name, uint32_t(address - storage));
    }

    template <typename C, typename T>
    struct container_base {
        using item_t = T;

        static const void* defaults() {
            static const T value = T();
            return &value;
        }
        static size_t count(const void* c) { return ((const C*)c)->size(); }
        static void* at(void* c, size_t index) { return &(*(C*)c)[index]; }
        static const void* find(const void*, pcstr) { return nullptr; }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const T& item : *(const C*)c) {
                visit(context, nullptr, &item);
            }
        }
        static void* place(void*, void*, container_info::fill_fn*) { return nullptr; }
    };

    template <typename C, typename T, size_t N>
    struct list_ops : container_base<C, T> {
        static constexpr e_shape shape = shape_list;
        static constexpr size_t capacity = N;

        static void* add(void* c, pcstr) {
            C& list = *(C*)c;
            return list.size() < N ? &list.emplace_back() : nullptr;
        }
        static void clear(void* c) { ((C*)c)->clear(); }
    };

    template <typename F>
    struct container_ops;

    template <typename T, size_t N>
    struct container_ops<svector<T, N>> : list_ops<svector<T, N>, T, N> {};

    template <typename T, size_t N, bool W>
    struct container_ops<hvector<T, N, W>> : list_ops<hvector<T, N, W>, T, N> {};

    template <typename T, size_t N>
    struct container_ops<std::array<T, N>> : container_base<std::array<T, N>, T> {
        static constexpr e_shape shape = shape_array;
        static constexpr size_t capacity = N;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { *(std::array<T, N>*)c = std::array<T, N>(); }
    };

    template <typename T>
    struct container_ops<stable_array<T>> : container_base<stable_array<T>, T> {
        static constexpr e_shape shape = shape_keyed;
        static constexpr size_t capacity = stable_array_max_elements<T>::max_elements;

        static void* add(void*, pcstr) { return nullptr; }
        static void clear(void* c) { ((stable_array<T>*)c)->fill(T()); }
        static void* place(void* c, void* context, container_info::fill_fn* fill) {
            T row = T();
            fill(context, &row);
            const size_t slot = std::hash<T>()(row);
            if (slot >= capacity) {
                return nullptr;
            }
            T& item = (*(stable_array<T>*)c)[slot];
            item = row;
            return &item;
        }
    };

    template <typename T>
    struct container_ops<std::unordered_map<xstring, T>> : container_base<std::unordered_map<xstring, T>, T> {
        using map_t = std::unordered_map<xstring, T>;
        static constexpr e_shape shape = shape_map;
        static constexpr size_t capacity = 0;

        static void* at(void*, size_t) { return nullptr; }
        static void* add(void* c, pcstr key) {
            T& item = (*(map_t*)c)[xstring(key)];
            item = T();
            item.key = xstring(key);
            return &item;
        }
        static const void* find(const void* c, pcstr key) {
            const auto it = ((const map_t*)c)->find(xstring(key));
            return it == ((const map_t*)c)->end() ? nullptr : &it->second;
        }
        static void clear(void* c) { ((map_t*)c)->clear(); }
        static void each(const void* c, void* context, container_info::visit_fn* visit) {
            for (const auto& [key, item] : *(const map_t*)c) {
                visit(context, key.c_str(), &item);
            }
        }
    };

    template <typename F, typename = void>
    struct is_container : std::false_type {};

    template <typename F>
    struct is_container<F, std::void_t<typename container_ops<F>::item_t>> : std::true_type {};

    template <typename F>
    const container_info* container_of() {
        if constexpr (is_container<F>::value) {
            using ops = container_ops<F>;
            static const container_info info{ops::shape, uint32_t(sizeof(F)), uint32_t(alignof(F)),
              uint32_t(ops::capacity), describe<typename ops::item_t>("", 0), ops::defaults(), &ops::count, &ops::at,
              &ops::add, &ops::find, &ops::clear, &ops::each, &ops::place};
            return &info;
        } else {
            return nullptr;
        }
    }
} // namespace config_reflect

#define ANK_REFLECT_FIELD(v1) result.fields.push_back(::config_reflect::field<reflected_t>(#v1, &reflected_t::v1));

template <typename Type>
inline void call_init_if_exists(Type& value) {
    if constexpr (class_has_init_function_v<Type>) {
        value.archive_init();
    }
}

#define ANK_CONFIG_STRUCT(Type, ...)                                                                   \
    namespace config_reflect {                                                                         \
        template <>                                                                                    \
        struct reflect<Type> {                                                                         \
            static constexpr bool defined = true;                                                      \
            template <typename R = Type>                                                               \
            static const struct_info* info() {                                                         \
                using reflected_t = R;                                                                 \
                static const struct_info table = [] {                                                  \
                    struct_info result{#Type, uint32_t(sizeof(R)), uint32_t(alignof(R)), {}};          \
                    ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_REFLECT_FIELD, __VA_ARGS__)); \
                    return result;                                                                     \
                }();                                                                                   \
                return &table;                                                                         \
            }                                                                                          \
        };                                                                                             \
    }

// Use only at global (or named) namespace scope, never inside an anonymous one (MSVC: C2988 / nested archive_helper).
#define ANK_CONFIG_PROPERTY(Type, ...)                                                            \
namespace archive_helper {                                                                        \
    template<> inline std::optional<bvariant> get<Type>(const Type &data, const xstring &name, bool c) { \
        if (!c) return {};                                                                        \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_FROM, __VA_ARGS__));        \
        return {};                                                                                \
    }                                                                                             \
    template<> inline bool set<Type>(Type &data, const xstring &name, const bvariant &value, bool c) { \
        if (!c) return false;                                                                     \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_SET, __VA_ARGS__));         \
        return false;                                                                             \
    }                                                                                             \
    template<> inline void names<Type>(std::vector<xstring> &out) {                               \
        ANK_CONFIG_STRUCT_EXPAND(ANK_CONFIG_STRUCT_PASTE(ANK_PROPERTY_NAME, __VA_ARGS__));        \
    }                                                                                             \
}

#define ANK_DECLARE_CONFIG_ITERATOR(func) void func(); \
    namespace config {int ANK_CONFIG_PULL_VAR_NAME(func) = 1;} \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func)


#define ANK_REGISTER_CONFIG_ITERATOR(func)                                         \
    func();                                                                        \
    namespace config {                                                             \
        int ANK_CONFIG_PULL_VAR_NAME(func) = 1;                                    \
    }                                                                              \
    static config::ArchiveIterator ANK_CONFIG_CC1(config_handler, __LINE__)(func); \
    void func()

namespace config {

    struct ConfigTag {};
    using config_iterator_function_cb = void();
    using ArchiveIterator = FuncLinkedList<config_iterator_function_cb *, ConfigTag>;

    struct type_enum {
        void (*sink)(int id, pcstr name) = nullptr;
        void (*table)(const std::type_info& type, std::string_view cpp_name, int size, bool is_signed,
          const token* values, int count, const token& end)
          = nullptr;

        template <typename T>
        void add(const T& tokens) const {
            if (sink) {
                for (const auto& value : tokens.values) {
                    sink(value.id, value.name);
                }
                sink(tokens.end_token().id, tokens.end_token().name);
            }
            if (table) {
                using enum_t = typename T::value_type;
                table(typeid(enum_t), type_name<enum_t>(), (int)sizeof(enum_t),
                  std::is_signed_v<std::underlying_type_t<enum_t>>, tokens.values.data(), (int)T::N,
                  tokens.end_token());
            }
        }
    };
    using config_iterator_enum_function_cb = void(type_enum);
    using EnumIterator = FuncLinkedList<config_iterator_enum_function_cb*, ConfigTag>;

} // end namespace config

#define ANK_CONFIG_ENUM(enumt)                                                                   \
    enumt;                                                                                       \
    void register_enum_##enumt(config::type_enum);                                               \
    namespace config {                                                                           \
        int ANK_CONFIG_PULL_VAR_NAME(register_enum_##enumt) = 1;                                 \
    }                                                                                            \
    static config::EnumIterator ANK_CONFIG_CC1(config_handler, __LINE__)(register_enum_##enumt); \
    void register_enum_##enumt(config::type_enum e) {                                            \
        e.add(enumt);                                                                            \
    }

#define REPLICATE_STATIC_PARAMS_FROM_CONFIG(class_name)         \
    class_name::model_type model_##class_name;                  \
    ANK_DECLARE_CONFIG_ITERATOR(config_load_model##class_name); \
    void config_load_model##class_name() {                      \
        class_name::model_type::static_params_load();           \
        call_init_if_exists(model_##class_name);                \
    }
