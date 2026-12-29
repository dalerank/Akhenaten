#pragma once

#include "daScript/daScript.h"
#include "daScript/simulate/interop.h"

#include "das/das_value.h"

#include <array>
#include <string>
#include <vector>

struct das_native_signature {
    static constexpr int max_args = 8;

    script_type result;
    std::vector<script_type> args;
};

struct SimNode_Native : das::SimNode_ExtFuncCallBase {
    using arg_types = std::array<das_value_type, das_native_signature::max_args>;

    SimNode_Native(const das::LineInfo& at, const char* name, const script_native* fn, das_value_type fn_result,
      const arg_types& fn_args)
      : SimNode_ExtFuncCallBase(at, name), native(fn), result(fn_result), args(fn_args) {}

    DAS_EVAL_ABI vec4f eval(das::Context& ctx) override {
        DAS_PROFILE_NODE
        return result.write(ctx, invoke(ctx));
    }

    bvariant invoke(das::Context& ctx) {
        vec4f raw[das_native_signature::max_args];
        evalArgs(ctx, raw);
        std::array<bvariant, das_native_signature::max_args> values;
        for (int i = 0; i < nArguments; i++) {
            values[i] = args[i].read(raw[i]);
        }
        return native->invoke(values.data());
    }

    const script_native* native;
    das_value_type result;
    arg_types args;
};

template <typename Node>
class das_native_fn : public das::BuiltInFunction {
public:
    das_native_fn(const std::string& das_name, const script_native& fn, const das_native_signature& signature)
      : BuiltInFunction(das_name.c_str(), fn.name), native(fn) {
        callBased = true;
        interopFn = true;
        das::vector<das::TypeDeclPtr> types = {das_value_type::declare(signature.result)};
        for (const script_type& arg : signature.args) {
            types.push_back(das_value_type::declare(arg));
        }
        result_type = das_value_type::of(types[0]);
        for (size_t i = 0; i < signature.args.size(); i++) {
            arg_types[i] = das_value_type::of(types[i + 1]);
        }
        constructInterop(types);
        setSideEffects(das::SideEffects::worstDefault);
    }

    das::SimNode* makeSimNode(das::Context& ctx, const das::vector<das::ExpressionPtr>&) override {
        const char* fn_name = ctx.code->allocateName(name);
        return ctx.code->makeNode<Node>(at, fn_name, &native, result_type, arg_types);
    }

private:
    const script_native& native;
    das_value_type result_type;
    SimNode_Native::arg_types arg_types;
};
