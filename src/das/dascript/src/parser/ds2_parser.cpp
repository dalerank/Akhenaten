/* A Bison parser, made by GNU Bison 3.8.2.  */

/* Bison implementation for Yacc-like parsers in C

   Copyright (C) 1984, 1989-1990, 2000-2015, 2018-2021 Free Software Foundation,
   Inc.

   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <https://www.gnu.org/licenses/>.  */

/* As a special exception, you may create a larger work that contains
   part or all of the Bison parser skeleton and distribute that work
   under terms of your choice, so long as that work isn't itself a
   parser generator using the skeleton or a modified version thereof
   as a parser skeleton.  Alternatively, if you modify or redistribute
   the parser skeleton itself, you may (at your option) remove this
   special exception, which will cause the skeleton and the resulting
   Bison output files to be licensed under the GNU General Public
   License without this special exception.

   This special exception was added by the Free Software Foundation in
   version 2.2 of Bison.  */

/* C LALR(1) parser skeleton written by Richard Stallman, by
   simplifying the original so-called "semantic" parser.  */

/* DO NOT RELY ON FEATURES THAT ARE NOT DOCUMENTED in the manual,
   especially those whose name start with YY_ or yy_.  They are
   private implementation details that can be changed or removed.  */

/* All symbols defined below should begin with yy or YY, to avoid
   infringing on user name space.  This should be done even for local
   variables, as they might otherwise be expanded by user macros.
   There are some unavoidable exceptions within include files to
   define necessary library symbols; they are noted "INFRINGES ON
   USER NAME SPACE" below.  */

/* Identify Bison output, and Bison version.  */
#define YYBISON 30802

/* Bison version string.  */
#define YYBISON_VERSION "3.8.2"

/* Skeleton name.  */
#define YYSKELETON_NAME "yacc.c"

/* Pure parsers.  */
#define YYPURE 2

/* Push parsers.  */
#define YYPUSH 0

/* Pull parsers.  */
#define YYPULL 1

/* Substitute the type names.  */
#define YYSTYPE         DAS2_YYSTYPE
#define YYLTYPE         DAS2_YYLTYPE
/* Substitute the variable and function names.  */
#define yyparse         das2_yyparse
#define yylex           das2_yylex
#define yyerror         das2_yyerror
#define yydebug         das2_yydebug
#define yynerrs         das2_yynerrs

/* First part of user prologue.  */

    #include "daScript/misc/platform.h"
    #include "daScript/simulate/debug_info.h"
    #include "daScript/ast/compilation_errors.h"

    #ifdef _MSC_VER
    #pragma warning(disable:4262)
    #pragma warning(disable:4127)
    #pragma warning(disable:4702)
    #endif

    using namespace das;

    union DAS2_YYSTYPE;
    struct DAS2_YYLTYPE;

    #define YY_NO_UNISTD_H
    #include "lex2.yy.h"

    void das2_yyerror ( DAS2_YYLTYPE * lloc, yyscan_t scanner, const string & error );
    void das2_yyfatalerror ( DAS2_YYLTYPE * lloc, yyscan_t scanner, const string & error, CompilationError cerr );
    int yylex ( DAS2_YYSTYPE *lvalp, DAS2_YYLTYPE *llocp, yyscan_t scanner );
    void yybegin ( const char * str );

    void das2_yybegin_reader ( yyscan_t yyscanner );
    void das2_yyend_reader ( yyscan_t yyscanner );
    void das2_accept_sequence ( yyscan_t yyscanner, const char * seq, size_t seqLen, int lineNo, FileInfo * info, const LineInfo & macroAt );
    void das2_strfmt ( yyscan_t yyscanner );

    namespace das { class Module; }
    void das2_collect_keywords ( das::Module * mod, yyscan_t yyscanner );

    #undef yyextra
    #define yyextra (*((das::DasParserState **)(scanner)))

    #define DAS2_LOC_EMPTY(L) ((L).first_line == (L).last_line && (L).first_column == (L).last_column)
    #define YYLLOC_DEFAULT(Current, Rhs, N) do {                                        \
        int lo_ = 1, hi_ = int(N);                                                      \
        while ( lo_ < hi_ && DAS2_LOC_EMPTY(YYRHSLOC(Rhs, lo_)) ) lo_++;                \
        while ( hi_ > lo_ && DAS2_LOC_EMPTY(YYRHSLOC(Rhs, hi_)) ) hi_--;                \
        if ( N ) {                                                                      \
            (Current).first_line   = YYRHSLOC(Rhs, lo_).first_line;                     \
            (Current).first_column = YYRHSLOC(Rhs, lo_).first_column;                   \
            (Current).last_line    = YYRHSLOC(Rhs, hi_).last_line;                      \
            (Current).last_column  = YYRHSLOC(Rhs, hi_).last_column;                    \
        } else {                                                                        \
            (Current).first_line   = (Current).last_line   = YYRHSLOC(Rhs, 0).last_line;    \
            (Current).first_column = (Current).last_column = YYRHSLOC(Rhs, 0).last_column;  \
        }                                                                               \
    } while (0)


# ifndef YY_CAST
#  ifdef __cplusplus
#   define YY_CAST(Type, Val) static_cast<Type> (Val)
#   define YY_REINTERPRET_CAST(Type, Val) reinterpret_cast<Type> (Val)
#  else
#   define YY_CAST(Type, Val) ((Type) (Val))
#   define YY_REINTERPRET_CAST(Type, Val) ((Type) (Val))
#  endif
# endif
# ifndef YY_NULLPTR
#  if defined __cplusplus
#   if 201103L <= __cplusplus
#    define YY_NULLPTR nullptr
#   else
#    define YY_NULLPTR 0
#   endif
#  else
#   define YY_NULLPTR ((void*)0)
#  endif
# endif

#include "ds2_parser.hpp"
/* Symbol kind.  */
enum yysymbol_kind_t
{
  YYSYMBOL_YYEMPTY = -2,
  YYSYMBOL_YYEOF = 0,                      /* "end of file"  */
  YYSYMBOL_YYerror = 1,                    /* error  */
  YYSYMBOL_YYUNDEF = 2,                    /* "invalid token"  */
  YYSYMBOL_LEXER_ERROR = 3,                /* "lexer error"  */
  YYSYMBOL_DAS_CAPTURE = 4,                /* "capture"  */
  YYSYMBOL_DAS_STRUCT = 5,                 /* "struct"  */
  YYSYMBOL_DAS_CLASS = 6,                  /* "class"  */
  YYSYMBOL_DAS_LET = 7,                    /* "let"  */
  YYSYMBOL_DAS_DEF = 8,                    /* "def"  */
  YYSYMBOL_DAS_WHILE = 9,                  /* "while"  */
  YYSYMBOL_DAS_IF = 10,                    /* "if"  */
  YYSYMBOL_DAS_STATIC_IF = 11,             /* "static_if"  */
  YYSYMBOL_DAS_ELSE = 12,                  /* "else"  */
  YYSYMBOL_DAS_FOR = 13,                   /* "for"  */
  YYSYMBOL_DAS_CATCH = 14,                 /* "recover"  */
  YYSYMBOL_DAS_TRUE = 15,                  /* "true"  */
  YYSYMBOL_DAS_FALSE = 16,                 /* "false"  */
  YYSYMBOL_DAS_NEWT = 17,                  /* "new"  */
  YYSYMBOL_DAS_TYPEINFO = 18,              /* "typeinfo"  */
  YYSYMBOL_DAS_TYPE = 19,                  /* "type"  */
  YYSYMBOL_DAS_IN = 20,                    /* "in"  */
  YYSYMBOL_DAS_IS = 21,                    /* "is"  */
  YYSYMBOL_DAS_AS = 22,                    /* "as"  */
  YYSYMBOL_DAS_ELIF = 23,                  /* "elif"  */
  YYSYMBOL_DAS_STATIC_ELIF = 24,           /* "static_elif"  */
  YYSYMBOL_DAS_ARRAY = 25,                 /* "array"  */
  YYSYMBOL_DAS_RETURN = 26,                /* "return"  */
  YYSYMBOL_DAS_NULL = 27,                  /* "null"  */
  YYSYMBOL_DAS_BREAK = 28,                 /* "break"  */
  YYSYMBOL_DAS_TRY = 29,                   /* "try"  */
  YYSYMBOL_DAS_OPTIONS = 30,               /* "options"  */
  YYSYMBOL_DAS_TABLE = 31,                 /* "table"  */
  YYSYMBOL_DAS_EXPECT = 32,                /* "expect"  */
  YYSYMBOL_DAS_CONST = 33,                 /* "const"  */
  YYSYMBOL_DAS_REQUIRE = 34,               /* "require"  */
  YYSYMBOL_DAS_OPERATOR = 35,              /* "operator"  */
  YYSYMBOL_DAS_ENUM = 36,                  /* "enum"  */
  YYSYMBOL_DAS_FINALLY = 37,               /* "finally"  */
  YYSYMBOL_DAS_DELETE = 38,                /* "delete"  */
  YYSYMBOL_DAS_DEREF = 39,                 /* "deref"  */
  YYSYMBOL_DAS_TYPEDEF = 40,               /* "typedef"  */
  YYSYMBOL_DAS_TYPEDECL = 41,              /* "typedecl"  */
  YYSYMBOL_DAS_WITH = 42,                  /* "with"  */
  YYSYMBOL_DAS_AKA = 43,                   /* "aka"  */
  YYSYMBOL_DAS_ASSUME = 44,                /* "assume"  */
  YYSYMBOL_DAS_CAST = 45,                  /* "cast"  */
  YYSYMBOL_DAS_OVERRIDE = 46,              /* "override"  */
  YYSYMBOL_DAS_ABSTRACT = 47,              /* "abstract"  */
  YYSYMBOL_DAS_UPCAST = 48,                /* "upcast"  */
  YYSYMBOL_DAS_ITERATOR = 49,              /* "iterator"  */
  YYSYMBOL_DAS_VAR = 50,                   /* "var"  */
  YYSYMBOL_DAS_ADDR = 51,                  /* "addr"  */
  YYSYMBOL_DAS_CONTINUE = 52,              /* "continue"  */
  YYSYMBOL_DAS_WHERE = 53,                 /* "where"  */
  YYSYMBOL_DAS_PASS = 54,                  /* "pass"  */
  YYSYMBOL_DAS_REINTERPRET = 55,           /* "reinterpret"  */
  YYSYMBOL_DAS_MODULE = 56,                /* "module"  */
  YYSYMBOL_DAS_PUBLIC = 57,                /* "public"  */
  YYSYMBOL_DAS_LABEL = 58,                 /* "label"  */
  YYSYMBOL_DAS_GOTO = 59,                  /* "goto"  */
  YYSYMBOL_DAS_IMPLICIT = 60,              /* "implicit"  */
  YYSYMBOL_DAS_EXPLICIT = 61,              /* "explicit"  */
  YYSYMBOL_DAS_SHARED = 62,                /* "shared"  */
  YYSYMBOL_DAS_PRIVATE = 63,               /* "private"  */
  YYSYMBOL_DAS_SMART_PTR = 64,             /* "smart_ptr"  */
  YYSYMBOL_DAS_UNSAFE = 65,                /* "unsafe"  */
  YYSYMBOL_DAS_INSCOPE = 66,               /* "inscope"  */
  YYSYMBOL_DAS_STATIC = 67,                /* "static"  */
  YYSYMBOL_DAS_FIXED_ARRAY = 68,           /* "fixed_array"  */
  YYSYMBOL_DAS_DEFAULT = 69,               /* "default"  */
  YYSYMBOL_DAS_UNINITIALIZED = 70,         /* "uninitialized"  */
  YYSYMBOL_DAS_TBOOL = 71,                 /* "bool"  */
  YYSYMBOL_DAS_TVOID = 72,                 /* "void"  */
  YYSYMBOL_DAS_TSTRING = 73,               /* "string"  */
  YYSYMBOL_DAS_TAUTO = 74,                 /* "auto"  */
  YYSYMBOL_DAS_TINT = 75,                  /* "int"  */
  YYSYMBOL_DAS_TINT2 = 76,                 /* "int2"  */
  YYSYMBOL_DAS_TINT3 = 77,                 /* "int3"  */
  YYSYMBOL_DAS_TINT4 = 78,                 /* "int4"  */
  YYSYMBOL_DAS_TUINT = 79,                 /* "uint"  */
  YYSYMBOL_DAS_TBITFIELD = 80,             /* "bitfield"  */
  YYSYMBOL_DAS_TUINT2 = 81,                /* "uint2"  */
  YYSYMBOL_DAS_TUINT3 = 82,                /* "uint3"  */
  YYSYMBOL_DAS_TUINT4 = 83,                /* "uint4"  */
  YYSYMBOL_DAS_TFLOAT = 84,                /* "float"  */
  YYSYMBOL_DAS_TFLOAT2 = 85,               /* "float2"  */
  YYSYMBOL_DAS_TFLOAT3 = 86,               /* "float3"  */
  YYSYMBOL_DAS_TFLOAT4 = 87,               /* "float4"  */
  YYSYMBOL_DAS_TRANGE = 88,                /* "range"  */
  YYSYMBOL_DAS_TURANGE = 89,               /* "urange"  */
  YYSYMBOL_DAS_TRANGE64 = 90,              /* "range64"  */
  YYSYMBOL_DAS_TURANGE64 = 91,             /* "urange64"  */
  YYSYMBOL_DAS_TBLOCK = 92,                /* "block"  */
  YYSYMBOL_DAS_TINT64 = 93,                /* "int64"  */
  YYSYMBOL_DAS_TUINT64 = 94,               /* "uint64"  */
  YYSYMBOL_DAS_TDOUBLE = 95,               /* "double"  */
  YYSYMBOL_DAS_TFUNCTION = 96,             /* "function"  */
  YYSYMBOL_DAS_TLAMBDA = 97,               /* "lambda"  */
  YYSYMBOL_DAS_TINT8 = 98,                 /* "int8"  */
  YYSYMBOL_DAS_TUINT8 = 99,                /* "uint8"  */
  YYSYMBOL_DAS_TINT16 = 100,               /* "int16"  */
  YYSYMBOL_DAS_TUINT16 = 101,              /* "uint16"  */
  YYSYMBOL_DAS_TFLOAT16 = 102,             /* "float16"  */
  YYSYMBOL_DAS_THALF2 = 103,               /* "half2"  */
  YYSYMBOL_DAS_THALF3 = 104,               /* "half3"  */
  YYSYMBOL_DAS_THALF4 = 105,               /* "half4"  */
  YYSYMBOL_DAS_THALF8 = 106,               /* "half8"  */
  YYSYMBOL_DAS_TSHORT2 = 107,              /* "short2"  */
  YYSYMBOL_DAS_TSHORT3 = 108,              /* "short3"  */
  YYSYMBOL_DAS_TSHORT4 = 109,              /* "short4"  */
  YYSYMBOL_DAS_TSHORT8 = 110,              /* "short8"  */
  YYSYMBOL_DAS_TUSHORT2 = 111,             /* "ushort2"  */
  YYSYMBOL_DAS_TUSHORT3 = 112,             /* "ushort3"  */
  YYSYMBOL_DAS_TUSHORT4 = 113,             /* "ushort4"  */
  YYSYMBOL_DAS_TUSHORT8 = 114,             /* "ushort8"  */
  YYSYMBOL_DAS_TBYTE2 = 115,               /* "byte2"  */
  YYSYMBOL_DAS_TBYTE3 = 116,               /* "byte3"  */
  YYSYMBOL_DAS_TBYTE4 = 117,               /* "byte4"  */
  YYSYMBOL_DAS_TBYTE8 = 118,               /* "byte8"  */
  YYSYMBOL_DAS_TBYTE16 = 119,              /* "byte16"  */
  YYSYMBOL_DAS_TUBYTE2 = 120,              /* "ubyte2"  */
  YYSYMBOL_DAS_TUBYTE3 = 121,              /* "ubyte3"  */
  YYSYMBOL_DAS_TUBYTE4 = 122,              /* "ubyte4"  */
  YYSYMBOL_DAS_TUBYTE8 = 123,              /* "ubyte8"  */
  YYSYMBOL_DAS_TUBYTE16 = 124,             /* "ubyte16"  */
  YYSYMBOL_DAS_TTUPLE = 125,               /* "tuple"  */
  YYSYMBOL_DAS_TVARIANT = 126,             /* "variant"  */
  YYSYMBOL_DAS_GENERATOR = 127,            /* "generator"  */
  YYSYMBOL_DAS_YIELD = 128,                /* "yield"  */
  YYSYMBOL_DAS_SEALED = 129,               /* "sealed"  */
  YYSYMBOL_DAS_TEMPLATE = 130,             /* "template"  */
  YYSYMBOL_ADDEQU = 131,                   /* "+="  */
  YYSYMBOL_SUBEQU = 132,                   /* "-="  */
  YYSYMBOL_DIVEQU = 133,                   /* "/="  */
  YYSYMBOL_MULEQU = 134,                   /* "*="  */
  YYSYMBOL_MODEQU = 135,                   /* "%="  */
  YYSYMBOL_ANDEQU = 136,                   /* "&="  */
  YYSYMBOL_OREQU = 137,                    /* "|="  */
  YYSYMBOL_XOREQU = 138,                   /* "^="  */
  YYSYMBOL_SHL = 139,                      /* "<<"  */
  YYSYMBOL_SHR = 140,                      /* ">>"  */
  YYSYMBOL_ADDADD = 141,                   /* "++"  */
  YYSYMBOL_SUBSUB = 142,                   /* "--"  */
  YYSYMBOL_LEEQU = 143,                    /* "<="  */
  YYSYMBOL_SHLEQU = 144,                   /* "<<="  */
  YYSYMBOL_SHREQU = 145,                   /* ">>="  */
  YYSYMBOL_GREQU = 146,                    /* ">="  */
  YYSYMBOL_EQUEQU = 147,                   /* "=="  */
  YYSYMBOL_NOTEQU = 148,                   /* "!="  */
  YYSYMBOL_RARROW = 149,                   /* "->"  */
  YYSYMBOL_LARROW = 150,                   /* "<-"  */
  YYSYMBOL_QQ = 151,                       /* "??"  */
  YYSYMBOL_QDOT = 152,                     /* "?."  */
  YYSYMBOL_QBRA = 153,                     /* "?["  */
  YYSYMBOL_NOTDOT = 154,                   /* "!."  */
  YYSYMBOL_NOTQDOT = 155,                  /* "!?."  */
  YYSYMBOL_NOTBRA = 156,                   /* "!["  */
  YYSYMBOL_NOTQBRA = 157,                  /* "!?["  */
  YYSYMBOL_NOTQQ = 158,                    /* "!??"  */
  YYSYMBOL_NOTEQUEQU = 159,                /* "!=="  */
  YYSYMBOL_NOTLARROW = 160,                /* "!<-"  */
  YYSYMBOL_NOTCLONEEQU = 161,              /* "!:="  */
  YYSYMBOL_NOTIS = 162,                    /* "!is"  */
  YYSYMBOL_NOTAS = 163,                    /* "!as"  */
  YYSYMBOL_NOTQAS = 164,                   /* "!?as"  */
  YYSYMBOL_LPIPE = 165,                    /* "<|"  */
  YYSYMBOL_RPIPE = 166,                    /* "|>"  */
  YYSYMBOL_CLONEEQU = 167,                 /* ":="  */
  YYSYMBOL_ROTL = 168,                     /* "<<<"  */
  YYSYMBOL_ROTR = 169,                     /* ">>>"  */
  YYSYMBOL_ROTLEQU = 170,                  /* "<<<="  */
  YYSYMBOL_ROTREQU = 171,                  /* ">>>="  */
  YYSYMBOL_MAPTO = 172,                    /* "=>"  */
  YYSYMBOL_DOUBLE_AT = 173,                /* "@@"  */
  YYSYMBOL_AT_FIELD = 174,                 /* "@field"  */
  YYSYMBOL_COLCOL = 175,                   /* "::"  */
  YYSYMBOL_ANDAND = 176,                   /* "&&"  */
  YYSYMBOL_OROR = 177,                     /* "||"  */
  YYSYMBOL_XORXOR = 178,                   /* "^^"  */
  YYSYMBOL_ANDANDEQU = 179,                /* "&&="  */
  YYSYMBOL_OROREQU = 180,                  /* "||="  */
  YYSYMBOL_XORXOREQU = 181,                /* "^^="  */
  YYSYMBOL_DOTDOT = 182,                   /* ".."  */
  YYSYMBOL_MTAG_E = 183,                   /* "$$"  */
  YYSYMBOL_MTAG_I = 184,                   /* "$i"  */
  YYSYMBOL_MTAG_V = 185,                   /* "$v"  */
  YYSYMBOL_MTAG_B = 186,                   /* "$b"  */
  YYSYMBOL_MTAG_A = 187,                   /* "$a"  */
  YYSYMBOL_MTAG_T = 188,                   /* "$t"  */
  YYSYMBOL_MTAG_C = 189,                   /* "$c"  */
  YYSYMBOL_MTAG_F = 190,                   /* "$f"  */
  YYSYMBOL_MTAG_DOTDOTDOT = 191,           /* "..."  */
  YYSYMBOL_INTEGER = 192,                  /* "integer constant"  */
  YYSYMBOL_LONG_INTEGER = 193,             /* "long integer constant"  */
  YYSYMBOL_LONG_INTEGER_MIN = 194,         /* "int64 minimum magnitude (requires minus)"  */
  YYSYMBOL_UNSIGNED_INTEGER = 195,         /* "unsigned integer constant"  */
  YYSYMBOL_UNSIGNED_LONG_INTEGER = 196,    /* "unsigned long integer constant"  */
  YYSYMBOL_UNSIGNED_INT8 = 197,            /* "unsigned int8 constant"  */
  YYSYMBOL_DAS_FLOAT = 198,                /* "floating point constant"  */
  YYSYMBOL_DAS_FLOAT16_CONST = 199,        /* "float16 constant"  */
  YYSYMBOL_DOUBLE = 200,                   /* "double constant"  */
  YYSYMBOL_NAME = 201,                     /* "name"  */
  YYSYMBOL_DAS_EMIT_COMMA = 202,           /* "new line, comma"  */
  YYSYMBOL_DAS_EMIT_SEMICOLON = 203,       /* "new line, semicolon"  */
  YYSYMBOL_BEGIN_STRING = 204,             /* "start of the string"  */
  YYSYMBOL_STRING_CHARACTER = 205,         /* STRING_CHARACTER  */
  YYSYMBOL_STRING_CHARACTER_ESC = 206,     /* STRING_CHARACTER_ESC  */
  YYSYMBOL_END_STRING = 207,               /* "end of the string"  */
  YYSYMBOL_BEGIN_STRING_EXPR = 208,        /* "{"  */
  YYSYMBOL_END_STRING_EXPR = 209,          /* "}"  */
  YYSYMBOL_END_OF_READ = 210,              /* "end of failed eader macro"  */
  YYSYMBOL_211_ = 211,                     /* ','  */
  YYSYMBOL_212_ = 212,                     /* '='  */
  YYSYMBOL_213_ = 213,                     /* '?'  */
  YYSYMBOL_214_ = 214,                     /* ':'  */
  YYSYMBOL_215_ = 215,                     /* '|'  */
  YYSYMBOL_216_ = 216,                     /* '^'  */
  YYSYMBOL_217_ = 217,                     /* '&'  */
  YYSYMBOL_218_ = 218,                     /* '<'  */
  YYSYMBOL_219_ = 219,                     /* '>'  */
  YYSYMBOL_220_ = 220,                     /* '-'  */
  YYSYMBOL_221_ = 221,                     /* '+'  */
  YYSYMBOL_222_ = 222,                     /* '*'  */
  YYSYMBOL_223_ = 223,                     /* '/'  */
  YYSYMBOL_224_ = 224,                     /* '%'  */
  YYSYMBOL_UNARY_MINUS = 225,              /* UNARY_MINUS  */
  YYSYMBOL_UNARY_PLUS = 226,               /* UNARY_PLUS  */
  YYSYMBOL_227_ = 227,                     /* '~'  */
  YYSYMBOL_228_ = 228,                     /* '!'  */
  YYSYMBOL_PRE_INC = 229,                  /* PRE_INC  */
  YYSYMBOL_PRE_DEC = 230,                  /* PRE_DEC  */
  YYSYMBOL_LLPIPE = 231,                   /* LLPIPE  */
  YYSYMBOL_POST_INC = 232,                 /* POST_INC  */
  YYSYMBOL_POST_DEC = 233,                 /* POST_DEC  */
  YYSYMBOL_DEREF = 234,                    /* DEREF  */
  YYSYMBOL_235_ = 235,                     /* '.'  */
  YYSYMBOL_236_ = 236,                     /* '['  */
  YYSYMBOL_237_ = 237,                     /* ']'  */
  YYSYMBOL_238_ = 238,                     /* '('  */
  YYSYMBOL_239_ = 239,                     /* ')'  */
  YYSYMBOL_240_ = 240,                     /* '$'  */
  YYSYMBOL_241_ = 241,                     /* '@'  */
  YYSYMBOL_242_ = 242,                     /* ';'  */
  YYSYMBOL_243_ = 243,                     /* '{'  */
  YYSYMBOL_244_ = 244,                     /* '}'  */
  YYSYMBOL_245_ = 245,                     /* '#'  */
  YYSYMBOL_YYACCEPT = 246,                 /* $accept  */
  YYSYMBOL_program = 247,                  /* program  */
  YYSYMBOL_COMMA = 248,                    /* COMMA  */
  YYSYMBOL_SEMICOLON = 249,                /* SEMICOLON  */
  YYSYMBOL_top_level_reader_macro = 250,   /* top_level_reader_macro  */
  YYSYMBOL_optional_public_or_private_module = 251, /* optional_public_or_private_module  */
  YYSYMBOL_module_name = 252,              /* module_name  */
  YYSYMBOL_optional_not_required = 253,    /* optional_not_required  */
  YYSYMBOL_module_declaration = 254,       /* module_declaration  */
  YYSYMBOL_character_sequence = 255,       /* character_sequence  */
  YYSYMBOL_string_constant = 256,          /* string_constant  */
  YYSYMBOL_format_string = 257,            /* format_string  */
  YYSYMBOL_optional_format_string = 258,   /* optional_format_string  */
  YYSYMBOL_259_1 = 259,                    /* $@1  */
  YYSYMBOL_string_builder_body = 260,      /* string_builder_body  */
  YYSYMBOL_string_builder = 261,           /* string_builder  */
  YYSYMBOL_reader_character_sequence = 262, /* reader_character_sequence  */
  YYSYMBOL_expr_reader = 263,              /* expr_reader  */
  YYSYMBOL_264_2 = 264,                    /* $@2  */
  YYSYMBOL_options_declaration = 265,      /* options_declaration  */
  YYSYMBOL_require_declaration = 266,      /* require_declaration  */
  YYSYMBOL_require_module_name = 267,      /* require_module_name  */
  YYSYMBOL_optional_require_guard = 268,   /* optional_require_guard  */
  YYSYMBOL_require_module = 269,           /* require_module  */
  YYSYMBOL_is_public_module = 270,         /* is_public_module  */
  YYSYMBOL_expect_declaration = 271,       /* expect_declaration  */
  YYSYMBOL_expect_list = 272,              /* expect_list  */
  YYSYMBOL_expect_error = 273,             /* expect_error  */
  YYSYMBOL_expression_label = 274,         /* expression_label  */
  YYSYMBOL_expression_goto = 275,          /* expression_goto  */
  YYSYMBOL_elif_or_static_elif = 276,      /* elif_or_static_elif  */
  YYSYMBOL_emit_semis = 277,               /* emit_semis  */
  YYSYMBOL_optional_emit_semis = 278,      /* optional_emit_semis  */
  YYSYMBOL_expression_else = 279,          /* expression_else  */
  YYSYMBOL_280_3 = 280,                    /* $@3  */
  YYSYMBOL_281_4 = 281,                    /* $@4  */
  YYSYMBOL_if_or_static_if = 282,          /* if_or_static_if  */
  YYSYMBOL_expression_else_one_liner = 283, /* expression_else_one_liner  */
  YYSYMBOL_expression_if_one_liner = 284,  /* expression_if_one_liner  */
  YYSYMBOL_semis = 285,                    /* semis  */
  YYSYMBOL_optional_semis = 286,           /* optional_semis  */
  YYSYMBOL_expression_if_block = 287,      /* expression_if_block  */
  YYSYMBOL_288_5 = 288,                    /* $@5  */
  YYSYMBOL_289_6 = 289,                    /* $@6  */
  YYSYMBOL_290_7 = 290,                    /* $@7  */
  YYSYMBOL_expression_else_block = 291,    /* expression_else_block  */
  YYSYMBOL_292_8 = 292,                    /* $@8  */
  YYSYMBOL_293_9 = 293,                    /* $@9  */
  YYSYMBOL_294_10 = 294,                   /* $@10  */
  YYSYMBOL_expression_if_then_else = 295,  /* expression_if_then_else  */
  YYSYMBOL_296_11 = 296,                   /* $@11  */
  YYSYMBOL_297_12 = 297,                   /* $@12  */
  YYSYMBOL_expression_if_then_else_oneliner = 298, /* expression_if_then_else_oneliner  */
  YYSYMBOL_for_variable_name_with_pos_list = 299, /* for_variable_name_with_pos_list  */
  YYSYMBOL_expression_for_loop = 300,      /* expression_for_loop  */
  YYSYMBOL_301_13 = 301,                   /* $@13  */
  YYSYMBOL_expression_unsafe = 302,        /* expression_unsafe  */
  YYSYMBOL_expression_while_loop = 303,    /* expression_while_loop  */
  YYSYMBOL_304_14 = 304,                   /* $@14  */
  YYSYMBOL_with_keyword_on = 305,          /* with_keyword_on  */
  YYSYMBOL_expression_with = 306,          /* expression_with  */
  YYSYMBOL_expression_with_alias = 307,    /* expression_with_alias  */
  YYSYMBOL_annotation_argument_value = 308, /* annotation_argument_value  */
  YYSYMBOL_annotation_argument_value_list = 309, /* annotation_argument_value_list  */
  YYSYMBOL_annotation_argument_name = 310, /* annotation_argument_name  */
  YYSYMBOL_annotation_argument = 311,      /* annotation_argument  */
  YYSYMBOL_annotation_argument_list = 312, /* annotation_argument_list  */
  YYSYMBOL_metadata_argument_list = 313,   /* metadata_argument_list  */
  YYSYMBOL_optional_for_annotations = 314, /* optional_for_annotations  */
  YYSYMBOL_annotation_declaration_name = 315, /* annotation_declaration_name  */
  YYSYMBOL_annotation_declaration_basic = 316, /* annotation_declaration_basic  */
  YYSYMBOL_annotation_declaration = 317,   /* annotation_declaration  */
  YYSYMBOL_annotation_list = 318,          /* annotation_list  */
  YYSYMBOL_optional_annotation_list = 319, /* optional_annotation_list  */
  YYSYMBOL_optional_annotation_list_with_emit_semis = 320, /* optional_annotation_list_with_emit_semis  */
  YYSYMBOL_optional_function_argument_list = 321, /* optional_function_argument_list  */
  YYSYMBOL_optional_function_type = 322,   /* optional_function_type  */
  YYSYMBOL_function_name = 323,            /* function_name  */
  YYSYMBOL_das_type_name = 324,            /* das_type_name  */
  YYSYMBOL_optional_template = 325,        /* optional_template  */
  YYSYMBOL_def_or_function = 326,          /* def_or_function  */
  YYSYMBOL_global_function_declaration = 327, /* global_function_declaration  */
  YYSYMBOL_optional_public_or_private_function = 328, /* optional_public_or_private_function  */
  YYSYMBOL_function_declaration_header = 329, /* function_declaration_header  */
  YYSYMBOL_function_declaration = 330,     /* function_declaration  */
  YYSYMBOL_331_15 = 331,                   /* $@15  */
  YYSYMBOL_expression_block_finally = 332, /* expression_block_finally  */
  YYSYMBOL_333_16 = 333,                   /* $@16  */
  YYSYMBOL_334_17 = 334,                   /* $@17  */
  YYSYMBOL_expression_block = 335,         /* expression_block  */
  YYSYMBOL_336_18 = 336,                   /* $@18  */
  YYSYMBOL_337_19 = 337,                   /* $@19  */
  YYSYMBOL_expr_call_pipe_no_bracket = 338, /* expr_call_pipe_no_bracket  */
  YYSYMBOL_data_block = 339,               /* data_block  */
  YYSYMBOL_340_20 = 340,                   /* $@20  */
  YYSYMBOL_341_21 = 341,                   /* $@21  */
  YYSYMBOL_data_element_name = 342,        /* data_element_name  */
  YYSYMBOL_data_element = 343,             /* data_element  */
  YYSYMBOL_344_22 = 344,                   /* $@22  */
  YYSYMBOL_345_23 = 345,                   /* $@23  */
  YYSYMBOL_expression_any = 346,           /* expression_any  */
  YYSYMBOL_347_24 = 347,                   /* $@24  */
  YYSYMBOL_348_25 = 348,                   /* $@25  */
  YYSYMBOL_expressions = 349,              /* expressions  */
  YYSYMBOL_optional_expr_list = 350,       /* optional_expr_list  */
  YYSYMBOL_optional_expr_map_tuple_list = 351, /* optional_expr_map_tuple_list  */
  YYSYMBOL_type_declaration_no_options_list = 352, /* type_declaration_no_options_list  */
  YYSYMBOL_name_in_namespace = 353,        /* name_in_namespace  */
  YYSYMBOL_expression_delete = 354,        /* expression_delete  */
  YYSYMBOL_new_type_declaration = 355,     /* new_type_declaration  */
  YYSYMBOL_356_26 = 356,                   /* $@26  */
  YYSYMBOL_357_27 = 357,                   /* $@27  */
  YYSYMBOL_expr_new = 358,                 /* expr_new  */
  YYSYMBOL_expression_break = 359,         /* expression_break  */
  YYSYMBOL_expression_continue = 360,      /* expression_continue  */
  YYSYMBOL_expression_return = 361,        /* expression_return  */
  YYSYMBOL_expression_yield = 362,         /* expression_yield  */
  YYSYMBOL_expression_try_catch = 363,     /* expression_try_catch  */
  YYSYMBOL_kwd_let_var_or_nothing = 364,   /* kwd_let_var_or_nothing  */
  YYSYMBOL_kwd_let = 365,                  /* kwd_let  */
  YYSYMBOL_optional_in_scope = 366,        /* optional_in_scope  */
  YYSYMBOL_tuple_expansion = 367,          /* tuple_expansion  */
  YYSYMBOL_tuple_expansion_variable_declaration = 368, /* tuple_expansion_variable_declaration  */
  YYSYMBOL_expression_let = 369,           /* expression_let  */
  YYSYMBOL_expr_cast = 370,                /* expr_cast  */
  YYSYMBOL_371_28 = 371,                   /* $@28  */
  YYSYMBOL_372_29 = 372,                   /* $@29  */
  YYSYMBOL_373_30 = 373,                   /* $@30  */
  YYSYMBOL_374_31 = 374,                   /* $@31  */
  YYSYMBOL_375_32 = 375,                   /* $@32  */
  YYSYMBOL_376_33 = 376,                   /* $@33  */
  YYSYMBOL_expr_type_decl = 377,           /* expr_type_decl  */
  YYSYMBOL_378_34 = 378,                   /* $@34  */
  YYSYMBOL_379_35 = 379,                   /* $@35  */
  YYSYMBOL_expr_type_info = 380,           /* expr_type_info  */
  YYSYMBOL_expr_list = 381,                /* expr_list  */
  YYSYMBOL_block_or_simple_block = 382,    /* block_or_simple_block  */
  YYSYMBOL_block_or_lambda = 383,          /* block_or_lambda  */
  YYSYMBOL_capture_entry = 384,            /* capture_entry  */
  YYSYMBOL_capture_list = 385,             /* capture_list  */
  YYSYMBOL_optional_capture_list = 386,    /* optional_capture_list  */
  YYSYMBOL_expr_full_block = 387,          /* expr_full_block  */
  YYSYMBOL_expr_full_block_assumed_piped = 388, /* expr_full_block_assumed_piped  */
  YYSYMBOL_expr_numeric_const = 389,       /* expr_numeric_const  */
  YYSYMBOL_expr_assign_no_bracket = 390,   /* expr_assign_no_bracket  */
  YYSYMBOL_expr_named_call = 391,          /* expr_named_call  */
  YYSYMBOL_expr_method_call_no_bracket = 392, /* expr_method_call_no_bracket  */
  YYSYMBOL_func_addr_name = 393,           /* func_addr_name  */
  YYSYMBOL_func_addr_expr = 394,           /* func_addr_expr  */
  YYSYMBOL_395_36 = 395,                   /* $@36  */
  YYSYMBOL_396_37 = 396,                   /* $@37  */
  YYSYMBOL_397_38 = 397,                   /* $@38  */
  YYSYMBOL_398_39 = 398,                   /* $@39  */
  YYSYMBOL_expr_field_no_bracket = 399,    /* expr_field_no_bracket  */
  YYSYMBOL_400_40 = 400,                   /* $@40  */
  YYSYMBOL_401_41 = 401,                   /* $@41  */
  YYSYMBOL_expr_call = 402,                /* expr_call  */
  YYSYMBOL_expr = 403,                     /* expr  */
  YYSYMBOL_expr_no_bracket = 404,          /* expr_no_bracket  */
  YYSYMBOL_405_42 = 405,                   /* $@42  */
  YYSYMBOL_406_43 = 406,                   /* $@43  */
  YYSYMBOL_407_44 = 407,                   /* $@44  */
  YYSYMBOL_408_45 = 408,                   /* $@45  */
  YYSYMBOL_409_46 = 409,                   /* $@46  */
  YYSYMBOL_410_47 = 410,                   /* $@47  */
  YYSYMBOL_411_48 = 411,                   /* $@48  */
  YYSYMBOL_412_49 = 412,                   /* $@49  */
  YYSYMBOL_413_50 = 413,                   /* $@50  */
  YYSYMBOL_414_51 = 414,                   /* $@51  */
  YYSYMBOL_415_52 = 415,                   /* $@52  */
  YYSYMBOL_416_53 = 416,                   /* $@53  */
  YYSYMBOL_417_54 = 417,                   /* $@54  */
  YYSYMBOL_418_55 = 418,                   /* $@55  */
  YYSYMBOL_expr_generator = 419,           /* expr_generator  */
  YYSYMBOL_expr_mtag_no_bracket = 420,     /* expr_mtag_no_bracket  */
  YYSYMBOL_optional_field_annotation = 421, /* optional_field_annotation  */
  YYSYMBOL_optional_override = 422,        /* optional_override  */
  YYSYMBOL_optional_constant = 423,        /* optional_constant  */
  YYSYMBOL_optional_public_or_private_member_variable = 424, /* optional_public_or_private_member_variable  */
  YYSYMBOL_optional_static_member_variable = 425, /* optional_static_member_variable  */
  YYSYMBOL_structure_variable_declaration = 426, /* structure_variable_declaration  */
  YYSYMBOL_struct_variable_declaration_list = 427, /* struct_variable_declaration_list  */
  YYSYMBOL_428_56 = 428,                   /* $@56  */
  YYSYMBOL_429_57 = 429,                   /* $@57  */
  YYSYMBOL_430_58 = 430,                   /* $@58  */
  YYSYMBOL_function_argument_declaration_no_type = 431, /* function_argument_declaration_no_type  */
  YYSYMBOL_function_argument_declaration_type = 432, /* function_argument_declaration_type  */
  YYSYMBOL_function_argument_list = 433,   /* function_argument_list  */
  YYSYMBOL_tuple_type = 434,               /* tuple_type  */
  YYSYMBOL_tuple_type_list = 435,          /* tuple_type_list  */
  YYSYMBOL_tuple_alias_type_list = 436,    /* tuple_alias_type_list  */
  YYSYMBOL_variant_type = 437,             /* variant_type  */
  YYSYMBOL_variant_type_list = 438,        /* variant_type_list  */
  YYSYMBOL_variant_alias_type_list = 439,  /* variant_alias_type_list  */
  YYSYMBOL_copy_or_move = 440,             /* copy_or_move  */
  YYSYMBOL_variable_declaration_no_type = 441, /* variable_declaration_no_type  */
  YYSYMBOL_variable_declaration_type = 442, /* variable_declaration_type  */
  YYSYMBOL_variable_declaration = 443,     /* variable_declaration  */
  YYSYMBOL_copy_or_move_or_clone = 444,    /* copy_or_move_or_clone  */
  YYSYMBOL_optional_ref = 445,             /* optional_ref  */
  YYSYMBOL_let_variable_name_with_pos_list = 446, /* let_variable_name_with_pos_list  */
  YYSYMBOL_global_let_variable_name_with_pos_list = 447, /* global_let_variable_name_with_pos_list  */
  YYSYMBOL_variable_declaration_list = 448, /* variable_declaration_list  */
  YYSYMBOL_let_variable_declaration = 449, /* let_variable_declaration  */
  YYSYMBOL_global_let_variable_declaration = 450, /* global_let_variable_declaration  */
  YYSYMBOL_optional_shared = 451,          /* optional_shared  */
  YYSYMBOL_optional_public_or_private_variable = 452, /* optional_public_or_private_variable  */
  YYSYMBOL_global_variable_declaration_list = 453, /* global_variable_declaration_list  */
  YYSYMBOL_454_59 = 454,                   /* $@59  */
  YYSYMBOL_global_let = 455,               /* global_let  */
  YYSYMBOL_456_60 = 456,                   /* $@60  */
  YYSYMBOL_enum_expression = 457,          /* enum_expression  */
  YYSYMBOL_commas = 458,                   /* commas  */
  YYSYMBOL_enum_list = 459,                /* enum_list  */
  YYSYMBOL_optional_public_or_private_alias = 460, /* optional_public_or_private_alias  */
  YYSYMBOL_single_alias = 461,             /* single_alias  */
  YYSYMBOL_462_61 = 462,                   /* $@61  */
  YYSYMBOL_alias_declaration = 463,        /* alias_declaration  */
  YYSYMBOL_distinct_alias = 464,           /* distinct_alias  */
  YYSYMBOL_465_62 = 465,                   /* $@62  */
  YYSYMBOL_optional_public_or_private_enum = 466, /* optional_public_or_private_enum  */
  YYSYMBOL_enum_name = 467,                /* enum_name  */
  YYSYMBOL_optional_enum_basic_type_declaration = 468, /* optional_enum_basic_type_declaration  */
  YYSYMBOL_optional_commas = 469,          /* optional_commas  */
  YYSYMBOL_emit_commas = 470,              /* emit_commas  */
  YYSYMBOL_optional_emit_commas = 471,     /* optional_emit_commas  */
  YYSYMBOL_enum_declaration = 472,         /* enum_declaration  */
  YYSYMBOL_473_63 = 473,                   /* $@63  */
  YYSYMBOL_474_64 = 474,                   /* $@64  */
  YYSYMBOL_475_65 = 475,                   /* $@65  */
  YYSYMBOL_optional_structure_parent = 476, /* optional_structure_parent  */
  YYSYMBOL_optional_sealed = 477,          /* optional_sealed  */
  YYSYMBOL_structure_name = 478,           /* structure_name  */
  YYSYMBOL_class_or_struct = 479,          /* class_or_struct  */
  YYSYMBOL_optional_public_or_private_structure = 480, /* optional_public_or_private_structure  */
  YYSYMBOL_optional_struct_variable_declaration_list = 481, /* optional_struct_variable_declaration_list  */
  YYSYMBOL_structure_declaration = 482,    /* structure_declaration  */
  YYSYMBOL_483_66 = 483,                   /* $@66  */
  YYSYMBOL_484_67 = 484,                   /* $@67  */
  YYSYMBOL_485_68 = 485,                   /* $@68  */
  YYSYMBOL_variable_name_with_pos_list = 486, /* variable_name_with_pos_list  */
  YYSYMBOL_basic_type_declaration = 487,   /* basic_type_declaration  */
  YYSYMBOL_enum_basic_type_declaration = 488, /* enum_basic_type_declaration  */
  YYSYMBOL_structure_type_declaration = 489, /* structure_type_declaration  */
  YYSYMBOL_auto_type_declaration = 490,    /* auto_type_declaration  */
  YYSYMBOL_bitfield_bits = 491,            /* bitfield_bits  */
  YYSYMBOL_bitfield_alias_bits = 492,      /* bitfield_alias_bits  */
  YYSYMBOL_bitfield_basic_type_declaration = 493, /* bitfield_basic_type_declaration  */
  YYSYMBOL_bitfield_type_declaration = 494, /* bitfield_type_declaration  */
  YYSYMBOL_495_69 = 495,                   /* $@69  */
  YYSYMBOL_496_70 = 496,                   /* $@70  */
  YYSYMBOL_c_or_s = 497,                   /* c_or_s  */
  YYSYMBOL_table_type_pair = 498,          /* table_type_pair  */
  YYSYMBOL_dim_list = 499,                 /* dim_list  */
  YYSYMBOL_type_declaration_no_options = 500, /* type_declaration_no_options  */
  YYSYMBOL_optional_expr_list_in_braces = 501, /* optional_expr_list_in_braces  */
  YYSYMBOL_type_declaration_no_options_no_dim = 502, /* type_declaration_no_options_no_dim  */
  YYSYMBOL_503_71 = 503,                   /* $@71  */
  YYSYMBOL_504_72 = 504,                   /* $@72  */
  YYSYMBOL_505_73 = 505,                   /* $@73  */
  YYSYMBOL_506_74 = 506,                   /* $@74  */
  YYSYMBOL_507_75 = 507,                   /* $@75  */
  YYSYMBOL_508_76 = 508,                   /* $@76  */
  YYSYMBOL_509_77 = 509,                   /* $@77  */
  YYSYMBOL_510_78 = 510,                   /* $@78  */
  YYSYMBOL_511_79 = 511,                   /* $@79  */
  YYSYMBOL_512_80 = 512,                   /* $@80  */
  YYSYMBOL_513_81 = 513,                   /* $@81  */
  YYSYMBOL_514_82 = 514,                   /* $@82  */
  YYSYMBOL_515_83 = 515,                   /* $@83  */
  YYSYMBOL_516_84 = 516,                   /* $@84  */
  YYSYMBOL_517_85 = 517,                   /* $@85  */
  YYSYMBOL_518_86 = 518,                   /* $@86  */
  YYSYMBOL_519_87 = 519,                   /* $@87  */
  YYSYMBOL_520_88 = 520,                   /* $@88  */
  YYSYMBOL_521_89 = 521,                   /* $@89  */
  YYSYMBOL_522_90 = 522,                   /* $@90  */
  YYSYMBOL_523_91 = 523,                   /* $@91  */
  YYSYMBOL_524_92 = 524,                   /* $@92  */
  YYSYMBOL_525_93 = 525,                   /* $@93  */
  YYSYMBOL_526_94 = 526,                   /* $@94  */
  YYSYMBOL_527_95 = 527,                   /* $@95  */
  YYSYMBOL_528_96 = 528,                   /* $@96  */
  YYSYMBOL_529_97 = 529,                   /* $@97  */
  YYSYMBOL_530_98 = 530,                   /* $@98  */
  YYSYMBOL_531_99 = 531,                   /* $@99  */
  YYSYMBOL_532_100 = 532,                  /* $@100  */
  YYSYMBOL_type_declaration = 533,         /* type_declaration  */
  YYSYMBOL_tuple_alias_declaration = 534,  /* tuple_alias_declaration  */
  YYSYMBOL_535_101 = 535,                  /* $@101  */
  YYSYMBOL_536_102 = 536,                  /* $@102  */
  YYSYMBOL_537_103 = 537,                  /* $@103  */
  YYSYMBOL_538_104 = 538,                  /* $@104  */
  YYSYMBOL_variant_alias_declaration = 539, /* variant_alias_declaration  */
  YYSYMBOL_540_105 = 540,                  /* $@105  */
  YYSYMBOL_541_106 = 541,                  /* $@106  */
  YYSYMBOL_542_107 = 542,                  /* $@107  */
  YYSYMBOL_543_108 = 543,                  /* $@108  */
  YYSYMBOL_bitfield_alias_declaration = 544, /* bitfield_alias_declaration  */
  YYSYMBOL_545_109 = 545,                  /* $@109  */
  YYSYMBOL_546_110 = 546,                  /* $@110  */
  YYSYMBOL_547_111 = 547,                  /* $@111  */
  YYSYMBOL_548_112 = 548,                  /* $@112  */
  YYSYMBOL_make_decl = 549,                /* make_decl  */
  YYSYMBOL_make_decl_no_bracket = 550,     /* make_decl_no_bracket  */
  YYSYMBOL_make_struct_fields = 551,       /* make_struct_fields  */
  YYSYMBOL_make_variant_dim = 552,         /* make_variant_dim  */
  YYSYMBOL_make_struct_single = 553,       /* make_struct_single  */
  YYSYMBOL_make_struct_dim_list = 554,     /* make_struct_dim_list  */
  YYSYMBOL_make_struct_dim_decl = 555,     /* make_struct_dim_decl  */
  YYSYMBOL_optional_make_struct_dim_decl = 556, /* optional_make_struct_dim_decl  */
  YYSYMBOL_use_initializer = 557,          /* use_initializer  */
  YYSYMBOL_make_struct_decl = 558,         /* make_struct_decl  */
  YYSYMBOL_559_113 = 559,                  /* $@113  */
  YYSYMBOL_560_114 = 560,                  /* $@114  */
  YYSYMBOL_561_115 = 561,                  /* $@115  */
  YYSYMBOL_562_116 = 562,                  /* $@116  */
  YYSYMBOL_563_117 = 563,                  /* $@117  */
  YYSYMBOL_564_118 = 564,                  /* $@118  */
  YYSYMBOL_565_119 = 565,                  /* $@119  */
  YYSYMBOL_566_120 = 566,                  /* $@120  */
  YYSYMBOL_567_121 = 567,                  /* $@121  */
  YYSYMBOL_568_122 = 568,                  /* $@122  */
  YYSYMBOL_make_tuple_call = 569,          /* make_tuple_call  */
  YYSYMBOL_570_123 = 570,                  /* $@123  */
  YYSYMBOL_571_124 = 571,                  /* $@124  */
  YYSYMBOL_make_dim_decl = 572,            /* make_dim_decl  */
  YYSYMBOL_573_125 = 573,                  /* $@125  */
  YYSYMBOL_574_126 = 574,                  /* $@126  */
  YYSYMBOL_575_127 = 575,                  /* $@127  */
  YYSYMBOL_576_128 = 576,                  /* $@128  */
  YYSYMBOL_577_129 = 577,                  /* $@129  */
  YYSYMBOL_578_130 = 578,                  /* $@130  */
  YYSYMBOL_579_131 = 579,                  /* $@131  */
  YYSYMBOL_580_132 = 580,                  /* $@132  */
  YYSYMBOL_581_133 = 581,                  /* $@133  */
  YYSYMBOL_582_134 = 582,                  /* $@134  */
  YYSYMBOL_expr_map_tuple_list = 583,      /* expr_map_tuple_list  */
  YYSYMBOL_push_table_nesting = 584,       /* push_table_nesting  */
  YYSYMBOL_make_table_decl = 585,          /* make_table_decl  */
  YYSYMBOL_make_table_call = 586,          /* make_table_call  */
  YYSYMBOL_array_comprehension_where = 587, /* array_comprehension_where  */
  YYSYMBOL_optional_comma = 588,           /* optional_comma  */
  YYSYMBOL_table_comprehension = 589,      /* table_comprehension  */
  YYSYMBOL_array_comprehension = 590       /* array_comprehension  */
};
typedef enum yysymbol_kind_t yysymbol_kind_t;




#ifdef short
# undef short
#endif

/* On compilers that do not define __PTRDIFF_MAX__ etc., make sure
   <limits.h> and (if available) <stdint.h> are included
   so that the code can choose integer types of a good width.  */

#ifndef __PTRDIFF_MAX__
# include <limits.h> /* INFRINGES ON USER NAME SPACE */
# if defined __STDC_VERSION__ && 199901 <= __STDC_VERSION__
#  include <stdint.h> /* INFRINGES ON USER NAME SPACE */
#  define YY_STDINT_H
# endif
#endif

/* Narrow types that promote to a signed type and that can represent a
   signed or unsigned integer of at least N bits.  In tables they can
   save space and decrease cache pressure.  Promoting to a signed type
   helps avoid bugs in integer arithmetic.  */

#ifdef __INT_LEAST8_MAX__
typedef __INT_LEAST8_TYPE__ yytype_int8;
#elif defined YY_STDINT_H
typedef int_least8_t yytype_int8;
#else
typedef signed char yytype_int8;
#endif

#ifdef __INT_LEAST16_MAX__
typedef __INT_LEAST16_TYPE__ yytype_int16;
#elif defined YY_STDINT_H
typedef int_least16_t yytype_int16;
#else
typedef short yytype_int16;
#endif

/* Work around bug in HP-UX 11.23, which defines these macros
   incorrectly for preprocessor constants.  This workaround can likely
   be removed in 2023, as HPE has promised support for HP-UX 11.23
   (aka HP-UX 11i v2) only through the end of 2022; see Table 2 of
   <https://h20195.www2.hpe.com/V2/getpdf.aspx/4AA4-7673ENW.pdf>.  */
#ifdef __hpux
# undef UINT_LEAST8_MAX
# undef UINT_LEAST16_MAX
# define UINT_LEAST8_MAX 255
# define UINT_LEAST16_MAX 65535
#endif

#if defined __UINT_LEAST8_MAX__ && __UINT_LEAST8_MAX__ <= __INT_MAX__
typedef __UINT_LEAST8_TYPE__ yytype_uint8;
#elif (!defined __UINT_LEAST8_MAX__ && defined YY_STDINT_H \
       && UINT_LEAST8_MAX <= INT_MAX)
typedef uint_least8_t yytype_uint8;
#elif !defined __UINT_LEAST8_MAX__ && UCHAR_MAX <= INT_MAX
typedef unsigned char yytype_uint8;
#else
typedef short yytype_uint8;
#endif

#if defined __UINT_LEAST16_MAX__ && __UINT_LEAST16_MAX__ <= __INT_MAX__
typedef __UINT_LEAST16_TYPE__ yytype_uint16;
#elif (!defined __UINT_LEAST16_MAX__ && defined YY_STDINT_H \
       && UINT_LEAST16_MAX <= INT_MAX)
typedef uint_least16_t yytype_uint16;
#elif !defined __UINT_LEAST16_MAX__ && USHRT_MAX <= INT_MAX
typedef unsigned short yytype_uint16;
#else
typedef int yytype_uint16;
#endif

#ifndef YYPTRDIFF_T
# if defined __PTRDIFF_TYPE__ && defined __PTRDIFF_MAX__
#  define YYPTRDIFF_T __PTRDIFF_TYPE__
#  define YYPTRDIFF_MAXIMUM __PTRDIFF_MAX__
# elif defined PTRDIFF_MAX
#  ifndef ptrdiff_t
#   include <stddef.h> /* INFRINGES ON USER NAME SPACE */
#  endif
#  define YYPTRDIFF_T ptrdiff_t
#  define YYPTRDIFF_MAXIMUM PTRDIFF_MAX
# else
#  define YYPTRDIFF_T long
#  define YYPTRDIFF_MAXIMUM LONG_MAX
# endif
#endif

#ifndef YYSIZE_T
# ifdef __SIZE_TYPE__
#  define YYSIZE_T __SIZE_TYPE__
# elif defined size_t
#  define YYSIZE_T size_t
# elif defined __STDC_VERSION__ && 199901 <= __STDC_VERSION__
#  include <stddef.h> /* INFRINGES ON USER NAME SPACE */
#  define YYSIZE_T size_t
# else
#  define YYSIZE_T unsigned
# endif
#endif

#define YYSIZE_MAXIMUM                                  \
  YY_CAST (YYPTRDIFF_T,                                 \
           (YYPTRDIFF_MAXIMUM < YY_CAST (YYSIZE_T, -1)  \
            ? YYPTRDIFF_MAXIMUM                         \
            : YY_CAST (YYSIZE_T, -1)))

#define YYSIZEOF(X) YY_CAST (YYPTRDIFF_T, sizeof (X))


/* Stored state numbers (used for stacks). */
typedef yytype_int16 yy_state_t;

/* State numbers in computations.  */
typedef int yy_state_fast_t;

#ifndef YY_
# if defined YYENABLE_NLS && YYENABLE_NLS
#  if ENABLE_NLS
#   include <libintl.h> /* INFRINGES ON USER NAME SPACE */
#   define YY_(Msgid) dgettext ("bison-runtime", Msgid)
#  endif
# endif
# ifndef YY_
#  define YY_(Msgid) Msgid
# endif
#endif


#ifndef YY_ATTRIBUTE_PURE
# if defined __GNUC__ && 2 < __GNUC__ + (96 <= __GNUC_MINOR__)
#  define YY_ATTRIBUTE_PURE __attribute__ ((__pure__))
# else
#  define YY_ATTRIBUTE_PURE
# endif
#endif

#ifndef YY_ATTRIBUTE_UNUSED
# if defined __GNUC__ && 2 < __GNUC__ + (7 <= __GNUC_MINOR__)
#  define YY_ATTRIBUTE_UNUSED __attribute__ ((__unused__))
# else
#  define YY_ATTRIBUTE_UNUSED
# endif
#endif

/* Suppress unused-variable warnings by "using" E.  */
#if ! defined lint || defined __GNUC__
# define YY_USE(E) ((void) (E))
#else
# define YY_USE(E) /* empty */
#endif

/* Suppress an incorrect diagnostic about yylval being uninitialized.  */
#if defined __GNUC__ && ! defined __ICC && 406 <= __GNUC__ * 100 + __GNUC_MINOR__
# if __GNUC__ * 100 + __GNUC_MINOR__ < 407
#  define YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN                           \
    _Pragma ("GCC diagnostic push")                                     \
    _Pragma ("GCC diagnostic ignored \"-Wuninitialized\"")
# else
#  define YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN                           \
    _Pragma ("GCC diagnostic push")                                     \
    _Pragma ("GCC diagnostic ignored \"-Wuninitialized\"")              \
    _Pragma ("GCC diagnostic ignored \"-Wmaybe-uninitialized\"")
# endif
# define YY_IGNORE_MAYBE_UNINITIALIZED_END      \
    _Pragma ("GCC diagnostic pop")
#else
# define YY_INITIAL_VALUE(Value) Value
#endif
#ifndef YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
# define YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
# define YY_IGNORE_MAYBE_UNINITIALIZED_END
#endif
#ifndef YY_INITIAL_VALUE
# define YY_INITIAL_VALUE(Value) /* Nothing. */
#endif

#if defined __cplusplus && defined __GNUC__ && ! defined __ICC && 6 <= __GNUC__
# define YY_IGNORE_USELESS_CAST_BEGIN                          \
    _Pragma ("GCC diagnostic push")                            \
    _Pragma ("GCC diagnostic ignored \"-Wuseless-cast\"")
# define YY_IGNORE_USELESS_CAST_END            \
    _Pragma ("GCC diagnostic pop")
#endif
#ifndef YY_IGNORE_USELESS_CAST_BEGIN
# define YY_IGNORE_USELESS_CAST_BEGIN
# define YY_IGNORE_USELESS_CAST_END
#endif


#define YY_ASSERT(E) ((void) (0 && (E)))

#if 1

/* The parser invokes alloca or malloc; define the necessary symbols.  */

# ifdef YYSTACK_USE_ALLOCA
#  if YYSTACK_USE_ALLOCA
#   ifdef __GNUC__
#    define YYSTACK_ALLOC __builtin_alloca
#   elif defined __BUILTIN_VA_ARG_INCR
#    include <alloca.h> /* INFRINGES ON USER NAME SPACE */
#   elif defined _AIX
#    define YYSTACK_ALLOC __alloca
#   elif defined _MSC_VER
#    include <malloc.h> /* INFRINGES ON USER NAME SPACE */
#    define alloca _alloca
#   else
#    define YYSTACK_ALLOC alloca
#    if ! defined _ALLOCA_H && ! defined EXIT_SUCCESS
#     include <stdlib.h> /* INFRINGES ON USER NAME SPACE */
      /* Use EXIT_SUCCESS as a witness for stdlib.h.  */
#     ifndef EXIT_SUCCESS
#      define EXIT_SUCCESS 0
#     endif
#    endif
#   endif
#  endif
# endif

# ifdef YYSTACK_ALLOC
   /* Pacify GCC's 'empty if-body' warning.  */
#  define YYSTACK_FREE(Ptr) do { /* empty */; } while (0)
#  ifndef YYSTACK_ALLOC_MAXIMUM
    /* The OS might guarantee only one guard page at the bottom of the stack,
       and a page size can be as small as 4096 bytes.  So we cannot safely
       invoke alloca (N) if N exceeds 4096.  Use a slightly smaller number
       to allow for a few compiler-allocated temporary stack slots.  */
#   define YYSTACK_ALLOC_MAXIMUM 4032 /* reasonable circa 2006 */
#  endif
# else
#  define YYSTACK_ALLOC YYMALLOC
#  define YYSTACK_FREE YYFREE
#  ifndef YYSTACK_ALLOC_MAXIMUM
#   define YYSTACK_ALLOC_MAXIMUM YYSIZE_MAXIMUM
#  endif
#  if (defined __cplusplus && ! defined EXIT_SUCCESS \
       && ! ((defined YYMALLOC || defined malloc) \
             && (defined YYFREE || defined free)))
#   include <stdlib.h> /* INFRINGES ON USER NAME SPACE */
#   ifndef EXIT_SUCCESS
#    define EXIT_SUCCESS 0
#   endif
#  endif
#  ifndef YYMALLOC
#   define YYMALLOC malloc
#   if ! defined malloc && ! defined EXIT_SUCCESS
void *malloc (YYSIZE_T); /* INFRINGES ON USER NAME SPACE */
#   endif
#  endif
#  ifndef YYFREE
#   define YYFREE free
#   if ! defined free && ! defined EXIT_SUCCESS
void free (void *); /* INFRINGES ON USER NAME SPACE */
#   endif
#  endif
# endif
#endif /* 1 */

#if (! defined yyoverflow \
     && (! defined __cplusplus \
         || (defined DAS2_YYLTYPE_IS_TRIVIAL && DAS2_YYLTYPE_IS_TRIVIAL \
             && defined DAS2_YYSTYPE_IS_TRIVIAL && DAS2_YYSTYPE_IS_TRIVIAL)))

/* A type that is properly aligned for any stack member.  */
union yyalloc
{
  yy_state_t yyss_alloc;
  YYSTYPE yyvs_alloc;
  YYLTYPE yyls_alloc;
};

/* The size of the maximum gap between one aligned stack and the next.  */
# define YYSTACK_GAP_MAXIMUM (YYSIZEOF (union yyalloc) - 1)

/* The size of an array large to enough to hold all stacks, each with
   N elements.  */
# define YYSTACK_BYTES(N) \
     ((N) * (YYSIZEOF (yy_state_t) + YYSIZEOF (YYSTYPE) \
             + YYSIZEOF (YYLTYPE)) \
      + 2 * YYSTACK_GAP_MAXIMUM)

# define YYCOPY_NEEDED 1

/* Relocate STACK from its old location to the new one.  The
   local variables YYSIZE and YYSTACKSIZE give the old and new number of
   elements in the stack, and YYPTR gives the new location of the
   stack.  Advance YYPTR to a properly aligned location for the next
   stack.  */
# define YYSTACK_RELOCATE(Stack_alloc, Stack)                           \
    do                                                                  \
      {                                                                 \
        YYPTRDIFF_T yynewbytes;                                         \
        YYCOPY (&yyptr->Stack_alloc, Stack, yysize);                    \
        Stack = &yyptr->Stack_alloc;                                    \
        yynewbytes = yystacksize * YYSIZEOF (*Stack) + YYSTACK_GAP_MAXIMUM; \
        yyptr += yynewbytes / YYSIZEOF (*yyptr);                        \
      }                                                                 \
    while (0)

#endif

#if defined YYCOPY_NEEDED && YYCOPY_NEEDED
/* Copy COUNT objects from SRC to DST.  The source and destination do
   not overlap.  */
# ifndef YYCOPY
#  if defined __GNUC__ && 1 < __GNUC__
#   define YYCOPY(Dst, Src, Count) \
      __builtin_memcpy (Dst, Src, YY_CAST (YYSIZE_T, (Count)) * sizeof (*(Src)))
#  else
#   define YYCOPY(Dst, Src, Count)              \
      do                                        \
        {                                       \
          YYPTRDIFF_T yyi;                      \
          for (yyi = 0; yyi < (Count); yyi++)   \
            (Dst)[yyi] = (Src)[yyi];            \
        }                                       \
      while (0)
#  endif
# endif
#endif /* !YYCOPY_NEEDED */

/* YYFINAL -- State number of the termination state.  */
#define YYFINAL  2
/* YYLAST -- Last index in YYTABLE.  */
#define YYLAST   13674

/* YYNTOKENS -- Number of terminals.  */
#define YYNTOKENS  246
/* YYNNTS -- Number of nonterminals.  */
#define YYNNTS  345
/* YYNRULES -- Number of rules.  */
#define YYNRULES  1084
/* YYNSTATES -- Number of states.  */
#define YYNSTATES  1918

/* YYMAXUTOK -- Last valid token kind.  */
#define YYMAXUTOK   473


/* YYTRANSLATE(TOKEN-NUM) -- Symbol number corresponding to TOKEN-NUM
   as returned by yylex, with out-of-bounds checking.  */
#define YYTRANSLATE(YYX)                                \
  (0 <= (YYX) && (YYX) <= YYMAXUTOK                     \
   ? YY_CAST (yysymbol_kind_t, yytranslate[YYX])        \
   : YYSYMBOL_YYUNDEF)

/* YYTRANSLATE[TOKEN-NUM] -- Symbol number corresponding to TOKEN-NUM
   as returned by yylex.  */
static const yytype_uint8 yytranslate[] =
{
       0,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,   228,     2,   245,   240,   224,   217,     2,
     238,   239,   222,   221,   211,   220,   235,   223,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,   214,   242,
     218,   212,   219,   213,   241,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,   236,     2,   237,   216,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,   243,   215,   244,   227,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     1,     2,     3,     4,
       5,     6,     7,     8,     9,    10,    11,    12,    13,    14,
      15,    16,    17,    18,    19,    20,    21,    22,    23,    24,
      25,    26,    27,    28,    29,    30,    31,    32,    33,    34,
      35,    36,    37,    38,    39,    40,    41,    42,    43,    44,
      45,    46,    47,    48,    49,    50,    51,    52,    53,    54,
      55,    56,    57,    58,    59,    60,    61,    62,    63,    64,
      65,    66,    67,    68,    69,    70,    71,    72,    73,    74,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    92,    93,    94,
      95,    96,    97,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,   128,   129,   130,   131,   132,   133,   134,
     135,   136,   137,   138,   139,   140,   141,   142,   143,   144,
     145,   146,   147,   148,   149,   150,   151,   152,   153,   154,
     155,   156,   157,   158,   159,   160,   161,   162,   163,   164,
     165,   166,   167,   168,   169,   170,   171,   172,   173,   174,
     175,   176,   177,   178,   179,   180,   181,   182,   183,   184,
     185,   186,   187,   188,   189,   190,   191,   192,   193,   194,
     195,   196,   197,   198,   199,   200,   201,   202,   203,   204,
     205,   206,   207,   208,   209,   210,   225,   226,   229,   230,
     231,   232,   233,   234
};

#if DAS2_YYDEBUG
/* YYRLINE[YYN] -- Source line where rule number YYN was defined.  */
static const yytype_int16 yyrline[] =
{
       0,   625,   625,   626,   631,   632,   633,   634,   635,   636,
     637,   638,   639,   640,   641,   642,   643,   647,   648,   652,
     653,   657,   663,   664,   665,   669,   670,   674,   675,   679,
     698,   699,   700,   701,   705,   706,   710,   711,   715,   716,
     716,   720,   723,   732,   747,   764,   769,   777,   777,   822,
     840,   844,   847,   851,   855,   859,   863,   869,   878,   879,
     883,   886,   889,   895,   896,   900,   904,   905,   909,   912,
     918,   924,   927,   933,   934,   938,   939,   943,   944,   948,
     949,   949,   953,   953,   962,   963,   967,   968,   974,   975,
     976,   977,   978,   982,   983,   987,   988,   992,   994,   992,
    1006,  1006,  1015,  1017,  1015,  1029,  1029,  1038,  1040,  1038,
    1051,  1058,  1065,  1070,  1079,  1087,  1093,  1097,  1105,  1115,
    1115,  1124,  1132,  1132,  1148,  1154,  1161,  1180,  1184,  1191,
    1192,  1193,  1194,  1195,  1196,  1197,  1198,  1199,  1200,  1201,
    1202,  1203,  1204,  1208,  1213,  1221,  1222,  1223,  1224,  1228,
    1229,  1230,  1231,  1232,  1233,  1234,  1235,  1236,  1237,  1238,
    1239,  1240,  1241,  1242,  1243,  1244,  1250,  1253,  1259,  1262,
    1268,  1271,  1274,  1280,  1281,  1282,  1283,  1287,  1305,  1328,
    1331,  1341,  1356,  1371,  1386,  1389,  1396,  1400,  1407,  1408,
    1412,  1413,  1417,  1418,  1419,  1423,  1427,  1431,  1438,  1442,
    1443,  1444,  1445,  1446,  1447,  1448,  1449,  1450,  1451,  1452,
    1453,  1454,  1455,  1456,  1457,  1458,  1459,  1460,  1461,  1462,
    1463,  1464,  1465,  1466,  1467,  1468,  1469,  1470,  1471,  1472,
    1473,  1474,  1475,  1476,  1477,  1478,  1479,  1480,  1481,  1482,
    1483,  1484,  1485,  1486,  1487,  1488,  1489,  1490,  1491,  1492,
    1493,  1494,  1495,  1496,  1497,  1498,  1499,  1500,  1501,  1502,
    1503,  1504,  1505,  1506,  1507,  1508,  1509,  1510,  1511,  1512,
    1513,  1514,  1515,  1516,  1517,  1518,  1519,  1520,  1521,  1522,
    1523,  1524,  1525,  1526,  1527,  1528,  1529,  1530,  1531,  1535,
    1536,  1537,  1538,  1539,  1540,  1541,  1542,  1543,  1544,  1545,
    1546,  1547,  1548,  1549,  1550,  1551,  1552,  1553,  1554,  1555,
    1556,  1557,  1558,  1559,  1560,  1561,  1562,  1563,  1564,  1565,
    1566,  1567,  1568,  1569,  1570,  1571,  1572,  1573,  1574,  1575,
    1576,  1577,  1578,  1579,  1580,  1581,  1582,  1586,  1587,  1591,
    1592,  1596,  1615,  1616,  1617,  1621,  1627,  1627,  1644,  1647,
    1649,  1647,  1661,  1663,  1661,  1678,  1698,  1718,  1738,  1750,
    1753,  1750,  1762,  1763,  1767,  1770,  1767,  1779,  1780,  1781,
    1782,  1783,  1784,  1785,  1786,  1787,  1788,  1789,  1790,  1791,
    1792,  1793,  1794,  1795,  1796,  1797,  1798,  1799,  1800,  1802,
    1800,  1817,  1822,  1828,  1834,  1835,  1839,  1840,  1844,  1848,
    1855,  1856,  1867,  1871,  1874,  1882,  1882,  1882,  1885,  1891,
    1894,  1898,  1902,  1909,  1916,  1922,  1926,  1930,  1933,  1936,
    1944,  1947,  1955,  1961,  1962,  1963,  1967,  1968,  1972,  1973,
    1977,  1982,  1990,  1997,  2009,  2013,  2016,  2026,  2026,  2026,
    2029,  2029,  2029,  2034,  2034,  2034,  2042,  2042,  2042,  2048,
    2058,  2069,  2084,  2087,  2090,  2093,  2099,  2100,  2108,  2120,
    2121,  2122,  2126,  2127,  2128,  2129,  2130,  2134,  2139,  2147,
    2148,  2152,  2159,  2163,  2170,  2171,  2172,  2173,  2174,  2175,
    2176,  2177,  2178,  2182,  2183,  2184,  2185,  2186,  2187,  2188,
    2189,  2190,  2191,  2192,  2193,  2194,  2195,  2196,  2197,  2198,
    2199,  2200,  2201,  2202,  2203,  2204,  2205,  2206,  2207,  2211,
    2217,  2224,  2236,  2242,  2250,  2258,  2269,  2281,  2285,  2292,
    2295,  2295,  2295,  2300,  2300,  2300,  2313,  2317,  2321,  2325,
    2331,  2339,  2345,  2353,  2361,  2372,  2381,  2387,  2395,  2395,
    2395,  2402,  2406,  2414,  2422,  2430,  2434,  2437,  2445,  2446,
    2447,  2454,  2455,  2456,  2457,  2458,  2459,  2460,  2461,  2462,
    2463,  2464,  2465,  2466,  2467,  2468,  2469,  2470,  2471,  2472,
    2473,  2474,  2475,  2476,  2477,  2478,  2479,  2480,  2481,  2482,
    2483,  2484,  2485,  2486,  2487,  2488,  2489,  2495,  2496,  2497,
    2498,  2499,  2514,  2523,  2524,  2525,  2526,  2527,  2528,  2529,
    2530,  2531,  2532,  2533,  2534,  2535,  2536,  2537,  2537,  2537,
    2545,  2546,  2547,  2552,  2555,  2555,  2555,  2558,  2563,  2567,
    2567,  2567,  2572,  2579,  2585,  2589,  2589,  2589,  2594,  2597,
    2603,  2603,  2603,  2610,  2615,  2619,  2619,  2619,  2624,  2627,
    2633,  2633,  2633,  2640,  2645,  2646,  2647,  2648,  2649,  2650,
    2651,  2652,  2653,  2655,  2659,  2660,  2665,  2671,  2677,  2686,
    2689,  2692,  2701,  2702,  2703,  2704,  2705,  2706,  2707,  2711,
    2715,  2719,  2723,  2727,  2731,  2735,  2739,  2743,  2748,  2752,
    2757,  2761,  2766,  2773,  2774,  2778,  2779,  2780,  2784,  2785,
    2789,  2790,  2791,  2795,  2796,  2800,  2812,  2815,  2816,  2820,
    2820,  2839,  2838,  2853,  2852,  2869,  2881,  2890,  2900,  2901,
    2902,  2903,  2904,  2908,  2911,  2920,  2921,  2925,  2928,  2932,
    2945,  2951,  2960,  2961,  2965,  2968,  2972,  2985,  2986,  2990,
    2995,  3000,  3008,  3011,  3018,  3021,  3027,  3028,  3029,  3033,
    3034,  3038,  3045,  3050,  3059,  3065,  3069,  3080,  3087,  3096,
    3099,  3102,  3109,  3113,  3119,  3130,  3133,  3138,  3149,  3150,
    3154,  3155,  3156,  3160,  3163,  3166,  3166,  3186,  3189,  3189,
    3207,  3212,  3220,  3221,  3225,  3228,  3241,  3258,  3259,  3260,
    3265,  3265,  3291,  3292,  3299,  3299,  3321,  3322,  3323,  3327,
    3337,  3340,  3346,  3347,  3351,  3352,  3356,  3357,  3361,  3363,
    3368,  3361,  3384,  3385,  3389,  3390,  3394,  3400,  3401,  3402,
    3403,  3407,  3408,  3409,  3413,  3416,  3422,  3424,  3429,  3422,
    3450,  3457,  3462,  3471,  3477,  3481,  3492,  3493,  3494,  3495,
    3496,  3497,  3498,  3499,  3500,  3501,  3502,  3503,  3504,  3505,
    3506,  3507,  3508,  3509,  3510,  3511,  3512,  3513,  3514,  3515,
    3516,  3517,  3518,  3519,  3520,  3521,  3522,  3523,  3524,  3525,
    3526,  3527,  3528,  3529,  3530,  3531,  3532,  3533,  3534,  3535,
    3536,  3537,  3538,  3539,  3540,  3541,  3545,  3546,  3547,  3548,
    3549,  3550,  3551,  3552,  3556,  3567,  3571,  3578,  3589,  3596,
    3602,  3611,  3616,  3626,  3636,  3646,  3659,  3660,  3661,  3662,
    3663,  3667,  3671,  3671,  3671,  3685,  3686,  3690,  3695,  3702,
    3705,  3708,  3711,  3717,  3720,  3734,  3735,  3739,  3740,  3741,
    3742,  3743,  3743,  3743,  3747,  3752,  3759,  3766,  3766,  3766,
    3773,  3773,  3773,  3780,  3784,  3788,  3793,  3798,  3803,  3808,
    3812,  3816,  3821,  3825,  3829,  3835,  3835,  3835,  3841,  3849,
    3849,  3849,  3854,  3854,  3854,  3860,  3860,  3860,  3865,  3871,
    3871,  3871,  3876,  3876,  3876,  3885,  3891,  3891,  3891,  3896,
    3896,  3896,  3905,  3911,  3911,  3911,  3916,  3916,  3916,  3925,
    3925,  3925,  3931,  3931,  3931,  3940,  3943,  3954,  3970,  3972,
    3977,  3982,  3970,  4008,  4010,  4015,  4021,  4008,  4047,  4049,
    4054,  4059,  4047,  4100,  4101,  4102,  4103,  4104,  4105,  4106,
    4110,  4111,  4112,  4113,  4114,  4118,  4125,  4132,  4138,  4144,
    4151,  4158,  4164,  4173,  4176,  4182,  4190,  4195,  4202,  4207,
    4213,  4214,  4218,  4219,  4223,  4223,  4223,  4231,  4231,  4231,
    4238,  4238,  4238,  4248,  4248,  4248,  4255,  4255,  4255,  4265,
    4271,  4271,  4271,  4284,  4302,  4302,  4302,  4312,  4312,  4312,
    4325,  4325,  4325,  4338,  4347,  4347,  4347,  4365,  4372,  4372,
    4372,  4382,  4385,  4396,  4402,  4424,  4432,  4450,  4473,  4474,
    4478,  4479,  4484,  4487,  4497
};
#endif

/** Accessing symbol of state STATE.  */
#define YY_ACCESSING_SYMBOL(State) YY_CAST (yysymbol_kind_t, yystos[State])

#if 1
/* The user-facing name of the symbol whose (internal) number is
   YYSYMBOL.  No bounds checking.  */
static const char *yysymbol_name (yysymbol_kind_t yysymbol) YY_ATTRIBUTE_UNUSED;

/* YYTNAME[SYMBOL-NUM] -- String name of the symbol SYMBOL-NUM.
   First, the terminals, then, starting at YYNTOKENS, nonterminals.  */
static const char *const yytname[] =
{
  "\"end of file\"", "error", "\"invalid token\"", "\"lexer error\"",
  "\"capture\"", "\"struct\"", "\"class\"", "\"let\"", "\"def\"",
  "\"while\"", "\"if\"", "\"static_if\"", "\"else\"", "\"for\"",
  "\"recover\"", "\"true\"", "\"false\"", "\"new\"", "\"typeinfo\"",
  "\"type\"", "\"in\"", "\"is\"", "\"as\"", "\"elif\"", "\"static_elif\"",
  "\"array\"", "\"return\"", "\"null\"", "\"break\"", "\"try\"",
  "\"options\"", "\"table\"", "\"expect\"", "\"const\"", "\"require\"",
  "\"operator\"", "\"enum\"", "\"finally\"", "\"delete\"", "\"deref\"",
  "\"typedef\"", "\"typedecl\"", "\"with\"", "\"aka\"", "\"assume\"",
  "\"cast\"", "\"override\"", "\"abstract\"", "\"upcast\"", "\"iterator\"",
  "\"var\"", "\"addr\"", "\"continue\"", "\"where\"", "\"pass\"",
  "\"reinterpret\"", "\"module\"", "\"public\"", "\"label\"", "\"goto\"",
  "\"implicit\"", "\"explicit\"", "\"shared\"", "\"private\"",
  "\"smart_ptr\"", "\"unsafe\"", "\"inscope\"", "\"static\"",
  "\"fixed_array\"", "\"default\"", "\"uninitialized\"", "\"bool\"",
  "\"void\"", "\"string\"", "\"auto\"", "\"int\"", "\"int2\"", "\"int3\"",
  "\"int4\"", "\"uint\"", "\"bitfield\"", "\"uint2\"", "\"uint3\"",
  "\"uint4\"", "\"float\"", "\"float2\"", "\"float3\"", "\"float4\"",
  "\"range\"", "\"urange\"", "\"range64\"", "\"urange64\"", "\"block\"",
  "\"int64\"", "\"uint64\"", "\"double\"", "\"function\"", "\"lambda\"",
  "\"int8\"", "\"uint8\"", "\"int16\"", "\"uint16\"", "\"float16\"",
  "\"half2\"", "\"half3\"", "\"half4\"", "\"half8\"", "\"short2\"",
  "\"short3\"", "\"short4\"", "\"short8\"", "\"ushort2\"", "\"ushort3\"",
  "\"ushort4\"", "\"ushort8\"", "\"byte2\"", "\"byte3\"", "\"byte4\"",
  "\"byte8\"", "\"byte16\"", "\"ubyte2\"", "\"ubyte3\"", "\"ubyte4\"",
  "\"ubyte8\"", "\"ubyte16\"", "\"tuple\"", "\"variant\"", "\"generator\"",
  "\"yield\"", "\"sealed\"", "\"template\"", "\"+=\"", "\"-=\"", "\"/=\"",
  "\"*=\"", "\"%=\"", "\"&=\"", "\"|=\"", "\"^=\"", "\"<<\"", "\">>\"",
  "\"++\"", "\"--\"", "\"<=\"", "\"<<=\"", "\">>=\"", "\">=\"", "\"==\"",
  "\"!=\"", "\"->\"", "\"<-\"", "\"??\"", "\"?.\"", "\"?[\"", "\"!.\"",
  "\"!?.\"", "\"![\"", "\"!?[\"", "\"!??\"", "\"!==\"", "\"!<-\"",
  "\"!:=\"", "\"!is\"", "\"!as\"", "\"!?as\"", "\"<|\"", "\"|>\"",
  "\":=\"", "\"<<<\"", "\">>>\"", "\"<<<=\"", "\">>>=\"", "\"=>\"",
  "\"@@\"", "\"@field\"", "\"::\"", "\"&&\"", "\"||\"", "\"^^\"",
  "\"&&=\"", "\"||=\"", "\"^^=\"", "\"..\"", "\"$$\"", "\"$i\"", "\"$v\"",
  "\"$b\"", "\"$a\"", "\"$t\"", "\"$c\"", "\"$f\"", "\"...\"",
  "\"integer constant\"", "\"long integer constant\"",
  "\"int64 minimum magnitude (requires minus)\"",
  "\"unsigned integer constant\"", "\"unsigned long integer constant\"",
  "\"unsigned int8 constant\"", "\"floating point constant\"",
  "\"float16 constant\"", "\"double constant\"", "\"name\"",
  "\"new line, comma\"", "\"new line, semicolon\"",
  "\"start of the string\"", "STRING_CHARACTER", "STRING_CHARACTER_ESC",
  "\"end of the string\"", "\"{\"", "\"}\"",
  "\"end of failed eader macro\"", "','", "'='", "'?'", "':'", "'|'",
  "'^'", "'&'", "'<'", "'>'", "'-'", "'+'", "'*'", "'/'", "'%'",
  "UNARY_MINUS", "UNARY_PLUS", "'~'", "'!'", "PRE_INC", "PRE_DEC",
  "LLPIPE", "POST_INC", "POST_DEC", "DEREF", "'.'", "'['", "']'", "'('",
  "')'", "'$'", "'@'", "';'", "'{'", "'}'", "'#'", "$accept", "program",
  "COMMA", "SEMICOLON", "top_level_reader_macro",
  "optional_public_or_private_module", "module_name",
  "optional_not_required", "module_declaration", "character_sequence",
  "string_constant", "format_string", "optional_format_string", "$@1",
  "string_builder_body", "string_builder", "reader_character_sequence",
  "expr_reader", "$@2", "options_declaration", "require_declaration",
  "require_module_name", "optional_require_guard", "require_module",
  "is_public_module", "expect_declaration", "expect_list", "expect_error",
  "expression_label", "expression_goto", "elif_or_static_elif",
  "emit_semis", "optional_emit_semis", "expression_else", "$@3", "$@4",
  "if_or_static_if", "expression_else_one_liner",
  "expression_if_one_liner", "semis", "optional_semis",
  "expression_if_block", "$@5", "$@6", "$@7", "expression_else_block",
  "$@8", "$@9", "$@10", "expression_if_then_else", "$@11", "$@12",
  "expression_if_then_else_oneliner", "for_variable_name_with_pos_list",
  "expression_for_loop", "$@13", "expression_unsafe",
  "expression_while_loop", "$@14", "with_keyword_on", "expression_with",
  "expression_with_alias", "annotation_argument_value",
  "annotation_argument_value_list", "annotation_argument_name",
  "annotation_argument", "annotation_argument_list",
  "metadata_argument_list", "optional_for_annotations",
  "annotation_declaration_name", "annotation_declaration_basic",
  "annotation_declaration", "annotation_list", "optional_annotation_list",
  "optional_annotation_list_with_emit_semis",
  "optional_function_argument_list", "optional_function_type",
  "function_name", "das_type_name", "optional_template", "def_or_function",
  "global_function_declaration", "optional_public_or_private_function",
  "function_declaration_header", "function_declaration", "$@15",
  "expression_block_finally", "$@16", "$@17", "expression_block", "$@18",
  "$@19", "expr_call_pipe_no_bracket", "data_block", "$@20", "$@21",
  "data_element_name", "data_element", "$@22", "$@23", "expression_any",
  "$@24", "$@25", "expressions", "optional_expr_list",
  "optional_expr_map_tuple_list", "type_declaration_no_options_list",
  "name_in_namespace", "expression_delete", "new_type_declaration", "$@26",
  "$@27", "expr_new", "expression_break", "expression_continue",
  "expression_return", "expression_yield", "expression_try_catch",
  "kwd_let_var_or_nothing", "kwd_let", "optional_in_scope",
  "tuple_expansion", "tuple_expansion_variable_declaration",
  "expression_let", "expr_cast", "$@28", "$@29", "$@30", "$@31", "$@32",
  "$@33", "expr_type_decl", "$@34", "$@35", "expr_type_info", "expr_list",
  "block_or_simple_block", "block_or_lambda", "capture_entry",
  "capture_list", "optional_capture_list", "expr_full_block",
  "expr_full_block_assumed_piped", "expr_numeric_const",
  "expr_assign_no_bracket", "expr_named_call",
  "expr_method_call_no_bracket", "func_addr_name", "func_addr_expr",
  "$@36", "$@37", "$@38", "$@39", "expr_field_no_bracket", "$@40", "$@41",
  "expr_call", "expr", "expr_no_bracket", "$@42", "$@43", "$@44", "$@45",
  "$@46", "$@47", "$@48", "$@49", "$@50", "$@51", "$@52", "$@53", "$@54",
  "$@55", "expr_generator", "expr_mtag_no_bracket",
  "optional_field_annotation", "optional_override", "optional_constant",
  "optional_public_or_private_member_variable",
  "optional_static_member_variable", "structure_variable_declaration",
  "struct_variable_declaration_list", "$@56", "$@57", "$@58",
  "function_argument_declaration_no_type",
  "function_argument_declaration_type", "function_argument_list",
  "tuple_type", "tuple_type_list", "tuple_alias_type_list", "variant_type",
  "variant_type_list", "variant_alias_type_list", "copy_or_move",
  "variable_declaration_no_type", "variable_declaration_type",
  "variable_declaration", "copy_or_move_or_clone", "optional_ref",
  "let_variable_name_with_pos_list",
  "global_let_variable_name_with_pos_list", "variable_declaration_list",
  "let_variable_declaration", "global_let_variable_declaration",
  "optional_shared", "optional_public_or_private_variable",
  "global_variable_declaration_list", "$@59", "global_let", "$@60",
  "enum_expression", "commas", "enum_list",
  "optional_public_or_private_alias", "single_alias", "$@61",
  "alias_declaration", "distinct_alias", "$@62",
  "optional_public_or_private_enum", "enum_name",
  "optional_enum_basic_type_declaration", "optional_commas", "emit_commas",
  "optional_emit_commas", "enum_declaration", "$@63", "$@64", "$@65",
  "optional_structure_parent", "optional_sealed", "structure_name",
  "class_or_struct", "optional_public_or_private_structure",
  "optional_struct_variable_declaration_list", "structure_declaration",
  "$@66", "$@67", "$@68", "variable_name_with_pos_list",
  "basic_type_declaration", "enum_basic_type_declaration",
  "structure_type_declaration", "auto_type_declaration", "bitfield_bits",
  "bitfield_alias_bits", "bitfield_basic_type_declaration",
  "bitfield_type_declaration", "$@69", "$@70", "c_or_s", "table_type_pair",
  "dim_list", "type_declaration_no_options",
  "optional_expr_list_in_braces", "type_declaration_no_options_no_dim",
  "$@71", "$@72", "$@73", "$@74", "$@75", "$@76", "$@77", "$@78", "$@79",
  "$@80", "$@81", "$@82", "$@83", "$@84", "$@85", "$@86", "$@87", "$@88",
  "$@89", "$@90", "$@91", "$@92", "$@93", "$@94", "$@95", "$@96", "$@97",
  "$@98", "$@99", "$@100", "type_declaration", "tuple_alias_declaration",
  "$@101", "$@102", "$@103", "$@104", "variant_alias_declaration", "$@105",
  "$@106", "$@107", "$@108", "bitfield_alias_declaration", "$@109",
  "$@110", "$@111", "$@112", "make_decl", "make_decl_no_bracket",
  "make_struct_fields", "make_variant_dim", "make_struct_single",
  "make_struct_dim_list", "make_struct_dim_decl",
  "optional_make_struct_dim_decl", "use_initializer", "make_struct_decl",
  "$@113", "$@114", "$@115", "$@116", "$@117", "$@118", "$@119", "$@120",
  "$@121", "$@122", "make_tuple_call", "$@123", "$@124", "make_dim_decl",
  "$@125", "$@126", "$@127", "$@128", "$@129", "$@130", "$@131", "$@132",
  "$@133", "$@134", "expr_map_tuple_list", "push_table_nesting",
  "make_table_decl", "make_table_call", "array_comprehension_where",
  "optional_comma", "table_comprehension", "array_comprehension", YY_NULLPTR
};

static const char *
yysymbol_name (yysymbol_kind_t yysymbol)
{
  return yytname[yysymbol];
}
#endif

#define YYPACT_NINF (-1735)

#define yypact_value_is_default(Yyn) \
  ((Yyn) == YYPACT_NINF)

#define YYTABLE_NINF (-977)

#define yytable_value_is_error(Yyn) \
  ((Yyn) == YYTABLE_NINF)

/* YYPACT[STATE-NUM] -- Index in YYTABLE of the portion describing
   STATE-NUM.  */
static const yytype_int16 yypact[] =
{
   -1735,    77, -1735, -1735,    60,  -100,   -12,   156, -1735,   -48,
   -1735, -1735, -1735, -1735,   275,   101, -1735, -1735, -1735, -1735,
      80,    80,    80, -1735,    78, -1735,    75, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,    -3, -1735,
      55,   127,   212, -1735,   246,   361, -1735, -1735, -1735,    99,
      80,    80, -1735, -1735,    75,   156,   156,   156,   111,   211,
   -1735, -1735, -1735, -1735,   101,   101,   101,   223, -1735,   848,
     243, -1735, -1735, -1735, -1735, -1735, -1735, -1735,   349,   950,
   -1735,   717,   151,    60,   302,  -100,   337, -1735,   202,   342,
     570,   327,    21,   372, -1735, -1735,   739,   407,   420,   422,
   -1735,   445,   457, -1735, -1735,   128,    60,   101,   101,   101,
     101,   461,   799, -1735,   835,   583,   627,   844, -1735, -1735,
     474, -1735, -1735,   535, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735,   836,   692,   168, -1735, -1735, -1735, -1735,   246,   246,
     552,   246,   593,   600,   579,   634, -1735, -1735, -1735,   628,
   -1735, -1735,   624,   633,   461,   461, -1735, -1735,   652, -1735,
      82, -1735,   224,   687,   848, -1735,   662, -1735, -1735, -1735,
     693, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735,   723, -1735, -1735, -1735, -1735,   839, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
     733, -1735, -1735,   139,   552,   552,   552, -1735, -1735,   849,
     849,   697, 11520,   833, -1735,   740,   715, -1735, -1735, -1735,
   -1735, -1735, -1735,   718, 13153,   808,    74,    60,   755,   741,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,   168, -1735, -1735,
   -1735, 11520,   722,   743,   751,   720,   753,   793, -1735, -1735,
   -1735,   728, -1735, -1735, -1735, -1735, -1735,    89, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,   815,
   -1735, -1735, -1735,   817,   822, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735,   829,   831,   768,   275,  -114, -1735, -1735, -1735,
   -1735,   350,   818,   840, -1735, -1735, -1735, -1735, -1735, -1735,
     856, -1735,   819,   837,   845,   715, 11692, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735,  1025,  1029, -1735,   834, -1735,
     461, -1735,   878,   461, -1735, -1735,   723,   461,    60, -1735,
     705, -1735, -1735,   840, -1735, -1735, -1735,  9851, -1735, -1735,
     881,   868,   -76,   -75,   -33, -1735, -1735,  9851,   -92, -1735,
    7332, -1735, -1735, -1735,    33, -1735, -1735, -1735,    29, -1735,
    7561,   851, 11172, -1735,   846, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735,   852, 13364, 13418, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
     887,   857, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735,  1074, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,   896,   862,
   -1735, -1735,   -59,   -46,  -101,   888, -1735,   289, -1735,   461,
     902, 11520, -1735,   165, 11520, 11520, 11520,   886,   890, -1735,
   -1735,    51,   275,   898,    35, -1735,   -22,   867,   899,   900,
      52,   903,   882,   441,   904, -1735,   544,    42,   907, 10988,
   10988,   404,   889,   891,   892,   893,   894,   895, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, 10307, 10988,
   10988, 10988, 10988,  4813,  5729, -1735, -1735, -1735, -1735, -1735,
   -1735,   897, -1735, -1735, -1735, -1735,   870, -1735, -1735,   -43,
     -43, -1735,   -43,   -43,   901, 11896, -1735, -1735,   905, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, 11520, 11520,   906,
     915, 11520,   834, 11520,   834, 11520,   834, 11691,   925,   909,
   -1735,  7332, -1735, 11520,  9851,   910,   928, -1735, -1735, -1735,
   -1735, -1735,   913, -1735, -1735,   918,  7790, -1735,   350, -1735,
   11691,   925, -1735, -1735, -1735, -1735, -1735, -1735, -1735, 13473,
    1437,  1841,   914, -1735,    86,   916,    -5,   920, 11520, 11520,
   -1735, 10534, -1735, -1735, -1735,   275, -1735,   748,   922,  1093,
     719, -1735, -1735, -1735,   934, -1735, -1735, -1735,  9851,   512,
     612,   923,   401, -1735, -1735, -1735, -1735,   924, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,   546, -1735,   926,
     945,   946, -1735,  7332, 11520,  9851,  9851, -1735, -1735, -1735,
    9851, -1735,  9851, -1735,  7332, -1735, -1735,  7332,   949, -1735,
   11520,   821,   821,   931,   932,    -2, -1735, -1735,  9851,  9851,
    9851,  9851,  9851,  9851,   809, -1735,   821,   821,   287,   821,
     821,   935,  1128,   937,   942,   -67,   928,   964,   943,   461,
    4355,   101,  1188, -1735, -1735,   870, -1735, -1735, -1735, -1735,
   -1735, 12605, 12660, 10988, 10988, -1735, -1735, 10988, 10988, 10988,
   10988,   999, 10988,   -88,  9851,   399,   464,  9851,  9851, 10988,
   12791, 12846, 12977, 10988, 10988, 10988, 10988,  9851, 10988, 10988,
   10988, 10988, 10761, 10988, 10988, 10988, 10988, 10988, 10988, 10988,
   10988, 10988, 10988, 13225,  9851,  5958,   660,   735, -1735, -1735,
    1000,   738,   -46,   749,   -46,   773,   -46,   142, -1735,   447,
     840,   989, -1735,   473, -1735, 11520,   928,   491,   840, -1735,
   -1735,  8019, -1735, -1735, -1735, -1735,   968,  1005, -1735,    80,
   -1735,    80,  1007, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735,  9851, -1735, -1735,   472,   -53,   -53,   -53, -1735,   840,
     840, 10988, 11987, -1735, -1735, -1735, -1735, -1735,  9851,  1008,
     527, 11520,   165, -1735,  9851,    80, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, 11520, 11520, 11520, 11520,  5042,  1016,  9851,
   11520, -1735, -1735, -1735, 11520,   928,   425, -1735,  1009,   982,
   11520, 11520, 11520,   985, 11520,   988, 11520,   928, 11520, 11691,
     928, -1735,   925,   587,  9851,  9851, 11520,   834,   990,   991,
     992,   994,   997,   998, -1735,  9851,   813,   -79,  1001, -1735,
    9851, -1735,  9851, -1735,  9851,  1002,   566, -1735, -1735,  8248,
      96,  4584, -1735,   195,  1003,   273,  1010,   834,  2407,  1188,
    1020,  1014, -1735, -1735,  1022,  1015, -1735, -1735,  1401,  1401,
   12439, 12439, 11515, 11515,  1021,   383,  1024, -1735,  1018,  1026,
    1027,  1028, -1735,  1031,  1032,   383,  1036,  1034, -1735, -1735,
    1040,  1035, -1735, -1735,  1049,  1038, -1735, -1735,   242,   242,
     905,  1401,  1401, 11987, -1735, -1735, 12351, 12169, 12260, 11987,
   13032, 11797, 11336,  1928, 11180, 12439, 12439,  1762,  1762,   383,
     383,   383,   571,  9851,  1039,  1042,   625,  9851,  1243,  1045,
    1033, -1735,   197, -1735, -1735, -1735,   210, -1735,  1055, -1735,
    1059, -1735,  1065, 11520, -1735, 11691, 11520, -1735,   925,   497,
    1047, -1735, 11520,  9851, -1735, -1735,  1076,   501, -1735, 11347,
   -1735,   229, -1735,  1078, -1735,   501,  1054,  1057,  1202, -1735,
   -1735,   203, -1735, -1735, -1735, 12078,  2651,    27,  1058, -1735,
    1062,  1203,   934,  9851,    80, -1735, -1735, -1735, -1735,   840,
     663,   977,   774,   643,   244,  1063,  1064,   518,  1066,   782,
   11520, 11691,   925,  1006,  1069,  1071, 11520,  9851,  1077, -1735,
    1030,  1138,  1174, -1735,  1238, -1735,  1258,  1084,  1287,   539,
    1085, 11520,   606,  1188,  1107,  1110,  1370,   -46, -1735, -1735,
   -1735, -1735, -1735,  1079,  1087,  1112,  1261,  1151,    10,   -79,
    1114, -1735, -1735, -1735,  1118,   170,  1121,  1116,  1009,   173,
   -1735,  1122,   315,  6187, -1735, -1735, -1735,    97,   -46, -1735,
    8477, -1735,  1119,  8706,  1162,  1163, -1735,    80,  1173,  8935,
      72,  9164,  -103, -1735, -1735, -1735,    80,    80,  1356, -1735,
    1017, -1735, -1735,  1354, -1735, -1735,  1359,  1327, -1735,    80,
   -1735, -1735, -1735,   215,    80,    80,    80,    80,    80, -1735,
    1304, -1735,    80,  2110,   834, -1735,  9851, -1735,  9851,  5271,
    9851, -1735,  9851,  6416,  9851, -1735, -1735, -1735,  9851, -1735,
    9851, -1735,  9851,  1154,  1135, -1735, -1735, 10988,  1136, -1735,
    1139,  9851,  5500,  1140, -1735,  1142, -1735,  6645, -1735,  8019,
   -1735, -1735, -1735,  1179, -1735,  1180, -1735, -1735, -1735, -1735,
   -1735, -1735,   840, -1735, -1735,   840, -1735, -1735, -1735, -1735,
    1144,   840, -1735,  9851, -1735,   649, -1735, -1735, -1735,  1152,
   -1735,  1156,  9851,   653, -1735, -1735,  9851,  1183,   565, 11520,
   -1735,  9851,  1157,  1185, -1735, -1735,    62,   723, -1735,  9851,
    1194, -1735,  9851,    80, -1735, -1735, -1735, -1735,  1159, -1735,
   -1735, -1735,  1164,  1205, -1735, -1735,  1430,   619,   626, -1735,
   -1735,  9851,  1448, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735,  1547, -1735,    93, -1735, -1735, -1735,
    1189,  6874, -1735,  1198,  9851,  1210, -1735,   248,  7332,    88,
      11,   175,  9851,  9851,  9851,   -79, -1735, -1735, -1735,   566,
    1176,  4584,   264,  1212,  1215,  1182,  1224,  1225, -1735,   291,
     461,  9851, -1735,  1413,  9851, -1735,  1217,  1227, -1735,  1222,
    1248, -1735,  1119,  9851, -1735, -1735, -1735, -1735, -1735,  1206,
   -1735, -1735,  1207,   -25,   -25,  1208, -1735, -1735, -1735,  1204,
   -1735, -1735, -1735, -1735, -1735, -1735,   -23, -1735, 10988, 10988,
   10988, 10988, 10988, 10988, 10988, 10988, 10988, 10988,  9851, 10988,
    9851, 10988, 10988, 10988, 10988, 10988, 10988, 10988, 10988,   -46,
   11520,  1209, 11520,  1211,  4584, -1735,   303,   305,  1213,  1214,
   -1735,   320,  1220, 11520,  1221, 11520,  1223, 11520,  1226, -1735,
    9851, 12078,  9851, -1735,  1228,  4584, -1735,   322,   344,  9851,
   -1735, -1735, -1735,   360, -1735, -1735, -1735, -1735, -1735, -1735,
    1144, -1735, -1735,  1229, -1735,  1230, -1735, -1735, -1735, -1735,
    1232,  1233, -1735,  1216,  1406,   118, -1735,  1419,  1249,   871,
    1397,    80,  1240, -1735,    80, -1735,  1231,  1242, -1735, -1735,
    9851,  1247, -1735, -1735, -1735, -1735,  1244,  1245,  1251,  1254,
    1255,  1256,  1257,  1259,  1415,  1263, -1735,  1264,  9393,  1119,
     393, -1735, -1735,   375, -1735, -1735,  1260, -1735,  1285, -1735,
     376,  1267,  1453,  1151,  7332,  9851,  9851,  1271, -1735, -1735,
      38, -1735,   387, -1735, -1735, -1735,  1311, -1735, -1735,    97,
   -1735,  -101, -1735,  1119, -1735, 11520,  9851, -1735, -1735, -1735,
   -1735, -1735,  2895,  9851,  9851,    60,   755,  1275,  1276,  9622,
   -1735,  1151, -1735, -1735,   289, 11896, 11896, 11896, 11896, 11896,
   11896, 11896, 11896, 11896, 11896, 11896, -1735, -1735, 11896, 11896,
   -1735, -1735, 11896, 11896, 11896, 11896, 11896, 11896, 11896, 11896,
     461,  1594, -1735,   783, -1735,   493,  7103, -1735, -1735, -1735,
   -1735, -1735, -1735,  1630, -1735,   785, -1735,   788, -1735, 11520,
    1279,  1280, -1735,   495,  7103, -1735, -1735,  1284, -1735, -1735,
    9851, -1735, -1735, -1735,  9851,  1314,  9851, -1735, -1735, 11520,
   -1735, -1735,   462, -1735,    43, -1735, -1735, -1735,  1415,  1415,
    1286,  1288,  1289,  1290,  1292,  7332, -1735,  9851,  9851,  9851,
    9851,  9851,  7332, -1735, -1735,  1415,  1293,  1415, -1735,  1294,
   -1735, -1735,   393, -1735,  1319, -1735, -1735,  1295,  9851,  1333,
     395,   398, -1735, -1735,   226,  7332,  1296,  1297, -1735, -1735,
   -1735,   840, -1735,  3139,  1300,  1299,  1301,   498,   -79,  9851,
     246,  1306, -1735,   402,   262, -1735,  -101, -1735, -1735,  1308,
     424, -1735, -1735, -1735,   794, -1735, -1735,  1309,   429, -1735,
   -1735,  1310, -1735, -1735,  1317,   209,  1506,    43, -1735, -1735,
     871,    98,    98, -1735,  9851,  1415,  1415,   643,  1312,  1322,
    1339,  1340,  1345,  1346,   928,    98,  1415,   643, -1735, -1735,
   -1735,  9851,  1349, -1735, -1735,  1350,  9851,  9851,   444, -1735,
   -1735,  1347,  1419,  1581,   461, -1735,    40,  1355,   560,   461,
    3383,   140, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735,  1506,   472,   643,  1386,  1387, -1735,  1363,  1364,  1366,
      98,    98,  1386,  1371, -1735, -1735, -1735, -1735, -1735, -1735,
    1372,  1373,   643,  1374,  1367, -1735,  9851, -1735, -1735,  1377,
   -1735, -1735, 10080,    80, -1735,  7332,   461,   461,  1119,  1376,
   11520,   165, -1735,  3627, 13153, -1735, -1735, -1735, -1735,   458,
    1388, -1735, -1735, -1735, -1735,  1375,  1389, -1735, -1735, -1735,
    1391, -1735,  1578,  1395,  1367,  9851, -1735, -1735, -1735, -1735,
   -1735, 11896, -1735,  1390,   466,  1119,  1119, -1735, -1735,   531,
    9851,  1394,    80, 13153, -1735,   643, -1735, -1735, -1735,  9851,
   -1735,  1398,  1367, -1735,   800, 10080,   461, -1735, -1735,  9851,
      80, -1735, -1735,   461,   475, -1735, -1735,  1400, -1735,   461,
   -1735, -1735,  1396, -1735,    80,  1119,    80, -1735,  -101, -1735,
   -1735,  3871, -1735,  9851, -1735, -1735, -1735, -1735,  1404,  1399,
    1402,  1419, -1735, -1735, 10080,   461, -1735, -1735,    80, -1735,
    4115, -1735,  1399,  1407,   800,  1419, -1735, -1735
};

/* YYDEFACT[STATE-NUM] -- Default reduction number in state STATE-NUM.
   Performed when YYTABLE does not specify something else to do.  Zero
   means the default is an error.  */
static const yytype_int16 yydefact[] =
{
       2,   190,     1,   426,     0,     0,    58,   777,   427,     0,
     998,   988,   993,    20,     0,     0,    19,    16,    15,     3,
       0,     0,     0,     8,   816,     7,   758,     6,    11,     5,
       4,    13,    12,    14,   146,   147,   148,   145,   164,   166,
      49,    68,    65,    66,     0,     0,    50,   779,   778,     0,
       0,     0,    26,    25,   758,   777,   777,   777,     0,   400,
      47,   174,   175,   176,     0,     0,     0,   177,   179,   186,
       0,   173,    21,    10,     9,   339,   798,   340,   337,     0,
     759,   760,     0,     0,     0,     0,     0,    51,     0,     0,
      59,     0,    63,   780,   782,   783,    22,     0,     0,     0,
     402,     0,     0,   185,   180,     0,     0,     0,     0,     0,
       0,    77,   786,   338,   342,   808,   807,   811,   762,   761,
     768,   162,   163,     0,   152,   153,   157,   156,   158,   160,
     150,     0,     0,     0,   149,   167,    69,    67,     0,     0,
      52,     0,     0,     0,     0,     0,    64,    60,   784,     0,
      23,    24,    27,   896,    77,    77,   401,    45,    48,   184,
       0,   181,   182,   183,   187,    75,    78,   191,   788,   787,
       0,   344,   343,   346,   341,   810,   809,   813,   812,   817,
     763,   683,   151,    30,    31,    35,     0,   159,   154,   155,
     161,   141,   142,   131,   132,   136,   135,   137,   139,   130,
       0,   129,   143,     0,    54,    55,    53,    57,    56,    63,
      63,     0,     0,     0,    29,     0,   796,   989,   994,    46,
     178,    76,   789,   790,     0,   804,   765,     0,   684,     0,
      32,    33,    34,   138,   133,   134,   140,     0,   165,    62,
      61,     0,     0,     0,     0,     0,     0,     0,   826,   869,
     827,   885,   828,   832,   833,   834,   835,   875,   839,   840,
     841,   842,   843,   844,   845,   870,   871,   872,   873,   958,
     831,   838,   874,   965,   972,   829,   836,   830,   837,   846,
     847,   848,   849,   850,   851,   852,   853,   854,   855,   856,
     857,   858,   859,   860,   861,   862,   863,   864,   865,   866,
     867,   868,     0,     0,     0,     0,   884,   917,   920,   918,
     919,   985,   913,   781,    28,   899,   900,   897,   898,   794,
     797,   999,     0,     0,     0,   796,     0,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     302,   303,   304,   305,   306,   307,   308,   309,   310,   311,
     312,   313,   314,   315,   316,   317,   318,   319,   320,   321,
     322,   323,   324,   325,   326,   327,   328,   329,   330,   331,
     332,   333,   334,   335,   336,     0,     0,   198,   192,   288,
      77,   805,     0,    77,   767,   764,   683,    77,     0,   747,
     739,   769,   144,   785,   921,   949,   952,     0,   955,   945,
       0,     0,   959,   966,   973,   979,   982,     0,   915,   927,
     394,   935,   940,   934,     0,   948,   944,   937,     0,   939,
       0,   914,     0,   795,     0,   990,   995,   876,   879,   882,
     883,   877,   880,   878,   881,   791,     0,   279,   280,   277,
     203,   204,   206,   205,   207,   208,   209,   210,   236,   237,
     234,   235,   227,   238,   239,   228,   225,   226,   201,   278,
     261,     0,   276,   240,   241,   242,   243,   214,   215,   216,
     211,   212,   213,   224,   200,     0,   230,   231,   229,   222,
     223,   218,   217,   219,   220,   221,   202,   199,   260,     0,
     232,   233,   683,   195,     0,   802,   818,     0,   168,    77,
       0,     0,   740,     0,     0,     0,     0,     0,     0,   557,
     558,     0,     0,     0,     0,   551,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   875,     0,     0,     0,     0,
       0,   461,     0,     0,     0,     0,     0,     0,   667,   474,
     476,   475,   478,   479,   480,   481,   482,    41,     0,     0,
       0,     0,     0,   394,     0,   459,   460,  1073,   555,   554,
     654,   552,   647,   646,   645,   644,   188,   650,   553,   649,
     648,   602,   559,   603,     0,   548,   610,   560,     0,   556,
    1010,  1012,  1011,   549,  1014,  1013,   550,     0,     0,     0,
     902,     0,   192,     0,   192,     0,   192,     0,     0,     0,
     930,     0,   926,     0,     0,     0,  1080,   452,   942,   943,
     936,   938,     0,   941,   910,     0,     0,   987,   986,  1000,
     717,   724,   799,   281,   283,   282,   284,   275,   259,   285,
     262,   244,     0,   193,   425,   708,   709,     0,     0,     0,
     345,     0,   352,   456,   347,     0,   806,     0,     0,   741,
     739,   766,   169,   748,     0,   737,   738,   736,     0,     0,
       0,     0,   907,  1034,  1037,   405,   884,   409,   408,   414,
    1003,  1009,  1004,  1005,  1006,  1008,  1007,     0,   446,     0,
       0,     0,  1064,     0,     0,     0,     0,   437,   440,   607,
       0,   443,     0,  1068,     0,  1046,  1050,     0,     0,  1040,
       0,   587,   588,     0,     0,   520,   517,   519,     0,     0,
       0,     0,     0,     0,     0,   477,   564,   563,   604,   562,
     561,     0,     0,     0,     0,   400,  1080,  1080,     0,    77,
       0,     0,   469,   461,   391,   188,   358,   356,   357,   355,
     924,     0,     0,     0,     0,   589,   590,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   538,     0,     0,     0,     0,   886,   901,
       0,     0,   195,     0,   195,     0,   195,   400,   715,     0,
     713,   721,   722,     0,   887,     0,  1080,     0,   398,   453,
     925,  1081,   395,   933,   909,   912,     0,   891,   718,    95,
     725,    95,   774,   286,   287,   264,   265,   267,   266,   268,
     269,   270,   271,   263,   272,   273,   274,   248,   249,   251,
     250,   252,   253,   254,   255,   246,   247,   256,   257,   258,
     245,     0,   423,   424,     0,   683,   683,   683,   194,   197,
     196,     0,   457,   391,   803,   814,   696,   819,     0,     0,
       0,     0,     0,   755,     0,     0,   922,   950,   953,    18,
      17,   905,   906,     0,     0,     0,     0,  1032,     0,     0,
       0,  1054,  1057,  1060,     0,  1080,     0,  1071,  1080,     0,
       0,     0,     0,     0,     0,     0,     0,  1080,     0,     0,
    1080,  1043,     0,     0,     0,     0,     0,   192,     0,     0,
       0,     0,     0,     0,    44,     0,    42,     0,     0,  1053,
       0,   728,     0,   727,     0,     0,  1081,  1025,   592,   396,
       0,   394,   541,     0,     0,     0,     0,   192,     0,   469,
       0,     0,   618,   617,     0,     0,   624,   628,   565,   566,
     578,   579,   576,   577,     0,   611,     0,   599,     0,     0,
     528,     0,   601,     0,     0,   612,     0,     0,   623,   622,
       0,     0,   629,   633,     0,     0,   639,   643,   651,   652,
     653,   567,   568,   656,   657,   658,   583,   584,   585,   586,
       0,     0,   581,   582,   580,   574,   575,   570,   569,   571,
     572,   573,     0,     0,     0,   526,     0,     0,     0,     0,
       0,   546,     0,   956,   946,   888,     0,   960,     0,   967,
       0,   974,     0,     0,   980,     0,     0,   983,     0,     0,
       0,   928,     0,     0,   454,   911,   892,   792,    93,    96,
     991,    96,   996,   770,   775,   792,     0,     0,   820,   705,
     706,   729,   710,   712,   711,   458,     0,   699,     0,   743,
       0,   744,     0,     0,     0,   757,   923,   951,   954,   908,
       0,     0,     0,  1033,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,  1081,     0,   605,
       0,     0,     0,   606,     0,   655,     0,     0,     0,     0,
       0,     0,     0,   469,     0,     0,     0,   195,   662,   663,
     664,   665,   666,     0,    38,     0,   111,     0,     0,     0,
       0,  1016,  1015,   591,     0,     0,     0,     0,  1080,     0,
     542,     0,     0,     0,   545,   543,   189,     0,   195,   393,
     417,   415,     0,     0,     0,     0,   416,     0,     0,     0,
      77,     0,   400,   388,   473,   367,     0,     0,     0,   382,
       0,   383,   377,     0,   374,   373,     0,     0,   375,     0,
     368,   369,   392,   552,     0,    91,    92,    89,    90,   384,
     429,   372,     0,   483,   192,   614,     0,   625,     0,     0,
       0,   596,     0,     0,     0,   595,   598,   619,     0,   630,
       0,   640,     0,     0,     0,   634,   638,     0,     0,   600,
       0,     0,     0,     0,   527,     0,   539,     0,   593,     0,
     547,   957,   947,     0,   903,     0,   961,   963,   968,   970,
     975,   977,   714,   981,   716,   720,   984,   723,   931,   916,
     915,   399,   455,     0,   772,   793,  1001,    94,   719,     0,
     726,     0,     0,   793,   800,   707,     0,     0,     0,     0,
     730,     0,     0,     0,   697,   815,     0,   683,   742,     0,
       0,   752,     0,     0,   756,  1035,  1038,   406,     0,   411,
     412,   410,     0,     0,   449,   447,     0,     0,     0,  1065,
    1063,   396,     0,  1072,  1075,   438,   441,   608,   444,  1069,
    1067,  1047,  1051,  1049,     0,  1041,    77,   518,   682,   521,
       0,     0,    39,     0,     0,     0,   430,     0,     0,     0,
       0,     0,     0,     0,     0,     0,  1074,   397,   544,     0,
       0,   394,     0,     0,     0,     0,     0,     0,   467,     0,
      77,     0,   418,     0,     0,   403,     0,     0,   387,     0,
       0,    72,     0,     0,   420,   359,   391,   385,   386,     0,
      84,    85,     0,   170,   170,     0,   376,   362,   363,     0,
     371,   378,   379,   380,   381,   428,   683,   370,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   195,
       0,     0,     0,     0,   394,   512,     0,     0,     0,     0,
     531,     0,     0,     0,     0,     0,     0,     0,     0,   635,
       0,   613,     0,   597,     0,   394,   529,     0,     0,     0,
     594,   540,   536,     0,   890,   904,   889,   964,   971,   978,
     915,   929,   893,   894,   773,     0,   992,   997,   771,   776,
       0,     0,   822,     0,   823,   732,   731,   348,     0,   690,
     693,     0,     0,   746,     0,   754,     0,     0,   407,   413,
       0,     0,   448,  1055,  1058,  1061,     0,     0,     0,     0,
       0,     0,     0,     0,  1032,     0,  1044,     0,     0,     0,
       0,   524,   668,     0,    36,    43,     0,   113,     0,   114,
       0,     0,   115,     0,     0,     0,     0,     0,  1018,  1017,
       0,   509,     0,   511,   464,   465,     0,   463,   462,     0,
     470,     0,   419,     0,   404,     0,     0,    70,    71,   121,
     421,   391,     0,     0,     0,     0,   172,     0,     0,     0,
     364,     0,   749,   435,     0,   500,   501,   503,   502,   504,
     494,   495,   496,   505,   506,   485,   486,   487,   489,   490,
     491,   492,   493,   488,   507,   508,   497,   498,   499,   484,
      77,     0,   680,     0,   676,     0,     0,   513,   516,   671,
     673,   532,   675,     0,   681,     0,   677,     0,   679,     0,
       0,     0,   670,     0,     0,   530,   535,     0,   537,   932,
       0,  1002,   801,   821,     0,     0,     0,   349,   354,     0,
     691,   692,   693,   694,   685,   700,   745,   753,  1032,  1032,
       0,     0,     0,     0,     0,   394,  1076,   396,     0,     0,
       0,     0,     0,  1033,  1048,  1032,     0,  1032,   659,     0,
     661,   522,     0,   669,    40,   112,   431,     0,     0,     0,
       0,     0,  1020,  1019,     0,     0,     0,     0,   468,   471,
     422,   128,   127,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   391,     0,     0,   434,     0,   615,   626,     0,
       0,   620,   631,   641,     0,   678,   674,     0,     0,   672,
     895,     0,   825,   733,     0,     0,   688,   685,   686,   687,
     690,  1031,  1031,   450,     0,  1032,  1032,  1023,     0,     0,
       0,     0,     0,     0,  1080,  1031,  1032,  1023,   660,   525,
      37,     0,     0,   117,   118,     0,     0,     0,     0,   510,
     466,     0,   348,    86,    77,   171,     0,     0,     0,    77,
       0,   739,   436,   750,   751,   472,   616,   627,   514,   515,
     621,   632,   642,   636,   533,   534,   824,   391,   698,   689,
     701,   688,     0,     0,  1028,  1080,  1030,     0,     0,     0,
    1031,  1031,  1024,     0,  1066,  1077,   439,   442,   609,   445,
       0,     0,  1023,     0,  1078,   116,     0,  1022,  1021,     0,
     361,   390,     0,     0,   108,     0,    77,    77,     0,     0,
       0,     0,   637,     0,     0,   703,   735,   734,   695,     0,
    1081,  1029,  1036,  1039,   451,     0,     0,  1062,  1070,  1052,
       0,  1042,     0,     0,  1078,     0,    87,    91,    92,    89,
      90,    88,   110,   100,     0,     0,     0,   125,   366,     0,
       0,     0,     0,     0,  1026,     0,  1056,  1059,  1045,     0,
    1082,     0,  1078,    97,    79,     0,    77,   123,   126,     0,
       0,   351,   702,    77,     0,  1079,  1083,     0,   391,    77,
      73,    74,     0,   109,     0,     0,     0,   433,     0,  1027,
    1084,     0,    80,     0,   101,   120,   432,   704,     0,   105,
       0,   348,   102,    81,     0,    77,    99,   391,     0,    82,
       0,   106,   105,     0,    79,   348,    83,   104
};

/* YYPGOTO[NTERM-NUM].  */
static const yytype_int16 yypgoto[] =
{
   -1735, -1735, -1001,    -1, -1735, -1735, -1735, -1735, -1735,   938,
    1563, -1735, -1735, -1735, -1735,   483, -1735,  1656, -1735, -1735,
   -1735,   -40, -1735, -1735,   842, -1735, -1735,  1584, -1735, -1735,
   -1735, -1735,  -148,  -244, -1735, -1735, -1735, -1735, -1734,   850,
     853, -1735, -1735, -1735, -1735,  -239, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1121, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735,  1439, -1735, -1735,   -54,  -102,  -343,   304, -1735,
   -1735,   681,   951,   952,   610,  -555,  -758, -1735,  -374, -1735,
     405, -1735, -1735, -1446, -1735, -1735, -1667, -1735, -1735, -1120,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735,  -846,  -407, -1279,   875,   -13, -1735, -1735,
   -1735, -1735, -1735, -1733, -1717, -1715, -1711, -1735, -1735,  1683,
   -1735, -1395, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735,  -542, -1508,   379,   157, -1735,
    -905, -1735,   409, -1735, -1735, -1735, -1735, -1445, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,   503,   563, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735,  -168,   -19,   -86,   -21,    70,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,   213,  -604,  -867,
   -1735,  -603,  -865, -1735, -1047,   -77,   -72, -1735,  -639,  -641,
   -1735, -1735, -1735, -1489, -1735,  1642, -1735, -1735, -1735, -1735,
   -1735,   434,   647, -1735,  1019, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735,   651, -1735,  1383, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735,  -131, -1735,  1199, -1735, -1735, -1735,  1452, -1735, -1735,
   -1735,  -638, -1735, -1735,  -389, -1205, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,   -37, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735,  -914, -1602,  -702, -1735, -1735,
   -1502, -1388,  1201, -1735, -1735, -1735, -1735, -1735, -1735, -1735,
   -1735, -1735, -1735,  1218, -1735, -1735,  1219, -1735, -1735, -1735,
   -1735, -1735, -1735, -1735, -1735, -1735, -1735,  1037, -1735,  -486,
    1235, -1143,  -716,  1236,  -485
};

/* YYDEFGOTO[NTERM-NUM].  */
static const yytype_int16 yydefgoto[] =
{
       0,     1,   881,   882,    18,   152,    54,   214,    19,   186,
     201,  1654,  1323,  1504,   714,   558,   158,   559,   102,    21,
      22,    90,    45,    46,   147,    23,    42,    43,  1166,  1167,
    1882,   166,   167,  1883,  1899,  1912,  1372,  1803,  1168,  1049,
    1050,  1864,  1878,  1898,  1865,  1903,  1907,  1913,  1904,  1169,
    1170,  1843,  1171,  1128,  1172,  1173,  1174,  1175,  1176,  1177,
    1178,  1179,   202,   203,    38,    39,    40,   228,  1547,    67,
      68,    69,    70,   732,    24,   493,   640,   378,   379,   114,
      78,    25,   173,   380,   174,   224,  1618,  1704,  1851,   643,
     863,  1272,   560,  1180,  1541,  1741,  1379,  1181,  1682,  1809,
    1182,  1366,  1674,   948,   723,  1137,   807,   561,  1184,   667,
     886,  1478,   562,  1185,  1186,  1187,  1188,  1189,   854,  1190,
    1386,  1327,  1553,  1191,   563,   900,  1489,   901,  1490,   904,
    1492,   564,   890,  1482,   565,   606,   644,   566,  1348,  1349,
     947,   567,   736,   568,  1192,   569,   570,   707,   571,   916,
    1500,   917,  1652,   572,  1018,  1441,   573,   607,   575,   902,
    1491,  1410,  1756,  1423,  1760,  1412,  1757,  1425,  1761,  1599,
    1812,  1427,  1762,   576,   577,   634,  1710,  1770,  1622,  1624,
    1471,  1067,  1277,  1814,  1853,   635,   636,   637,   798,   799,
     819,   802,   803,   821,   934,  1059,  1060,  1818,   658,   503,
     650,   390,  1684,   651,   391,    81,   120,   226,   386,    27,
     181,  1054,  1255,  1055,    49,    50,   149,    28,    51,   211,
     170,   223,   325,  1256,   320,   321,    29,   112,   822,  1460,
     646,   382,   383,   117,   179,   867,    30,    79,   225,   647,
    1061,   578,   435,   308,   309,  1026,  1047,   216,   310,   790,
    1445,  1035,   661,   421,   311,   602,   312,   504,  1076,   603,
    1250,   805,  1450,   588,  1232,   505,  1077,   506,  1078,   587,
    1231,   591,  1236,   592,  1447,   593,  1238,   594,  1448,   595,
    1240,   596,  1449,   597,  1243,   598,  1246,   800,    31,    56,
     322,   620,  1259,    32,    57,   323,   621,  1261,    33,    55,
     424,   817,  1455,   669,   579,   727,  1783,   728,  1775,  1776,
    1777,  1086,   580,   884,  1476,   885,  1477,   912,  1497,  1111,
    1646,   908,  1494,   581,   909,  1495,   582,  1090,  1632,  1091,
    1633,  1092,  1634,   894,  1486,   906,  1493,  1138,   729,   583,
     584,  1833,   812,   585,   586
};

/* YYTABLE[YYPACT[STATE-NUM]] -- What to do in state STATE-NUM.  If
   positive, shift that token.  If negative, reduce the rule whose
   number is the opposite.  If YYTABLE_NINF, syntax error.  */
static const yytype_int16 yytable[] =
{
      17,    60,    71,   605,   160,    92,   217,   218,  1330,   872,
     935,   937,   726,   229,  1271,   874,   818,  1066,   820,    72,
      73,    74,  1487,  1669,   883,   673,   676,  1142,   944,   135,
    1328,  1514,  1353,   618,  1028,  -190,  1030,   792,  1032,   794,
     679,   796,  1109,   145,  1194,  1451,  1254,  1112,   140,    94,
      95,    71,    71,    71,  1254,  1651,   507,   508,  1665,   806,
    1805,   698,   610,   624,   626,  1685,   608,  1273,  1836,  1837,
      75,   641,   101,  -962,  -969,  1801,   514,     2,   146,    34,
      35,   307,   516,   931,     3,  1838,    75,  1839,  1334,  1708,
    1040,  1840,    41,   852,    71,    71,    71,    71,   204,   205,
     932,   206,   966,   638,   409,  1125,  1644,     4,   101,     5,
     307,     6,   654,   967,    76,   227,  -976,     7,  1660,   523,
     524,   227,  1126,  -190,   410,  1793,   600,     8,   632,    36,
     733,  1884,  1837,     9,   632,    61,   853,    80,  -962,  -969,
    1365,   895,   642,  -962,  -969,   933,   601,  -523,  1838,   227,
    1839,   227,   907,    52,  1840,   910,  1683,    10,    77,  1127,
     680,   681,  -962,  -969,    62,  1038,   121,   122,   639,  1042,
    1908,  1837,  1709,   387,    77,   313,   526,   527,  1755,  1094,
     633,  -976,  1098,   191,   192,  1085,  -976,  1838,   943,  1839,
    1830,  1107,    53,  1840,  1110,  1754,   684,   555,   556,   306,
     734,    44,    11,    12,   393,  -976,   856,  1729,  1316,    82,
    1778,  1545,  -523,    47,  1520,  1551,   685,  -523,   497,    48,
    1552,  1329,  1329,  1791,  1297,   385,    58,  1298,   306,  1342,
    1274,    63,   494,  1073,  1906,   496,  -523,   857,  1141,   498,
    1711,  1712,  1539,  1022,   142,  1609,   611,  1343,  1917,  1329,
     609,  1329,    59,   682,  1454,   824,   143,  1725,  1096,  1727,
     699,    37,  1454,    15,  1344,   612,    83,    64,   931,   665,
     689,  1275,  1511,   683,   613,   165,    58,    13,  1825,  1826,
      13,   994,   995,    13,  1516,  1417,   724,   553,   724,  1512,
     690,   307,   408,    83,   557,   896,   165,  1139,  1345,  1139,
      93,    14,    59,   215,   107,   108,   109,  -896,  1438,  1346,
     692,   913,   100,    15,  1347,   655,    16,   101,   384,    16,
     931,   220,    16,   931,   123,   931,  1513,  1780,  1781,    65,
     933,  1498,   656,   422,   499,  1140,  1773,  1333,  1792,    66,
     932,    84,  1515,   124,   125,  1084,   126,   127,   128,   129,
     237,   652,   130,   931,  1810,   131,  1033,   502,  1719,  1320,
     193,   194,  1117,   195,   196,   197,   198,   159,  1852,   199,
     307,   132,   131,   307,   307,   307,   931,   657,   238,  1650,
    1897,  1288,   933,   411,    86,   933,   101,   933,   200,   133,
    1350,   751,  1148,  1736,   753,   754,   755,   756,   757,   758,
     107,  1042,   109,    87,   741,   742,  1143,  1873,  1229,   306,
     412,   413,    13,  1670,  1268,   933,  1377,  1269,  1616,   547,
    1270,  1233,  1337,    85,   422,   139,    88,  1522,    86,  1234,
     801,  1244,    13,  1282,  1144,  1247,  1230,    89,   933,   753,
     754,   755,   756,   757,   758,  1258,   648,    87,  1260,  1293,
      58,    16,  1235,   730,   110,  1229,   307,   307,   411,  1508,
     307,   106,   307,   649,   307,    13,   307,   659,   660,   662,
      88,    16,   307,   648,  1038,  1339,    59,   783,   784,   113,
     111,    89,  1072,  1289,   110,   412,   413,  1509,   306,   307,
     649,   306,   306,   306,   136,  1080,  1081,   414,   666,   677,
    1585,   415,  1529,  1523,    16,  1093,  1752,   307,   307,  1706,
    1146,  1100,  1101,  1102,  1586,  1104,  1339,  1106,   706,  1108,
    1542,  1603,   783,   784,   745,   746,  1339,  1116,   144,  1623,
    1530,  1229,   751,  1604,   752,   753,   754,   755,   756,   757,
     758,   759,  1587,    86,  1588,   760,   761,   762,   763,   764,
     786,   787,  1340,   307,   791,  1339,   793,  1746,   795,  1591,
     138,  1605,    87,   416,   411,   141,   808,   417,    58,   307,
     418,  1229,   414,   148,   306,   306,   415,   703,   306,    58,
     306,   939,   306,  1606,   306,    88,  1229,  1229,   703,   969,
     306,   412,   413,   704,    59,   419,    89,    91,  1339,  1608,
     970,   859,   860,   879,    13,    59,  1508,   306,   153,  1229,
     953,   957,   880,  1508,  1653,  1657,   422,  1737,   783,   784,
     411,   154,   705,   155,  1666,   306,   306,   879,    13,   979,
     983,   987,   864,   990,  1734,  1339,   880,  1735,   416,  1409,
    1339,  1751,   417,    16,  1095,   418,   156,   412,   413,   879,
      13,  1580,  1019,   873,   971,  1229,  1057,  1416,   880,   693,
    1038,  1421,   157,  1759,   165,   972,  1034,    16,  1765,  1339,
     419,   306,  1690,  1058,   307,   879,    13,  1229,   414,   694,
    1437,   655,   415,  1799,   880,  1443,  1339,   306,  1847,    16,
    1698,  1861,  1037,   879,    13,  1673,   411,  1854,   656,   879,
      13,  1296,   880,   879,  1339,  1866,  1339,  1302,   880,    83,
    1041,  1070,   880,   175,  1889,    16,  1248,   180,    71,  1877,
     879,    13,  1314,   412,   413,  1867,  1868,   422,  1071,   880,
    1689,   876,  1697,    16,   414,  1745,   182,  1292,   415,    16,
     307,   879,    13,   657,   416,   103,   104,   105,   417,  1463,
     880,   418,   307,   307,   307,   307,  1134,   176,  1312,   307,
      16,  1218,   696,   307,   888,  1895,  1464,  1135,   808,   307,
     307,   307,  1219,   307,   118,   307,   419,   307,   307,  1503,
     119,    16,   697,   142,   889,   307,  1510,   143,   161,   162,
     163,   164,   306,   142,   207,   143,   150,  1774,  1774,  1807,
     416,   208,   151,  1782,   417,   143,  1113,   418,   879,    13,
     414,  1774,  1879,  1782,   415,  1223,   209,   880,  1048,   315,
    1048,   879,    13,  1880,  1881,  1315,  1224,   422,   879,    13,
     880,   877,   419,   724,   316,   210,  1750,   880,  1484,   317,
     212,   318,   741,   742,  1139,  1485,  1079,   215,    16,  1082,
    1453,   879,   213,  1089,  1053,   879,   168,   219,   306,  1819,
     880,    16,   169,   107,   880,   221,  1774,  1774,    16,  1216,
     306,   306,   306,   306,  1075,   422,   416,   306,  1782,  1023,
     417,   306,  1285,   418,   187,   188,   189,   306,   306,   306,
     190,   306,   171,   306,   222,   306,   306,   227,   172,   314,
     574,   177,   307,   306,   307,   307,   146,   178,   419,   241,
     599,   307,  1566,  1567,  1570,  1571,   500,   319,   307,   501,
     427,  1813,   502,   615,   428,   233,   234,   235,  1620,   388,
     870,   236,   324,   871,  1621,  1183,   502,   381,   429,   430,
     394,  1874,   389,   431,   432,   433,   434,  1165,   735,   735,
     422,   735,   735,   422,  1024,   115,   116,  1027,   397,   307,
     307,   395,   745,   746,   422,   307,   400,   411,  1029,   396,
     751,   398,  1661,   753,   754,   755,   756,   757,   758,   737,
     307,   738,   739,   760,   761,   762,   763,   764,   422,   422,
     865,   866,  1031,  1287,   412,   413,  1242,   422,   422,  1245,
     422,  1295,  1688,   422,  1692,  1251,   407,  1693,  1790,   422,
     411,   399,  1362,  1763,   183,   184,   924,   925,   230,   231,
     306,  1581,   306,   306,   107,   108,   109,  1370,  1371,   306,
    1546,  1546,  1891,   402,  1593,   403,   306,   412,   413,   411,
     404,   183,   184,   185,   230,   231,   232,   405,  1257,   406,
    1257,   239,   240,  1183,   420,   422,   783,   784,   423,  1821,
     490,  1910,   425,   411,   491,  1165,   412,   413,  1062,  1063,
    1064,  1281,   492,  1284,    97,    98,    99,   306,   306,   495,
     426,   414,   589,   306,   655,   415,   590,   616,   627,   619,
     412,   413,   701,   702,   628,   622,   629,   630,   306,   631,
    1724,   656,   645,   653,   663,   686,   731,   809,   664,  1470,
    1811,   716,   717,   718,   719,   720,   678,   687,   688,   816,
     692,   691,   695,  1738,   414,   700,   801,   708,   415,   709,
     710,   711,   712,   713,   789,   730,   869,    13,   307,   811,
     740,   928,   878,   785,   891,   788,   657,   416,   804,   810,
     813,   417,   851,   414,   418,   814,  1358,   415,   855,   858,
     868,   875,   887,   892,   893,  1367,  1368,   911,  1499,   914,
     915,   411,  1850,   927,   929,   936,    16,   414,  1376,   419,
     930,   415,   938,  1380,  1381,  1382,  1383,  1384,   897,   899,
     416,  1387,   946,   903,   417,   905,  1286,   418,   412,   413,
     964,  1025,  1531,  1036,   862,  1045,  1046,   411,  1053,  1069,
    1869,   918,   919,   920,   921,   922,   923,  1087,  1554,   416,
    1097,  1099,   419,   417,  1103,  1299,   418,  1105,  1718,  1118,
    1119,  1120,  1465,  1121,   412,   413,  1122,  1123,  1195,  1129,
    1197,  1133,  1145,   416,  1226,  1267,  1280,   417,  1147,  1305,
     418,   419,  1196,  1198,  1207,  1201,   306,   968,  1209,  1199,
     973,   974,  1200,  1844,  1202,  1203,  1204,  1211,  1205,  1206,
    1228,   411,  1208,  1210,  1237,   419,  1212,  1221,  1239,   307,
    1222,   307,  1475,  1227,  1241,   414,  1249,  1020,  1253,   415,
    1262,   411,   307,  1265,   307,  1266,   307,  1278,   412,   413,
    1279,  1322,  1290,  1291,  1325,  1294,   958,   959,  1300,  1301,
     960,   961,   962,   963,  1044,   965,  1304,  1321,   412,   413,
     411,   414,   975,  1310,  1313,   415,   988,   989,   991,   992,
     993,   996,   997,   998,   999,  1001,  1002,  1003,  1004,  1005,
    1006,  1007,  1008,  1009,  1010,  1011,  1317,   412,   413,  1318,
    1324,   416,  1326,  1331,  1056,   417,  1332,  1306,   418,  1335,
    1336,  1338,   642,  1356,  1357,  1359,  1369,  1373,  1374,  1375,
    1385,  1068,  1429,  1430,  1432,  1583,  1433,  1074,  1439,  1440,
    1444,  1446,   601,   419,  1462,   414,  1468,   416,  1595,   415,
    1597,   417,  1088,  1307,   418,  1473,  1456,   306,  1479,   306,
    1457,  1467,  1480,   411,   307,   414,  1481,  1505,  1501,   415,
     306,  1507,   306,  1524,   306,  1521,  1525,  1114,  1115,   419,
    1526,  1849,   741,   742,  1065,  1527,  1528,  1533,  1124,  1535,
     412,   413,  1686,  1130,   414,  1131,  1537,  1132,   415,  1536,
    1538,  1610,   897,  1677,  1543,  1544,  1549,  1550,  1582,  1615,
    1584,   416,  1589,  1590,  1614,   417,  1617,  1308,   418,  1592,
    1594,  1619,  1596,   411,  1623,  1598,  1631,  1602,   307,  1628,
    1625,   416,  1613,  1627,  1611,   417,  1612,  1309,   418,  1626,
    1629,   411,  1635,   419,  1636,  1643,  1656,   706,   307,  1637,
     412,   413,  1638,  1639,  1640,  1641,  1659,  1642,  1671,  1655,
     416,  1645,  1647,   419,   417,  1658,  1311,   418,   412,   413,
    1664,  1193,  1667,  1678,  1679,  1702,  1220,   414,  1695,  1696,
    1225,   415,   306,  1699,  1730,  1713,  1714,  1715,  1716,  1183,
    1717,  1726,   419,  1728,  1733,  1739,  1740,  1731,  1743,  1769,
    1744,  1165,   745,   746,  1742,  1749,  1252,  1758,  1764,  1766,
     751,  1784,   752,   753,   754,   755,   756,   757,   758,   759,
    1767,  1785,  1694,   760,   761,   762,   763,   764,   825,   826,
     827,   828,   829,   830,   831,   832,  1283,   414,  1786,  1787,
     411,   415,  1705,   416,  1788,  1789,   306,   417,  1795,  1319,
     418,  1800,  1796,  1802,  1806,   414,  1804,  1339,  1820,   415,
    1303,  1808,  1822,  1823,   833,  1824,   306,   412,   413,  1832,
    1827,  1828,  1829,  1831,  1856,   419,   834,   835,   836,  1835,
    1848,   778,   779,   780,   781,   782,  1855,   411,  1857,  1193,
    1858,  1859,  1860,  1863,  1893,  1876,   783,   784,  1871,   706,
    1748,  1905,  1902,   416,  1890,   134,  1044,   417,  1901,  1483,
     418,  1915,   926,  1352,   412,   413,  1355,    20,  1845,  1846,
    1183,   416,  1361,   411,  1364,   417,  1378,  1488,   418,   137,
    1916,  1051,  1165,  1914,  1052,   419,   392,  1276,  1548,   307,
    1039,  1469,   945,  1753,    26,  1815,  1668,   949,  1771,  1772,
     412,   413,  1707,   419,   414,  1816,    96,  1459,   415,  1411,
    1817,  1413,  1263,  1418,  1768,  1419,  1264,  1422,   436,   401,
     668,  1424,   670,  1426,     0,  1428,     0,     0,  1885,     0,
       0,     0,   898,     0,  1434,  1888,     0,     0,     0,   671,
     672,  1892,  1044,     0,     0,     0,     0,  1183,     0,     0,
       0,   414,     0,     0,     0,   415,   674,   675,     0,  1165,
       0,     0,     0,     0,     0,     0,  1452,  1909,     0,     0,
     416,     0,     0,     0,   417,  1458,  1496,   418,     0,  1461,
       0,     0,     0,     0,  1466,     0,     0,   414,     0,     0,
    1431,   415,  1472,   741,   742,  1474,     0,     0,     0,     0,
       0,     0,   419,     0,     0,     0,     0,   306,     0,     0,
    1183,     0,  1842,     0,   897,     0,     0,   416,     0,     0,
       0,   417,  1165,  1687,   418,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,  1506,     0,     0,
       0,     0,     0,     0,     0,  1517,  1518,  1519,     0,   419,
       0,     0,     0,   416,     0,     0,     0,   417,     0,  1691,
     418,  1872,     0,     0,  1532,     0,     0,  1534,     0,     0,
       0,     0,     0,     0,     0,     0,  1540,     0,     0,  1887,
       0,     0,     0,     0,     0,   419,     0,     0,  1183,     0,
       0,     0,     0,  1894,     0,  1896,     0,     0,     0,     0,
    1165,     0,     0,     0,     0,     0,     0,  1183,     0,     0,
       0,     0,     0,   745,   746,     0,     0,  1911,     0,  1165,
       0,   751,     0,   752,   753,   754,   755,   756,   757,   758,
     759,     0,     0,     0,   760,   761,   762,   763,   764,     0,
       0,     0,     0,  1600,     0,  1601,     0,     0,     0,     0,
       0,     0,  1607,     0,     0,     0,     0,     0,     0,   741,
     742,  1555,  1556,  1557,  1558,  1559,  1560,  1561,  1562,  1563,
    1564,  1565,  1568,  1569,  1572,  1573,  1574,  1575,  1576,  1577,
    1578,  1579,   837,   838,   839,   840,   841,   842,   843,   844,
       0,     0,     0,  1630,   780,   781,   782,     0,     0,     0,
       0,   845,     0,     0,     0,     0,     0,   783,   784,     0,
       0,  1649,     0,     0,     0,     0,     0,     0,   846,     0,
       0,     0,     0,     0,     0,     0,     0,     0,  1662,  1663,
     847,   848,   849,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,  1672,
       0,     0,     0,     0,     0,     0,  1675,  1676,     0,     0,
       0,     0,  1681,   850,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   743,   744,   745,
     746,   747,     0,     0,   748,   749,   750,   751,     0,   752,
     753,   754,   755,   756,   757,   758,   759,     0,     0,  1044,
     760,   761,   762,   763,   764,     0,   765,   766,     0,     0,
       0,     0,     0,     0,     0,  1193,     0,  1044,     0,     0,
       0,     0,     0,  1700,     0,     0,     0,  1701,     0,  1703,
     -88,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   741,   742,     0,     0,     0,     0,     0,     0,     0,
     897,  1720,  1721,  1722,  1723,   775,   776,   777,   778,   779,
     780,   781,   782,     0,     0,     0,     0,     0,     0,     0,
       0,  1732,     0,   783,   784,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,  1747,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,  1779,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,  1794,     0,  1193,     0,     0,  1797,
    1798,  1388,  1389,  1390,  1391,  1392,  1393,  1394,  1395,   743,
     744,   745,   746,   747,  1396,  1397,   748,   749,   750,   751,
    1398,   752,   753,   754,   755,   756,   757,   758,   759,  1399,
    1400,  1401,   760,   761,   762,   763,   764,  1402,   765,   766,
    1403,  1404,   767,     0,     0,     0,   768,   769,   770,  1405,
    1406,  1407,   771,     0,     0,     0,     0,     0,     0,  1834,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,  1193,     0,     0,     0,     0,     0,     0,
       0,     0,  1408,   772,     0,   773,   774,   775,   776,   777,
     778,   779,   780,   781,   782,     0,     0,     0,  1862,     0,
       0,     0,     0,     0,     0,   783,   784,     0,     0,     0,
       0,     0,     0,  1870,     0,     0,     0,     0,     0,     0,
       0,     0,  1875,     0,     0,  1841,     0,     0,     0,     0,
       0,     0,  1886,     0,     0,     0,  1193,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,  1900,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,  1149,     0,
       0,     0,   507,   508,     3,     0,  -122,  -107,  -107,     0,
    -119,     0,   509,   510,   511,   512,   513,     0,  1841,     0,
       0,     0,   514,  1150,   515,  1151,  1152,     0,   516,     0,
       0,     0,     0,     0,     0,  1153,   517,  1154,     0,  -124,
       0,  1155,   518,     0,  1193,   519,     0,     8,   520,  1156,
       0,  1157,   521,     0,     0,  1158,  1159,  1841,     0,     0,
       0,     0,  1160,  1193,     0,   523,   524,     0,   248,   249,
     250,     0,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   526,   527,   528,  1161,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   529,   530,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     531,     0,    58,     0,     0,     0,     0,     0,     0,     0,
     532,   533,   534,   535,   536,     0,   537,     0,   538,   539,
     540,     0,   541,   542,   543,   544,   545,   546,  1162,     0,
      13,   547,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   548,   549,   550,
       0,    14,     0,     0,   551,   552,     0,     0,     0,     0,
       0,     0,     0,   553,     0,   554,     0,   555,   556,    16,
    1163,  1164,  1149,     0,     0,     0,   507,   508,     3,     0,
    -122,  -107,  -107,     0,  -119,     0,   509,   510,   511,   512,
     513,     0,     0,     0,     0,     0,   514,  1150,   515,  1151,
    1152,     0,   516,     0,     0,     0,     0,     0,     0,  1153,
     517,  1154,     0,  -124,     0,  1155,   518,     0,     0,   519,
       0,     8,   520,  1156,     0,  1157,   521,     0,     0,  1158,
    1159,     0,     0,     0,     0,     0,  1160,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,  1161,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,     0,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,  1162,     0,    13,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,     0,     0,     0,     0,   553,     0,   554,
       0,   555,   556,    16,  1163,  -353,  1149,     0,     0,     0,
     507,   508,     3,     0,  -122,  -107,  -107,     0,  -119,     0,
     509,   510,   511,   512,   513,     0,     0,     0,     0,     0,
     514,  1150,   515,  1151,  1152,     0,   516,     0,     0,     0,
       0,     0,     0,  1153,   517,  1154,     0,  -124,     0,  1155,
     518,     0,     0,   519,     0,     8,   520,  1156,     0,  1157,
     521,     0,     0,  1158,  1159,     0,     0,     0,     0,     0,
    1160,     0,     0,   523,   524,     0,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     526,   527,   528,  1161,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   529,   530,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   531,     0,
      58,     0,     0,     0,     0,     0,     0,     0,   532,   533,
     534,   535,   536,     0,   537,     0,   538,   539,   540,     0,
     541,   542,   543,   544,   545,   546,  1162,     0,    13,   547,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   548,   549,   550,     0,    14,
       0,     0,   551,   552,     0,     0,     0,     0,     0,     0,
       0,   553,     0,   554,     0,   555,   556,    16,  1163,  -389,
    1149,     0,     0,     0,   507,   508,     3,     0,  -122,  -107,
    -107,     0,  -119,     0,   509,   510,   511,   512,   513,     0,
       0,     0,     0,     0,   514,  1150,   515,  1151,  1152,     0,
     516,     0,     0,     0,     0,     0,     0,  1153,   517,  1154,
       0,  -124,     0,  1155,   518,     0,     0,   519,     0,     8,
     520,  1156,     0,  1157,   521,     0,     0,  1158,  1159,     0,
       0,     0,     0,     0,  1160,     0,     0,   523,   524,     0,
     248,   249,   250,     0,   252,   253,   254,   255,   256,   525,
     258,   259,   260,   261,   262,   263,   264,   265,   266,   267,
     268,     0,   270,   271,   272,     0,     0,   275,   276,   277,
     278,   279,   280,   281,   282,   283,   284,   285,   286,   287,
     288,   289,   290,   291,   292,   293,   294,   295,   296,   297,
     298,   299,   300,   301,   526,   527,   528,  1161,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     529,   530,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   531,     0,    58,     0,     0,     0,     0,     0,
       0,     0,   532,   533,   534,   535,   536,     0,   537,     0,
     538,   539,   540,     0,   541,   542,   543,   544,   545,   546,
    1162,     0,    13,   547,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   548,
     549,   550,     0,    14,     0,     0,   551,   552,     0,     0,
       0,     0,     0,     0,     0,   553,     0,   554,     0,   555,
     556,    16,  1163,  -360,  1149,     0,     0,     0,   507,   508,
       3,     0,  -122,  -107,  -107,     0,  -119,     0,   509,   510,
     511,   512,   513,     0,     0,     0,     0,     0,   514,  1150,
     515,  1151,  1152,     0,   516,     0,     0,     0,     0,     0,
       0,  1153,   517,  1154,     0,  -124,     0,  1155,   518,     0,
       0,   519,     0,     8,   520,  1156,     0,  1157,   521,     0,
       0,  1158,  1159,     0,     0,     0,     0,     0,  1160,     0,
       0,   523,   524,     0,   248,   249,   250,     0,   252,   253,
     254,   255,   256,   525,   258,   259,   260,   261,   262,   263,
     264,   265,   266,   267,   268,     0,   270,   271,   272,     0,
       0,   275,   276,   277,   278,   279,   280,   281,   282,   283,
     284,   285,   286,   287,   288,   289,   290,   291,   292,   293,
     294,   295,   296,   297,   298,   299,   300,   301,   526,   527,
     528,  1161,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   529,   530,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   531,     0,    58,     0,
       0,     0,     0,     0,     0,     0,   532,   533,   534,   535,
     536,     0,   537,     0,   538,   539,   540,     0,   541,   542,
     543,   544,   545,   546,  1162,     0,    13,   547,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   548,   549,   550,     0,    14,     0,     0,
     551,   552,     0,     0,     0,     0,     0,     0,     0,   553,
       0,   554,     0,   555,   556,    16,  1163,  -365,  1149,     0,
       0,     0,   507,   508,     3,     0,  -122,  -107,  -107,     0,
    -119,     0,   509,   510,   511,   512,   513,     0,     0,     0,
       0,     0,   514,  1150,   515,  1151,  1152,     0,   516,     0,
       0,     0,     0,     0,     0,  1153,   517,  1154,     0,  -124,
       0,  1155,   518,     0,     0,   519,     0,     8,   520,  1156,
       0,  1157,   521,     0,     0,  1158,  1159,     0,     0,     0,
       0,     0,  1160,     0,     0,   523,   524,     0,   248,   249,
     250,     0,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   526,   527,   528,  1161,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   529,   530,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     531,     0,    58,     0,     0,     0,     0,     0,     0,     0,
     532,   533,   534,   535,   536,     0,   537,     0,   538,   539,
     540,     0,   541,   542,   543,   544,   545,   546,  1162,     0,
      13,   547,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   548,   549,   550,
       0,    14,     0,     0,   551,   552,     0,     0,     0,     0,
       0,     0,     0,   553,     0,   554,     0,   555,   556,    16,
    1163,  -350,  1149,     0,     0,     0,   507,   508,     3,     0,
    -122,  -107,  -107,     0,  -119,     0,   509,   510,   511,   512,
     513,     0,     0,     0,     0,     0,   514,  1150,   515,  1151,
    1152,     0,   516,     0,     0,     0,     0,     0,     0,  1153,
     517,  1154,     0,  -124,     0,  1155,   518,     0,     0,   519,
       0,     8,   520,  1156,     0,  1157,   521,     0,     0,  1158,
    1159,     0,     0,     0,     0,     0,  1160,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,  1161,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,     0,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,  1162,     0,    13,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,     0,     0,     0,     0,   553,     0,   554,
       0,   555,   556,    16,  1163,   -98,  1149,     0,     0,     0,
     507,   508,     3,     0,  -122,  -107,  -107,     0,  -119,     0,
     509,   510,   511,   512,   513,     0,     0,     0,     0,     0,
     514,  1150,   515,  1151,  1152,     0,   516,     0,     0,     0,
       0,     0,     0,  1153,   517,  1154,     0,  -124,     0,  1155,
     518,     0,     0,   519,     0,     8,   520,  1156,     0,  1157,
     521,     0,     0,  1158,  1159,     0,     0,     0,     0,     0,
    1160,     0,     0,   523,   524,     0,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     526,   527,   528,  1161,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   529,   530,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   531,     0,
      58,     0,     0,     0,     0,     0,     0,     0,   532,   533,
     534,   535,   536,     0,   537,     0,   538,   539,   540,     0,
     541,   542,   543,   544,   545,   546,  1162,     0,    13,   547,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   548,   549,   550,     0,    14,
       0,     0,   551,   552,     0,     0,     0,     0,     0,     0,
       0,   553,     0,   554,     0,   555,   556,    16,  1163,  -103,
     507,   508,     0,     0,     0,     0,     0,     0,     0,     0,
     509,   510,   511,   512,   513,     0,     0,     0,     0,     0,
     514,     0,   515,     0,     0,     0,   516,     0,     0,     0,
       0,     0,     0,     0,   517,     0,     0,     0,     0,     0,
     518,     0,     0,   519,     0,     0,   520,     0,     0,     0,
     521,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     522,     0,     0,   523,   524,   940,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     526,   527,   528,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   529,   530,     0,     0,
       0,     0,     0,     0,     0,   604,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   531,     0,
      58,     0,     0,     0,     0,     0,     0,     0,   532,   533,
     534,   535,   536,     0,   537,   724,   538,   539,   540,     0,
     541,   542,   543,   544,   545,   546,   725,     0,     0,   547,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   548,   549,   550,     0,    14,
       0,     0,   551,   552,     0,     0,     0,     0,     0,   507,
     508,   941,     0,   554,   942,   555,   556,   721,   557,   509,
     510,   511,   512,   513,     0,     0,     0,     0,     0,   514,
       0,   515,     0,     0,     0,   516,     0,     0,     0,     0,
       0,     0,     0,   517,     0,     0,     0,     0,     0,   518,
       0,     0,   519,   722,     0,   520,     0,     0,     0,   521,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   522,
       0,     0,   523,   524,     0,   248,   249,   250,     0,   252,
     253,   254,   255,   256,   525,   258,   259,   260,   261,   262,
     263,   264,   265,   266,   267,   268,     0,   270,   271,   272,
       0,     0,   275,   276,   277,   278,   279,   280,   281,   282,
     283,   284,   285,   286,   287,   288,   289,   290,   291,   292,
     293,   294,   295,   296,   297,   298,   299,   300,   301,   526,
     527,   528,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   529,   530,     0,     0,     0,
       0,     0,     0,     0,   604,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   531,     0,    58,
       0,     0,     0,     0,     0,     0,     0,   532,   533,   534,
     535,   536,     0,   537,   724,   538,   539,   540,     0,   541,
     542,   543,   544,   545,   546,   725,     0,     0,   547,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   548,   549,   550,     0,    14,     0,
       0,   551,   552,     0,     0,     0,     0,     0,   507,   508,
     553,     0,   554,     0,   555,   556,   721,   557,   509,   510,
     511,   512,   513,     0,     0,     0,     0,     0,   514,     0,
     515,     0,     0,     0,   516,     0,     0,     0,     0,     0,
       0,     0,   517,     0,     0,     0,     0,     0,   518,     0,
       0,   519,   722,     0,   520,     0,     0,     0,   521,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   522,     0,
       0,   523,   524,     0,   248,   249,   250,     0,   252,   253,
     254,   255,   256,   525,   258,   259,   260,   261,   262,   263,
     264,   265,   266,   267,   268,     0,   270,   271,   272,     0,
       0,   275,   276,   277,   278,   279,   280,   281,   282,   283,
     284,   285,   286,   287,   288,   289,   290,   291,   292,   293,
     294,   295,   296,   297,   298,   299,   300,   301,   526,   527,
     528,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   529,   530,     0,     0,     0,     0,
       0,     0,     0,   604,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   531,     0,    58,     0,
       0,     0,     0,     0,     0,     0,   532,   533,   534,   535,
     536,     0,   537,     0,   538,   539,   540,     0,   541,   542,
     543,   544,   545,   546,    59,     0,     0,   547,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   548,   549,   550,     0,    14,     0,     0,
     551,   552,     0,     0,     0,     0,     0,   507,   508,   553,
       0,   554,     0,   555,   556,     0,   557,   509,   510,   511,
     512,   513,     0,     0,     0,     0,     0,   514,     0,   515,
       0,     0,     0,   516,     0,     0,     0,     0,     0,     0,
       0,   517,     0,     0,     0,     0,     0,   518,     0,     0,
     519,     0,     0,   520,     0,     0,     0,   521,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   522,     0,     0,
     523,   524,  1083,   248,   249,   250,     0,   252,   253,   254,
     255,   256,   525,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,     0,   270,   271,   272,     0,     0,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,   526,   527,   528,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   529,   530,     0,     0,     0,     0,     0,
       0,     0,   604,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   531,     0,    58,     0,     0,
       0,     0,     0,     0,     0,   532,   533,   534,   535,   536,
       0,   537,   724,   538,   539,   540,     0,   541,   542,   543,
     544,   545,   546,   725,     0,     0,   547,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   548,   549,   550,     0,    14,     0,     0,   551,
     552,     0,     0,     0,     0,     0,   507,   508,   553,     0,
     554,     0,   555,   556,     0,   557,   509,   510,   511,   512,
     513,     0,     0,     0,     0,     0,   514,     0,   515,     0,
       0,     0,   516,     0,     0,     0,     0,     0,     0,     0,
     517,     0,     0,     0,     0,     0,   518,     0,     0,   519,
       0,     0,   520,     0,     0,     0,   521,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   522,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,   604,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,   724,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,   725,     0,     0,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,     0,     0,   507,   508,  1414,     0,   554,
    1415,   555,   556,     0,   557,   509,   510,   511,   512,   513,
       0,     0,     0,     0,     0,   514,     0,   515,     0,     0,
       0,   516,     0,     0,     0,     0,     0,     0,     0,   517,
       0,     0,     0,     0,     0,   518,     0,     0,   519,     0,
       0,   520,     0,     0,     0,   521,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   522,     0,     0,   523,   524,
       0,   248,   249,   250,     0,   252,   253,   254,   255,   256,
     525,   258,   259,   260,   261,   262,   263,   264,   265,   266,
     267,   268,     0,   270,   271,   272,     0,     0,   275,   276,
     277,   278,   279,   280,   281,   282,   283,   284,   285,   286,
     287,   288,   289,   290,   291,   292,   293,   294,   295,   296,
     297,   298,   299,   300,   301,   526,   527,   528,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   529,   530,     0,     0,     0,     0,     0,     0,     0,
     604,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   531,     0,    58,     0,     0,     0,     0,
       0,     0,     0,   532,   533,   534,   535,   536,     0,   537,
     724,   538,   539,   540,     0,   541,   542,   543,   544,   545,
     546,   725,     0,     0,   547,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     548,   549,   550,     0,    14,     0,     0,   551,   552,     0,
       0,     0,     0,     0,   507,   508,  1435,     0,   554,  1436,
     555,   556,     0,   557,   509,   510,   511,   512,   513,     0,
       0,     0,     0,     0,   514,     0,   515,     0,     0,     0,
     516,     0,     0,     0,     0,     0,     0,     0,   517,     0,
       0,     0,     0,     0,   518,     0,     0,   519,     0,     0,
     520,     0,     0,     0,   521,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   522,     0,     0,   523,   524,     0,
     248,   249,   250,     0,   252,   253,   254,   255,   256,   525,
     258,   259,   260,   261,   262,   263,   264,   265,   266,   267,
     268,     0,   270,   271,   272,     0,     0,   275,   276,   277,
     278,   279,   280,   281,   282,   283,   284,   285,   286,   287,
     288,   289,   290,   291,   292,   293,   294,   295,   296,   297,
     298,   299,   300,   301,   526,   527,   528,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     529,   530,     0,     0,     0,     0,     0,     0,     0,   604,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   531,     0,    58,     0,     0,     0,     0,     0,
       0,     0,   532,   533,   534,   535,   536,     0,   537,   724,
     538,   539,   540,     0,   541,   542,   543,   544,   545,   546,
     725,     0,     0,   547,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   548,
     549,   550,     0,    14,     0,     0,   551,   552,     0,     0,
       0,     0,     0,   507,   508,   553,     0,   554,     0,   555,
     556,     0,   557,   509,   510,   511,   512,   513,     0,     0,
       0,     0,     0,   514,     0,   515,     0,     0,     0,   516,
       0,     0,     0,     0,     0,     0,     0,   517,     0,     0,
       0,     0,     0,   518,     0,     0,   519,     0,     0,   520,
       0,     0,     0,   521,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   522,     0,     0,   523,   524,     0,   248,
     249,   250,     0,   252,   253,   254,   255,   256,   525,   258,
     259,   260,   261,   262,   263,   264,   265,   266,   267,   268,
       0,   270,   271,   272,     0,     0,   275,   276,   277,   278,
     279,   280,   281,   282,   283,   284,   285,   286,   287,   288,
     289,   290,   291,   292,   293,   294,   295,   296,   297,   298,
     299,   300,   301,   526,   527,   528,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   529,
     530,     0,     0,     0,     0,     0,     0,     0,   604,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   531,     0,    58,     0,     0,     0,     0,     0,     0,
       0,   532,   533,   534,   535,   536,     0,   537,     0,   538,
     539,   540,     0,   541,   542,   543,   544,   545,   546,    59,
       0,     0,   547,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   548,   549,
     550,     0,    14,     0,     0,   551,   552,     0,     0,     0,
       0,     0,   507,   508,   553,     0,   554,  1021,   555,   556,
       0,   557,   509,   510,   511,   512,   513,     0,     0,     0,
       0,     0,   514,     0,   515,     0,     0,     0,   516,     0,
       0,     0,     0,     0,     0,     0,   517,     0,     0,     0,
       0,     0,   518,     0,     0,   519,     0,     0,   520,     0,
       0,     0,   521,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   522,     0,     0,   523,   524,     0,   248,   249,
     250,     0,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   526,   527,   528,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   529,   530,
       0,     0,     0,     0,     0,     0,     0,  1043,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     531,     0,    58,     0,     0,     0,     0,     0,     0,     0,
     532,   533,   534,   535,   536,     0,   537,   724,   538,   539,
     540,     0,   541,   542,   543,   544,   545,   546,   725,     0,
       0,   547,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   548,   549,   550,
       0,    14,     0,     0,   551,   552,     0,     0,     0,     0,
       0,   507,   508,  1341,     0,   554,     0,   555,   556,     0,
     557,   509,   510,   511,   512,   513,     0,     0,     0,     0,
       0,   514,     0,   515,     0,     0,     0,   516,     0,     0,
       0,     0,     0,     0,     0,   517,     0,     0,     0,     0,
       0,   518,     0,     0,   519,     0,     0,   520,     0,     0,
       0,   521,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   522,     0,     0,   523,   524,     0,   248,   249,   250,
       0,   252,   253,   254,   255,   256,   525,   258,   259,   260,
     261,   262,   263,   264,   265,   266,   267,   268,     0,   270,
     271,   272,     0,     0,   275,   276,   277,   278,   279,   280,
     281,   282,   283,   284,   285,   286,   287,   288,   289,   290,
     291,   292,   293,   294,   295,   296,   297,   298,   299,   300,
     301,   526,   527,   528,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   529,   530,     0,
       0,     0,     0,     0,     0,     0,   604,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   531,
       0,    58,     0,     0,     0,     0,     0,     0,     0,   532,
     533,   534,   535,   536,     0,   537,     0,   538,   539,   540,
       0,   541,   542,   543,   544,   545,   546,    59,     0,     0,
     547,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   548,   549,   550,     0,
      14,     0,     0,   551,   552,     0,     0,     0,     0,     0,
     507,   508,   553,     0,   554,  1420,   555,   556,     0,   557,
     509,   510,   511,   512,   513,     0,     0,     0,     0,     0,
     514,     0,   515,     0,     0,     0,   516,     0,     0,     0,
       0,     0,     0,     0,   517,     0,     0,     0,     0,     0,
     518,     0,     0,   519,     0,     0,   520,     0,     0,     0,
     521,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     522,     0,     0,   523,   524,     0,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     526,   527,   528,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   529,   530,     0,     0,
       0,     0,     0,     0,     0,   604,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   531,     0,
      58,     0,     0,     0,     0,     0,     0,     0,   532,   533,
     534,   535,   536,     0,   537,     0,   538,   539,   540,     0,
     541,   542,   543,   544,   545,   546,    59,     0,     0,   547,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   548,   549,   550,     0,    14,
       0,     0,   551,   552,     0,     0,     0,     0,     0,   507,
     508,   553,     0,   554,  1442,   555,   556,     0,   557,   509,
     510,   511,   512,   513,     0,     0,     0,     0,     0,   514,
       0,   515,     0,     0,     0,   516,     0,     0,     0,     0,
       0,     0,     0,   517,     0,     0,     0,     0,     0,   518,
       0,     0,   519,     0,     0,   520,     0,     0,     0,   521,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   522,
       0,     0,   523,   524,     0,   248,   249,   250,     0,   252,
     253,   254,   255,   256,   525,   258,   259,   260,   261,   262,
     263,   264,   265,   266,   267,   268,     0,   270,   271,   272,
       0,     0,   275,   276,   277,   278,   279,   280,   281,   282,
     283,   284,   285,   286,   287,   288,   289,   290,   291,   292,
     293,   294,   295,   296,   297,   298,   299,   300,   301,   526,
     527,   528,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   529,   530,     0,     0,     0,
       0,     0,     0,     0,   604,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   531,     0,    58,
       0,     0,     0,     0,     0,     0,     0,   532,   533,   534,
     535,   536,     0,   537,     0,   538,   539,   540,     0,   541,
     542,   543,   544,   545,   546,    59,     0,     0,   547,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   548,   549,   550,     0,    14,     0,
       0,   551,   552,     0,     0,     0,     0,     0,   507,   508,
     553,     0,   554,  1502,   555,   556,     0,   557,   509,   510,
     511,   512,   513,     0,     0,     0,     0,     0,   514,     0,
     515,     0,     0,     0,   516,     0,     0,     0,     0,     0,
       0,     0,   517,     0,     0,     0,     0,     0,   518,     0,
       0,   519,     0,     0,   520,     0,     0,     0,   521,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   522,     0,
       0,   523,   524,     0,   248,   249,   250,     0,   252,   253,
     254,   255,   256,   525,   258,   259,   260,   261,   262,   263,
     264,   265,   266,   267,   268,     0,   270,   271,   272,     0,
       0,   275,   276,   277,   278,   279,   280,   281,   282,   283,
     284,   285,   286,   287,   288,   289,   290,   291,   292,   293,
     294,   295,   296,   297,   298,   299,   300,   301,   526,   527,
     528,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   529,   530,     0,     0,     0,     0,
       0,     0,     0,  1043,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   531,     0,    58,     0,
       0,     0,     0,     0,     0,     0,   532,   533,   534,   535,
     536,     0,   537,   724,   538,   539,   540,     0,   541,   542,
     543,   544,   545,   546,   725,     0,     0,   547,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   548,   549,   550,     0,    14,     0,     0,
     551,   552,     0,     0,     0,     0,     0,   507,   508,   553,
       0,   554,     0,   555,   556,     0,   557,   509,   510,   511,
     512,   513,     0,     0,     0,     0,     0,   514,     0,   515,
       0,     0,     0,   516,     0,     0,     0,     0,     0,     0,
       0,   517,     0,     0,     0,     0,     0,   518,     0,     0,
     519,     0,     0,   520,     0,     0,     0,   521,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   522,     0,     0,
     523,   524,     0,   248,   249,   250,     0,   252,   253,   254,
     255,   256,   525,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,     0,   270,   271,   272,     0,     0,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,   526,   527,   528,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   529,   530,     0,     0,     0,     0,     0,
       0,     0,   604,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   531,     0,    58,     0,     0,
       0,     0,     0,     0,     0,   532,   533,   534,   535,   536,
       0,   537,     0,   538,   539,   540,     0,   541,   542,   543,
     544,   545,   546,    59,     0,     0,   547,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   548,   549,   550,     0,    14,     0,     0,   551,
     552,     0,     0,     0,     0,     0,   507,   508,   553,     0,
     554,     0,   555,   556,     0,   557,   509,   510,   511,   512,
     513,     0,     0,     0,     0,     0,   514,     0,   515,     0,
       0,     0,   516,     0,     0,     0,     0,     0,     0,     0,
     517,     0,     0,     0,     0,     0,   518,     0,     0,   519,
       0,     0,   520,     0,     0,     0,   521,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   522,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,     0,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,    59,     0,     0,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,     0,     0,   507,   508,   553,   614,   554,
       0,   555,   556,     0,   557,   509,   510,   511,   512,   513,
       0,     0,     0,     0,     0,   514,     0,   515,     0,     0,
       0,   516,     0,     0,     0,     0,     0,     0,     0,   517,
       0,     0,     0,     0,     0,   518,     0,     0,   519,     0,
       0,   520,     0,     0,     0,   521,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   522,     0,     0,   523,   524,
       0,   248,   249,   250,     0,   252,   253,   254,   255,   256,
     525,   258,   259,   260,   261,   262,   263,   264,   265,   266,
     267,   268,     0,   270,   271,   272,     0,     0,   275,   276,
     277,   278,   279,   280,   281,   282,   283,   284,   285,   286,
     287,   288,   289,   290,   291,   292,   293,   294,   295,   296,
     297,   298,   299,   300,   301,   526,   527,   528,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   529,   530,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   531,     0,    58,     0,     0,     0,     0,
       0,     0,     0,   532,   533,   534,   535,   536,     0,   537,
       0,   538,   539,   540,     0,   541,   542,   543,   544,   545,
     546,    59,     0,     0,   547,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     548,   549,   550,     0,    14,     0,     0,   551,   552,     0,
       0,     0,     0,     0,   507,   508,   553,   815,   554,     0,
     555,   556,     0,   557,   509,   510,   511,   512,   513,     0,
       0,     0,     0,     0,   514,     0,   515,     0,     0,     0,
     516,     0,     0,     0,     0,     0,     0,     0,   517,     0,
       0,     0,     0,     0,   518,     0,     0,   519,     0,     0,
     520,     0,     0,     0,   521,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   522,     0,     0,   523,   524,     0,
     248,   249,   250,     0,   252,   253,   254,   255,   256,   525,
     258,   259,   260,   261,   262,   263,   264,   265,   266,   267,
     268,     0,   270,   271,   272,     0,     0,   275,   276,   277,
     278,   279,   280,   281,   282,   283,   284,   285,   286,   287,
     288,   289,   290,   291,   292,   293,   294,   295,   296,   297,
     298,   299,   300,   301,   526,   527,   528,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     529,   530,     0,     0,     0,     0,     0,     0,     0,  1043,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   531,     0,    58,     0,     0,     0,     0,     0,
       0,     0,   532,   533,   534,   535,   536,     0,   537,     0,
     538,   539,   540,     0,   541,   542,   543,   544,   545,   546,
      59,     0,     0,   547,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   548,
     549,   550,     0,    14,     0,     0,   551,   552,     0,     0,
       0,     0,     0,   507,   508,   553,     0,   554,     0,   555,
     556,  1136,   557,   509,   510,   511,   512,   513,     0,     0,
       0,     0,     0,   514,     0,   515,     0,     0,     0,   516,
       0,     0,     0,     0,     0,     0,     0,   517,     0,     0,
       0,     0,     0,   518,     0,     0,   519,     0,     0,   520,
       0,     0,     0,   521,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   522,     0,     0,   523,   524,     0,   248,
     249,   250,     0,   252,   253,   254,   255,   256,   525,   258,
     259,   260,   261,   262,   263,   264,   265,   266,   267,   268,
       0,   270,   271,   272,     0,     0,   275,   276,   277,   278,
     279,   280,   281,   282,   283,   284,   285,   286,   287,   288,
     289,   290,   291,   292,   293,   294,   295,   296,   297,   298,
     299,   300,   301,   526,   527,   528,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   529,
     530,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   531,     0,    58,     0,     0,     0,     0,     0,     0,
       0,   532,   533,   534,   535,   536,     0,   537,     0,   538,
     539,   540,     0,   541,   542,   543,   544,   545,   546,    59,
       0,     0,   547,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   548,   549,
     550,     0,    14,     0,     0,   551,   552,     0,     0,     0,
       0,     0,   507,   508,   553,     0,   554,     0,   555,   556,
       0,   557,   509,   510,   511,   512,   513,     0,     0,     0,
       0,     0,   514,     0,   515,     0,     0,     0,   516,     0,
       0,     0,     0,     0,     0,     0,   517,     0,     0,     0,
       0,     0,   518,     0,     0,   519,     0,     0,   520,     0,
       0,     0,   521,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   522,     0,     0,   523,   524,     0,   248,   249,
     250,     0,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   526,   527,   528,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   529,   530,
       0,     0,     0,     0,     0,     0,     0,  1351,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     531,     0,    58,     0,     0,     0,     0,     0,     0,     0,
     532,   533,   534,   535,   536,     0,   537,     0,   538,   539,
     540,     0,   541,   542,   543,   544,   545,   546,    59,     0,
       0,   547,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   548,   549,   550,
       0,    14,     0,     0,   551,   552,     0,     0,     0,     0,
       0,   507,   508,   553,     0,   554,     0,   555,   556,     0,
     557,   509,   510,   511,   512,   513,     0,     0,     0,     0,
       0,   514,     0,   515,     0,     0,     0,   516,     0,     0,
       0,     0,     0,     0,     0,   517,     0,     0,     0,     0,
       0,   518,     0,     0,   519,     0,     0,   520,     0,     0,
       0,   521,     0,     0,     0,     0,     0,  1354,     0,     0,
       0,   522,     0,     0,   523,   524,     0,   248,   249,   250,
       0,   252,   253,   254,   255,   256,   525,   258,   259,   260,
     261,   262,   263,   264,   265,   266,   267,   268,     0,   270,
     271,   272,     0,     0,   275,   276,   277,   278,   279,   280,
     281,   282,   283,   284,   285,   286,   287,   288,   289,   290,
     291,   292,   293,   294,   295,   296,   297,   298,   299,   300,
     301,   526,   527,   528,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   529,   530,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   531,
       0,    58,     0,     0,     0,     0,     0,     0,     0,   532,
     533,   534,   535,   536,     0,   537,     0,   538,   539,   540,
       0,   541,   542,   543,   544,   545,   546,    59,     0,     0,
     547,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   548,   549,   550,     0,
      14,     0,     0,   551,   552,     0,     0,     0,     0,     0,
     507,   508,   553,     0,   554,     0,   555,   556,     0,   557,
     509,   510,   511,   512,   513,     0,     0,     0,     0,     0,
     514,     0,   515,     0,     0,     0,   516,     0,     0,     0,
       0,     0,     0,     0,   517,     0,     0,     0,     0,     0,
     518,     0,     0,   519,     0,     0,   520,     0,     0,     0,
     521,     0,     0,  1360,     0,     0,     0,     0,     0,     0,
     522,     0,     0,   523,   524,     0,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
     526,   527,   528,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   529,   530,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   531,     0,
      58,     0,     0,     0,     0,     0,     0,     0,   532,   533,
     534,   535,   536,     0,   537,     0,   538,   539,   540,     0,
     541,   542,   543,   544,   545,   546,    59,     0,     0,   547,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   548,   549,   550,     0,    14,
       0,     0,   551,   552,     0,     0,     0,     0,     0,   507,
     508,   553,     0,   554,     0,   555,   556,     0,   557,   509,
     510,   511,   512,   513,     0,     0,     0,     0,     0,   514,
       0,   515,     0,     0,     0,   516,     0,     0,     0,     0,
       0,     0,     0,   517,     0,     0,     0,     0,     0,   518,
       0,     0,   519,     0,     0,   520,     0,     0,     0,   521,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   522,
       0,     0,   523,   524,     0,   248,   249,   250,     0,   252,
     253,   254,   255,   256,   525,   258,   259,   260,   261,   262,
     263,   264,   265,   266,   267,   268,     0,   270,   271,   272,
       0,     0,   275,   276,   277,   278,   279,   280,   281,   282,
     283,   284,   285,   286,   287,   288,   289,   290,   291,   292,
     293,   294,   295,   296,   297,   298,   299,   300,   301,   526,
     527,   528,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   529,   530,     0,     0,     0,
       0,     0,     0,     0,  1363,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   531,     0,    58,
       0,     0,     0,     0,     0,     0,     0,   532,   533,   534,
     535,   536,     0,   537,     0,   538,   539,   540,     0,   541,
     542,   543,   544,   545,   546,    59,     0,     0,   547,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   548,   549,   550,     0,    14,     0,
       0,   551,   552,     0,     0,     0,     0,     0,   507,   508,
     553,     0,   554,     0,   555,   556,     0,   557,   509,   510,
     511,   512,   513,     0,     0,     0,     0,     0,   514,     0,
     515,     0,     0,     0,   516,     0,     0,     0,     0,     0,
       0,     0,   517,     0,     0,     0,     0,     0,   518,     0,
       0,   519,     0,     0,   520,     0,     0,     0,   521,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   522,     0,
       0,   523,   524,     0,   248,   249,   250,     0,   252,   253,
     254,   255,   256,   525,   258,   259,   260,   261,   262,   263,
     264,   265,   266,   267,   268,     0,   270,   271,   272,     0,
       0,   275,   276,   277,   278,   279,   280,   281,   282,   283,
     284,   285,   286,   287,   288,   289,   290,   291,   292,   293,
     294,   295,   296,   297,   298,   299,   300,   301,   526,   527,
     528,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   529,   530,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   531,     0,    58,     0,
       0,     0,     0,     0,     0,     0,   532,   533,   534,   535,
     536,     0,   537,     0,   538,   539,   540,     0,   541,   542,
     543,   544,   545,   546,    59,     0,     0,   547,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   548,   549,   550,     0,    14,     0,     0,
     551,   552,     0,     0,     0,     0,     0,   507,   508,   553,
       0,   554,  1648,   555,   556,     0,   557,   509,   510,   511,
     512,   513,     0,     0,     0,     0,     0,   514,     0,   515,
       0,     0,     0,   516,     0,     0,     0,     0,     0,     0,
       0,   517,     0,     0,     0,     0,     0,   518,     0,     0,
     519,     0,     0,   520,     0,     0,     0,   521,  1680,     0,
       0,     0,     0,     0,     0,     0,     0,   522,     0,     0,
     523,   524,     0,   248,   249,   250,     0,   252,   253,   254,
     255,   256,   525,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,     0,   270,   271,   272,     0,     0,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,   526,   527,   528,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   529,   530,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   531,     0,    58,     0,     0,
       0,     0,     0,     0,     0,   532,   533,   534,   535,   536,
       0,   537,     0,   538,   539,   540,     0,   541,   542,   543,
     544,   545,   546,    59,     0,     0,   547,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   548,   549,   550,     0,    14,     0,     0,   551,
     552,     0,     0,     0,     0,     0,   507,   508,   553,     0,
     554,     0,   555,   556,     0,   557,   509,   510,   511,   512,
     513,     0,     0,     0,     0,     0,   514,     0,   515,     0,
       0,     0,   516,     0,     0,     0,     0,     0,     0,     0,
     517,     0,     0,     0,     0,     0,   518,     0,     0,   519,
       0,     0,   520,     0,     0,     0,   521,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   522,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,     0,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,    59,     0,     0,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,     0,     0,   507,   508,   553,     0,   554,
       0,   555,   556,     0,   557,   509,   510,   511,   512,   513,
       0,     0,     0,     0,     0,   514,  1150,   515,  1151,     0,
       0,   516,     0,     0,     0,     0,     0,     0,     0,   517,
       0,     0,     0,     0,     0,   518,     0,     0,   519,     0,
       0,   520,  1156,     0,     0,   521,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   522,     0,     0,   523,   524,
       0,   248,   249,   250,     0,   252,   253,   254,   255,   256,
     525,   258,   259,   260,   261,   262,   263,   264,   265,   266,
     267,   268,     0,   270,   271,   272,     0,     0,   275,   276,
     277,   278,   279,   280,   281,   282,   283,   284,   285,   286,
     287,   288,   289,   290,   291,   292,   293,   294,   295,   296,
     297,   298,   299,   300,   301,   526,   527,   528,  1161,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   529,   530,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   531,     0,    58,     0,     0,     0,     0,
       0,     0,     0,   532,   533,   534,   535,   536,     0,   537,
       0,   538,   539,   540,     0,   541,   542,   543,   544,   545,
     546,    59,     0,     0,   547,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     548,   549,   550,     0,    14,     0,     0,   551,   552,     0,
       0,     0,   507,   508,     0,     0,   553,     0,   554,     0,
     555,   556,   509,   510,   511,   512,   513,     0,     0,     0,
       0,     0,   514,     0,   515,     0,     0,     0,   516,     0,
       0,     0,     0,     0,     0,     0,   517,     0,     0,     0,
       0,     0,   518,     0,     0,   519,     0,     0,   520,     0,
       0,     0,   521,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   522,     0,     0,   523,   524,     0,   248,   249,
     250,     0,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   526,   527,   528,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   529,   530,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     531,     0,    58,     0,     0,     0,     0,     0,     0,     0,
     532,   533,   534,   535,   536,     0,   537,     0,   538,   539,
     540,   715,   541,   542,   543,   544,   545,   546,    59,     0,
       0,   547,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   548,   549,   550,
       0,    14,     0,     0,   551,   552,     0,     0,     0,   507,
     508,     0,     0,   553,     0,   554,     0,   555,   556,   509,
     510,   511,   512,   513,     0,     0,     0,     0,     0,   514,
       0,   515,     0,     0,     0,   516,     0,     0,     0,     0,
       0,     0,     0,   517,     0,     0,     0,     0,     0,   518,
       0,     0,   519,     0,     0,   520,     0,     0,     0,   521,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   522,
       0,     0,   523,   524,     0,   248,   249,   250,     0,   252,
     253,   254,   255,   256,   525,   258,   259,   260,   261,   262,
     263,   264,   265,   266,   267,   268,     0,   270,   271,   272,
       0,     0,   275,   276,   277,   278,   279,   280,   281,   282,
     283,   284,   285,   286,   287,   288,   289,   290,   291,   292,
     293,   294,   295,   296,   297,   298,   299,   300,   301,   526,
     527,   528,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   529,   530,     0,     0,     0,
       0,     0,     0,     0,   861,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   531,     0,    58,
       0,     0,     0,     0,     0,     0,     0,   532,   533,   534,
     535,   536,     0,   537,     0,   538,   539,   540,     0,   541,
     542,   543,   544,   545,   546,    59,     0,     0,   547,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   548,   549,   550,     0,    14,     0,
       0,   551,   552,     0,     0,     0,   507,   508,     0,     0,
     553,     0,   554,     0,   555,   556,   509,   510,   511,   512,
     513,     0,     0,  1000,     0,     0,   514,     0,   515,     0,
       0,     0,   516,     0,     0,     0,     0,     0,     0,     0,
     517,     0,     0,     0,     0,     0,   518,     0,     0,   519,
       0,     0,   520,     0,     0,     0,   521,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   522,     0,     0,   523,
     524,     0,   248,   249,   250,     0,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   526,   527,   528,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   529,   530,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   531,     0,    58,     0,     0,     0,
       0,     0,     0,     0,   532,   533,   534,   535,   536,     0,
     537,     0,   538,   539,   540,     0,   541,   542,   543,   544,
     545,   546,    59,     0,     0,   547,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   548,   549,   550,     0,    14,     0,     0,   551,   552,
       0,     0,     0,   507,   508,     0,     0,   553,     0,   554,
       0,   555,   556,   509,   510,   511,   512,   513,     0,     0,
       0,     0,     0,   514,     0,   515,     0,     0,     0,   516,
       0,     0,     0,     0,     0,     0,     0,   517,     0,     0,
       0,     0,     0,   518,     0,     0,   519,     0,     0,   520,
       0,     0,     0,   521,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   522,     0,     0,   523,   524,     0,   248,
     249,   250,     0,   252,   253,   254,   255,   256,   525,   258,
     259,   260,   261,   262,   263,   264,   265,   266,   267,   268,
       0,   270,   271,   272,     0,     0,   275,   276,   277,   278,
     279,   280,   281,   282,   283,   284,   285,   286,   287,   288,
     289,   290,   291,   292,   293,   294,   295,   296,   297,   298,
     299,   300,   301,   526,   527,   528,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   529,
     530,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   531,     0,    58,     0,     0,     0,     0,     0,     0,
       0,   532,   533,   534,   535,   536,     0,   537,     0,   538,
     539,   540,     0,   541,   542,   543,   544,   545,   546,    59,
       0,   242,   547,     0,     0,     0,     0,   243,     0,     0,
       0,   741,   742,   244,     0,     0,     0,     0,   548,   549,
     550,     0,    14,   245,     0,   551,   552,     0,     0,     0,
       0,   246,     0,     0,   553,     0,   554,     0,   555,   556,
       0,     0,     0,     0,     0,     0,   247,     0,     0,     0,
       0,     0,     0,   248,   249,   250,   251,   252,   253,   254,
     255,   256,   257,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,   269,   270,   271,   272,   273,   274,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,   302,   303,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   743,
     744,   745,   746,   747,     0,     0,   748,   749,   750,   751,
       0,   752,   753,   754,   755,   756,   757,   758,   759,     0,
       0,     0,   760,   761,   762,   763,   764,    58,   765,   766,
       0,     0,     0,     0,     0,     0,     0,   741,   742,     0,
     304,     0,     0,     0,     0,     0,   242,     0,     0,     0,
       0,     0,   243,    59,     0,     0,     0,     0,   244,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   245,     0,
       0,     0,     0,     0,     0,     0,   246,     0,   776,   777,
     778,   779,   780,   781,   782,     0,     0,     0,     0,     0,
       0,   247,   305,     0,     0,   783,   784,   617,   248,   249,
     250,   251,   252,   253,   254,   255,   256,   257,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,   269,
     270,   271,   272,   273,   274,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,   302,   303,     0,   743,   744,   745,   746,   747,
       0,     0,   748,   749,   750,   751,     0,   752,   753,   754,
     755,   756,   757,   758,   759,     0,     0,     0,   760,   761,
     762,   763,   764,     0,   765,   766,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,    58,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   304,   741,   742,     0,   242,
       0,     0,     0,     0,     0,   243,     0,     0,   797,     0,
      13,   244,   774,   775,   776,   777,   778,   779,   780,   781,
     782,   245,     0,     0,     0,     0,     0,     0,     0,   246,
       0,   783,   784,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   247,     0,     0,   305,     0,    16,
       0,   248,   249,   250,   251,   252,   253,   254,   255,   256,
     257,   258,   259,   260,   261,   262,   263,   264,   265,   266,
     267,   268,   269,   270,   271,   272,   273,   274,   275,   276,
     277,   278,   279,   280,   281,   282,   283,   284,   285,   286,
     287,   288,   289,   290,   291,   292,   293,   294,   295,   296,
     297,   298,   299,   300,   301,   302,   303,     0,     0,     0,
       0,     0,     0,     0,   743,   744,   745,   746,   747,     0,
       0,   748,     0,     0,   751,     0,   752,   753,   754,   755,
     756,   757,   758,   759,     0,     0,     0,   760,   761,   762,
     763,   764,     0,   765,   766,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,    58,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   304,     0,
     242,     0,     0,   437,   438,     0,   243,     0,     0,     0,
       0,    59,   244,     0,     0,     0,     0,     0,     0,     0,
     439,     0,   245,   776,   777,   778,   779,   780,   781,   782,
     246,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     783,   784,     0,     0,     0,   247,     0,     0,     0,     0,
     305,     0,   248,   249,   250,   251,   252,   253,   254,   255,
     256,   257,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,   269,   270,   271,   272,   273,   274,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,   302,   303,   741,   742,
       0,     0,     0,   440,   441,   442,   443,   444,   445,   446,
     447,   448,   449,   450,   451,   452,   453,   454,   455,   456,
     457,     0,   458,   459,   460,   461,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   462,
     463,   464,   465,   466,     0,     0,    58,     0,   467,   468,
     469,   470,   471,   472,   473,     0,     0,     0,     0,   304,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   797,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   474,   475,     0,   476,   477,   478,
     479,   480,   481,   482,   483,   484,   485,   741,   742,   486,
     487,     0,     0,     0,     0,     0,     0,   488,   489,     0,
       0,   305,     0,     0,     0,     0,   743,   744,   745,   746,
     747,     0,     0,   748,   749,   750,   751,     0,   752,   753,
     754,   755,   756,   757,   758,   759,     0,     0,     0,   760,
     761,   762,   763,   764,     0,   765,   766,     0,     0,   767,
       0,     0,     0,   768,   769,   770,     0,     0,     0,   771,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   741,   742,
     772,  1217,   773,   774,   775,   776,   777,   778,   779,   780,
     781,   782,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   783,   784,     0,   743,   744,   745,   746,   747,
       0,     0,   748,   749,   750,   751,     0,   752,   753,   754,
     755,   756,   757,   758,   759,     0,     0,     0,   760,   761,
     762,   763,   764,     0,   765,   766,     0,     0,   767,     0,
       0,     0,   768,   769,   770,     0,     0,     0,   771,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   741,
     742,     0,     0,     0,     0,     0,     0,     0,     0,   772,
       0,   773,   774,   775,   776,   777,   778,   779,   780,   781,
     782,     0,     0,     0,     0,     0,   743,   744,   745,   746,
     747,   783,   784,   748,   749,   750,   751,     0,   752,   753,
     754,   755,   756,   757,   758,   759,     0,     0,     0,   760,
     761,   762,   763,   764,     0,   765,   766,     0,     0,  -977,
       0,     0,     0,   768,   769,   770,     0,     0,     0,  -977,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     741,   742,     0,     0,     0,     0,     0,     0,     0,     0,
     772,     0,   773,   774,   775,   776,   777,   778,   779,   780,
     781,   782,     0,     0,     0,     0,     0,   743,   744,   745,
     746,   747,   783,   784,   748,   749,   750,   751,     0,   752,
     753,   754,   755,   756,   757,   758,   759,     0,     0,     0,
     760,   761,   762,   763,   764,     0,   765,   766,     0,     0,
       0,     0,     0,     0,   768,   769,   770,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   741,   742,     0,     0,     0,     0,     0,     0,     0,
       0,   772,     0,   773,   774,   775,   776,   777,   778,   779,
     780,   781,   782,     0,     0,     0,     0,     0,   743,   744,
     745,   746,   747,   783,   784,   748,   749,   750,   751,     0,
     752,   753,   754,   755,   756,   757,   758,   759,     0,     0,
       0,   760,   761,   762,   763,   764,     0,   765,   766,     0,
       0,     0,     0,     0,     0,   768,     0,   770,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   741,   742,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   773,   774,   775,   776,   777,   778,
     779,   780,   781,   782,     0,     0,     0,     0,     0,   743,
     744,   745,   746,   747,   783,   784,   748,   749,   750,   751,
       0,   752,   753,   754,   755,   756,   757,   758,   759,     0,
       0,     0,   760,   761,   762,   763,   764,     0,   765,   766,
       0,     0,     0,     0,     0,     0,   768,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     741,   742,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   773,   774,   775,   776,   777,
     778,   779,   780,   781,   782,     0,     0,     0,     0,     0,
     743,   744,   745,   746,   747,   783,   784,   748,   749,   750,
     751,     0,   752,   753,   754,   755,   756,   757,   758,   759,
       0,     0,     0,   760,   761,   762,   763,   764,     0,   765,
     766,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   773,   774,   775,   776,
     777,   778,   779,   780,   781,   782,     0,     0,   743,   744,
     745,   746,     0,     0,     0,     0,   783,   784,   751,     0,
     752,   753,   754,   755,   756,   757,   758,   759,     0,     0,
       0,   760,   761,   762,   763,   764,     0,   765,   766,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   950,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   778,
     779,   780,   781,   782,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   783,   784,   248,   249,   250,   954,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
       0,   248,   249,   250,     0,   252,   253,   254,   255,   256,
     525,   258,   259,   260,   261,   262,   263,   264,   265,   266,
     267,   268,     0,   270,   271,   272,     0,     0,   275,   276,
     277,   278,   279,   280,   281,   282,   283,   284,   285,   286,
     287,   288,   289,   290,   291,   292,   293,   294,   295,   296,
     297,   298,   299,   300,   301,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,   951,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   952,     0,     0,     0,
     976,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
     955,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   956,   248,   249,   250,   980,   252,   253,   254,   255,
     256,   525,   258,   259,   260,   261,   262,   263,   264,   265,
     266,   267,   268,     0,   270,   271,   272,     0,     0,   275,
     276,   277,   278,   279,   280,   281,   282,   283,   284,   285,
     286,   287,   288,   289,   290,   291,   292,   293,   294,   295,
     296,   297,   298,   299,   300,   301,     0,   248,   249,   250,
       0,   252,   253,   254,   255,   256,   525,   258,   259,   260,
     261,   262,   263,   264,   265,   266,   267,   268,     0,   270,
     271,   272,     0,     0,   275,   276,   277,   278,   279,   280,
     281,   282,   283,   284,   285,   286,   287,   288,   289,   290,
     291,   292,   293,   294,   295,   296,   297,   298,   299,   300,
     301,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,   977,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,   978,     0,     0,     0,   984,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,   981,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   982,   248,   249,
     250,  1213,   252,   253,   254,   255,   256,   525,   258,   259,
     260,   261,   262,   263,   264,   265,   266,   267,   268,     0,
     270,   271,   272,     0,     0,   275,   276,   277,   278,   279,
     280,   281,   282,   283,   284,   285,   286,   287,   288,   289,
     290,   291,   292,   293,   294,   295,   296,   297,   298,   299,
     300,   301,     0,   248,   249,   250,     0,   252,   253,   254,
     255,   256,   525,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,     0,   270,   271,   272,     0,     0,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,   985,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   986,     0,
       0,     0,     0,     0,     0,     0,     0,     0,   326,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,  1214,     0,   327,     0,   328,     0,   329,   330,
     331,   332,   333,  1215,   334,   335,   336,   337,   338,   339,
     340,   341,   342,   343,   344,     0,   345,   346,   347,     0,
       0,   348,   349,   350,   351,   352,   353,   354,   355,   356,
     357,   358,   359,   360,   361,   362,   363,   364,   365,   366,
     367,   368,   369,   370,   371,   372,   373,   374,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   375,   376,   248,   249,   250,     0,
     252,   253,   254,   255,   256,   525,   258,   259,   260,   261,
     262,   263,   264,   265,   266,   267,   268,     0,   270,   271,
     272,     0,     0,   275,   276,   277,   278,   279,   280,   281,
     282,   283,   284,   285,   286,   287,   288,   289,   290,   291,
     292,   293,   294,   295,   296,   297,   298,   299,   300,   301,
       0,     0,     0,     0,   377,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,  1012,  1013,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,  1014,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,  1015,     0,     0,     0,
       0,     0,     0,     0,     0,   327,     0,   328,     0,   329,
     330,   331,   332,   333,     0,   334,   335,   336,   337,   338,
     339,   340,   341,   342,   343,   344,     0,   345,   346,   347,
    1016,  1017,   348,   349,   350,   351,   352,   353,   354,   355,
     356,   357,   358,   359,   360,   361,   362,   363,   364,   365,
     366,   367,   368,   369,   370,   371,   372,   373,   374,   327,
       0,   328,     0,   329,   330,   331,   332,   333,     0,   334,
     335,   336,   337,   338,   339,   340,   341,   342,   343,   344,
       0,   345,   346,   347,     0,     0,   348,   349,   350,   351,
     352,   353,   354,   355,   356,   357,   358,   359,   360,   361,
     362,   363,   364,   365,   366,   367,   368,   369,   370,   371,
     372,   373,   374,     0,   327,     0,   328,     0,   329,   330,
     331,   332,   333,     0,   334,   335,   336,   337,   338,   339,
     340,   341,   342,   343,   344,   623,   345,   346,   347,     0,
       0,   348,   349,   350,   351,   352,   353,   354,   355,   356,
     357,   358,   359,   360,   361,   362,   363,   364,   365,   366,
     367,   368,   369,   370,   371,   372,   373,   374,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   625,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,   823
};

static const yytype_int16 yycheck[] =
{
       1,    14,    15,   410,   106,    45,   154,   155,  1129,   650,
     726,   727,   554,   181,  1061,   654,   620,   863,   621,    20,
      21,    22,  1301,  1531,   662,   511,   511,   941,   730,    83,
      20,    20,  1152,   422,   792,     8,   794,   592,   796,   594,
       5,   596,   909,    22,   949,  1250,  1047,   912,    88,    50,
      51,    64,    65,    66,  1055,  1500,     5,     6,    20,   601,
      20,    19,    33,   437,   438,  1554,    33,    40,  1802,  1802,
       8,   172,   175,   149,   149,  1742,    25,     0,    57,    19,
      20,   212,    31,   150,     7,  1802,     8,  1802,  1135,    46,
     806,  1802,   192,     7,   107,   108,   109,   110,   138,   139,
     167,   141,   190,   149,   218,   184,  1494,    30,   175,    32,
     241,    34,   501,   201,    36,   174,   149,    40,  1513,    68,
      69,   174,   201,    96,   238,  1727,   218,    50,   187,    69,
     173,  1865,  1865,    56,   187,    34,    50,    62,   214,   214,
     243,   683,   243,   219,   219,   212,   238,   149,  1865,   174,
    1865,   174,   694,   201,  1865,   697,  1551,    80,    96,   238,
     125,   126,   238,   238,    63,   803,    15,    16,   214,   807,
    1904,  1904,   129,   227,    96,   212,   125,   126,  1686,   895,
     239,   214,   898,    15,    16,   887,   219,  1904,   730,  1904,
    1792,   907,   240,  1904,   910,  1684,   218,   240,   241,   212,
     243,   213,   125,   126,   241,   238,   211,  1652,  1113,   212,
    1712,   236,   214,    57,  1335,   238,   238,   219,   386,    63,
     243,   211,   211,  1725,  1091,   226,   175,  1092,   241,  1143,
     203,   130,   380,   872,  1901,   383,   238,   242,   940,   387,
    1628,  1629,  1362,   785,   223,  1450,   217,   150,  1915,   211,
     217,   211,   201,   218,  1255,   629,   235,  1645,   896,  1647,
     218,   201,  1263,   236,   167,   236,   211,   166,   150,   218,
     218,   244,   184,   238,   245,   203,   175,   203,  1780,  1781,
     203,   767,   767,   203,  1331,  1199,   190,   236,   190,   201,
     238,   422,   305,   211,   243,   684,   203,   201,   201,   201,
     201,   224,   201,   214,   176,   177,   178,   218,  1222,   212,
     238,   700,   201,   236,   217,   150,   242,   175,   244,   242,
     150,   239,   242,   150,   173,   150,   238,  1715,  1716,   228,
     212,   238,   167,   215,   388,   239,   238,   167,  1726,   238,
     167,   214,   167,   192,   193,   887,   195,   196,   197,   198,
     211,   499,   201,   150,   214,   204,   214,   217,  1637,  1117,
     192,   193,   917,   195,   196,   197,   198,   239,  1814,   201,
     501,   220,   204,   504,   505,   506,   150,   212,   239,  1499,
    1888,  1083,   212,    33,   182,   212,   175,   212,   220,   238,
    1148,   149,   947,   167,   152,   153,   154,   155,   156,   157,
     176,  1039,   178,   201,    21,    22,   211,  1853,   211,   422,
      60,    61,   203,  1533,   211,   212,   201,   214,  1465,   204,
     217,   211,  1138,   211,   215,   223,   224,  1341,   182,   219,
     201,  1035,   203,  1072,   239,  1038,   239,   235,   212,   152,
     153,   154,   155,   156,   157,  1049,   184,   201,  1051,  1087,
     175,   242,   242,   238,   211,   211,   587,   588,    33,   211,
     591,   238,   593,   201,   595,   203,   597,   504,   505,   506,
     224,   242,   603,   184,  1112,   211,   201,   235,   236,   130,
     237,   235,   871,   239,   211,    60,    61,   239,   501,   620,
     201,   504,   505,   506,   192,   884,   885,   147,   511,   512,
    1414,   151,   211,   239,   242,   894,   244,   638,   639,    47,
     237,   900,   901,   902,   211,   904,   211,   906,   531,   908,
    1366,  1435,   235,   236,   141,   142,   211,   916,   201,    67,
     239,   211,   149,   211,   151,   152,   153,   154,   155,   156,
     157,   158,   239,   182,   239,   162,   163,   164,   165,   166,
     587,   588,   237,   684,   591,   211,   593,  1678,   595,   239,
     223,   239,   201,   213,    33,   223,   603,   217,   175,   700,
     220,   211,   147,   201,   587,   588,   151,   184,   591,   175,
     593,   729,   595,   239,   597,   224,   211,   211,   184,   190,
     603,    60,    61,   189,   201,   245,   235,   236,   211,   239,
     201,   638,   639,   202,   203,   201,   211,   620,   201,   211,
     741,   742,   211,   211,   239,   239,   215,  1664,   235,   236,
      33,   201,   218,   201,   237,   638,   639,   202,   203,   760,
     761,   762,   645,   764,   239,   211,   211,   239,   213,  1194,
     211,   239,   217,   242,   219,   220,   201,    60,    61,   202,
     203,  1409,   783,   654,   190,   211,   184,  1199,   211,   218,
    1298,  1203,   205,   239,   203,   201,   219,   242,   239,   211,
     245,   684,  1586,   201,   805,   202,   203,   211,   147,   238,
    1222,   150,   151,   239,   211,  1227,   211,   700,  1808,   242,
    1604,  1834,   219,   202,   203,  1541,    33,   239,   167,   202,
     203,  1090,   211,   202,   211,   239,   211,  1096,   211,   211,
     219,   184,   211,   130,   239,   242,   219,   243,   731,  1862,
     202,   203,  1111,    60,    61,  1845,  1846,   215,   201,   211,
     237,   219,   237,   242,   147,   237,   201,   219,   151,   242,
     871,   202,   203,   212,   213,    64,    65,    66,   217,   184,
     211,   220,   883,   884,   885,   886,   190,   130,   219,   890,
     242,   190,   218,   894,   218,  1885,   201,   201,   805,   900,
     901,   902,   201,   904,    57,   906,   245,   908,   909,  1321,
      63,   242,   238,   223,   238,   916,  1328,   235,   107,   108,
     109,   110,   805,   223,   201,   235,    57,  1711,  1712,   239,
     213,   201,    63,  1717,   217,   235,   219,   220,   202,   203,
     147,  1725,    12,  1727,   151,   190,   237,   211,   819,    79,
     821,   202,   203,    23,    24,   219,   201,   215,   202,   203,
     211,   219,   245,   190,    94,   201,  1682,   211,   219,    99,
     212,   101,    21,    22,   201,   219,   883,   214,   242,   886,
     201,   202,   228,   890,   201,   202,    57,   205,   871,  1773,
     211,   242,    63,   176,   211,   203,  1780,  1781,   242,  1000,
     883,   884,   885,   886,   875,   215,   213,   890,  1792,   219,
     217,   894,   219,   220,   192,   193,   194,   900,   901,   902,
     198,   904,    57,   906,   201,   908,   909,   174,    63,    66,
     397,    57,  1033,   916,  1035,  1036,    57,    63,   245,   212,
     407,  1042,  1398,  1398,  1400,  1400,   211,   202,  1049,   214,
      75,  1767,   217,   420,    79,   192,   193,   194,    57,   174,
     211,   198,   214,   214,    63,   948,   217,   129,    93,    94,
     218,  1855,   201,    98,    99,   100,   101,   948,   569,   570,
     215,   572,   573,   215,   219,     5,     6,   219,   238,  1090,
    1091,   218,   141,   142,   215,  1096,   238,    33,   219,   218,
     149,   218,  1514,   152,   153,   154,   155,   156,   157,   570,
    1111,   572,   573,   162,   163,   164,   165,   166,   215,   215,
     242,   243,   219,   219,    60,    61,  1033,   215,   215,  1036,
     215,   219,   219,   215,   219,  1042,   238,   219,  1724,   215,
      33,   218,  1160,   219,   205,   206,   207,   208,   205,   206,
    1033,  1410,  1035,  1036,   176,   177,   178,    10,    11,  1042,
    1373,  1374,  1878,   218,  1423,   218,  1049,    60,    61,    33,
     218,   205,   206,   207,   205,   206,   207,   218,  1049,   218,
    1051,   209,   210,  1066,   236,   215,   235,   236,   202,  1775,
      35,  1907,   243,    33,    35,  1066,    60,    61,   855,   856,
     857,  1072,   238,  1074,    55,    56,    57,  1090,  1091,   201,
     243,   147,   201,  1096,   150,   151,   218,   236,   201,   243,
      60,    61,   529,   530,   237,   243,    22,   201,  1111,   237,
    1642,   167,   214,   201,   218,   238,   236,   604,   218,  1277,
    1751,   548,   549,   550,   551,   552,   218,   218,   218,   616,
     238,   218,   218,  1665,   147,   218,   201,   238,   151,   238,
     238,   238,   238,   238,   219,   238,    43,   203,  1269,   211,
     239,    13,   219,   238,   218,   239,   212,   213,   239,   239,
     237,   217,   238,   147,   220,   237,  1157,   151,   242,   239,
     238,   658,   238,   218,   218,  1166,  1167,   218,  1316,   238,
     238,    33,  1811,   238,   237,   211,   242,   147,  1179,   245,
     238,   151,   239,  1184,  1185,  1186,  1187,  1188,   685,   686,
     213,  1192,     4,   690,   217,   692,   219,   220,    60,    61,
     201,   201,  1350,   214,   641,   237,   201,    33,   201,   201,
    1849,   708,   709,   710,   711,   712,   713,   201,  1386,   213,
     211,   239,   245,   217,   239,   219,   220,   239,  1635,   239,
     239,   239,  1269,   239,    60,    61,   239,   239,   218,   238,
     218,   239,   239,   213,     1,    43,    43,   217,   238,   219,
     220,   245,   238,   238,   218,   237,  1269,   754,   218,   238,
     757,   758,   238,  1805,   238,   238,   238,   218,   237,   237,
     237,    33,   238,   238,   219,   245,   238,   238,   219,  1410,
     238,  1412,  1283,   238,   219,   147,   239,   784,   212,   151,
     212,    33,  1423,   239,  1425,   238,  1427,   239,    60,    61,
     238,   214,   239,   239,    43,   239,   743,   744,   239,   238,
     747,   748,   749,   750,   811,   752,   239,   238,    60,    61,
      33,   147,   759,   239,   239,   151,   763,   764,   765,   766,
     767,   768,   769,   770,   771,   772,   773,   774,   775,   776,
     777,   778,   779,   780,   781,   782,   239,    60,    61,   239,
     238,   213,   201,   239,   851,   217,   238,   219,   220,   238,
     244,   239,   243,   201,   201,   192,    10,    13,     9,    42,
      66,   868,   218,   238,   238,  1412,   237,   874,   238,   237,
     201,   201,   238,   245,   201,   147,   201,   213,  1425,   151,
    1427,   217,   889,   219,   220,   201,   244,  1410,   239,  1412,
     244,   244,   238,    33,  1535,   147,   201,   209,   219,   151,
    1423,   201,  1425,   201,  1427,   239,   201,   914,   915,   245,
     238,  1810,    21,    22,   861,   201,   201,    14,   925,   212,
      60,    61,  1580,   930,   147,   932,   214,   934,   151,   212,
     192,   212,   939,  1545,   238,   238,   238,   243,   239,    43,
     239,   213,   239,   239,   238,   217,    37,   219,   220,   239,
     239,   212,   239,    33,    67,   239,   219,   239,  1599,   238,
    1471,   213,   239,  1474,   244,   217,   244,   219,   220,   239,
     238,    33,   238,   245,   239,    70,   201,  1500,  1619,   238,
      60,    61,   238,   238,   238,   238,    43,   238,  1535,   239,
     213,   238,   238,   245,   217,   238,   219,   220,    60,    61,
     239,   948,   201,   238,   238,   201,  1013,   147,   239,   239,
    1017,   151,  1535,   239,   205,   239,   238,   238,   238,  1542,
     238,   238,   245,   239,   201,   239,   239,   242,   239,    33,
     239,  1542,   141,   142,   244,   239,  1043,   239,   239,   239,
     149,   239,   151,   152,   153,   154,   155,   156,   157,   158,
     243,   239,  1599,   162,   163,   164,   165,   166,   131,   132,
     133,   134,   135,   136,   137,   138,  1073,   147,   239,   239,
      33,   151,  1619,   213,   239,   239,  1599,   217,   239,   219,
     220,   244,   242,    12,   239,   147,  1744,   211,   211,   151,
    1097,  1749,   239,   239,   167,   239,  1619,    60,    61,   242,
     239,   239,   239,   239,   239,   245,   179,   180,   181,   242,
     244,   220,   221,   222,   223,   224,   238,    33,   239,  1066,
     239,    53,   237,   243,   238,   237,   235,   236,   244,  1652,
    1680,   239,   243,   213,   244,    82,  1143,   217,   244,   219,
     220,   244,   714,  1150,    60,    61,  1153,     1,  1806,  1807,
    1673,   213,  1159,    33,  1161,   217,  1183,   219,   220,    85,
    1914,   821,  1673,  1912,   821,   245,   237,  1067,  1374,  1810,
     805,  1276,   731,  1684,     1,  1771,  1529,   735,  1707,  1710,
      60,    61,  1622,   245,   147,  1772,    54,  1263,   151,  1196,
    1772,  1198,  1055,  1200,  1705,  1202,  1055,  1204,   325,   257,
     511,  1208,   511,  1210,    -1,  1212,    -1,    -1,  1866,    -1,
      -1,    -1,   685,    -1,  1221,  1873,    -1,    -1,    -1,   511,
     511,  1879,  1229,    -1,    -1,    -1,    -1,  1750,    -1,    -1,
      -1,   147,    -1,    -1,    -1,   151,   511,   511,    -1,  1750,
      -1,    -1,    -1,    -1,    -1,    -1,  1253,  1905,    -1,    -1,
     213,    -1,    -1,    -1,   217,  1262,   219,   220,    -1,  1266,
      -1,    -1,    -1,    -1,  1271,    -1,    -1,   147,    -1,    -1,
    1217,   151,  1279,    21,    22,  1282,    -1,    -1,    -1,    -1,
      -1,    -1,   245,    -1,    -1,    -1,    -1,  1810,    -1,    -1,
    1813,    -1,  1803,    -1,  1301,    -1,    -1,   213,    -1,    -1,
      -1,   217,  1813,   219,   220,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,  1324,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,  1332,  1333,  1334,    -1,   245,
      -1,    -1,    -1,   213,    -1,    -1,    -1,   217,    -1,   219,
     220,  1852,    -1,    -1,  1351,    -1,    -1,  1354,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,  1363,    -1,    -1,  1870,
      -1,    -1,    -1,    -1,    -1,   245,    -1,    -1,  1891,    -1,
      -1,    -1,    -1,  1884,    -1,  1886,    -1,    -1,    -1,    -1,
    1891,    -1,    -1,    -1,    -1,    -1,    -1,  1910,    -1,    -1,
      -1,    -1,    -1,   141,   142,    -1,    -1,  1908,    -1,  1910,
      -1,   149,    -1,   151,   152,   153,   154,   155,   156,   157,
     158,    -1,    -1,    -1,   162,   163,   164,   165,   166,    -1,
      -1,    -1,    -1,  1430,    -1,  1432,    -1,    -1,    -1,    -1,
      -1,    -1,  1439,    -1,    -1,    -1,    -1,    -1,    -1,    21,
      22,  1388,  1389,  1390,  1391,  1392,  1393,  1394,  1395,  1396,
    1397,  1398,  1399,  1400,  1401,  1402,  1403,  1404,  1405,  1406,
    1407,  1408,   131,   132,   133,   134,   135,   136,   137,   138,
      -1,    -1,    -1,  1480,   222,   223,   224,    -1,    -1,    -1,
      -1,   150,    -1,    -1,    -1,    -1,    -1,   235,   236,    -1,
      -1,  1498,    -1,    -1,    -1,    -1,    -1,    -1,   167,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,  1515,  1516,
     179,   180,   181,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,  1536,
      -1,    -1,    -1,    -1,    -1,    -1,  1543,  1544,    -1,    -1,
      -1,    -1,  1549,   212,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   139,   140,   141,
     142,   143,    -1,    -1,   146,   147,   148,   149,    -1,   151,
     152,   153,   154,   155,   156,   157,   158,    -1,    -1,  1586,
     162,   163,   164,   165,   166,    -1,   168,   169,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,  1542,    -1,  1604,    -1,    -1,
      -1,    -1,    -1,  1610,    -1,    -1,    -1,  1614,    -1,  1616,
      10,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    21,    22,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
    1637,  1638,  1639,  1640,  1641,   217,   218,   219,   220,   221,
     222,   223,   224,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,  1658,    -1,   235,   236,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,  1679,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,  1714,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,  1731,    -1,  1673,    -1,    -1,  1736,
    1737,   131,   132,   133,   134,   135,   136,   137,   138,   139,
     140,   141,   142,   143,   144,   145,   146,   147,   148,   149,
     150,   151,   152,   153,   154,   155,   156,   157,   158,   159,
     160,   161,   162,   163,   164,   165,   166,   167,   168,   169,
     170,   171,   172,    -1,    -1,    -1,   176,   177,   178,   179,
     180,   181,   182,    -1,    -1,    -1,    -1,    -1,    -1,  1796,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,  1750,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   212,   213,    -1,   215,   216,   217,   218,   219,
     220,   221,   222,   223,   224,    -1,    -1,    -1,  1835,    -1,
      -1,    -1,    -1,    -1,    -1,   235,   236,    -1,    -1,    -1,
      -1,    -1,    -1,  1850,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,  1859,    -1,    -1,  1802,    -1,    -1,    -1,    -1,
      -1,    -1,  1869,    -1,    -1,    -1,  1813,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,  1893,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,     1,    -1,
      -1,    -1,     5,     6,     7,    -1,     9,    10,    11,    -1,
      13,    -1,    15,    16,    17,    18,    19,    -1,  1865,    -1,
      -1,    -1,    25,    26,    27,    28,    29,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    38,    39,    40,    -1,    42,
      -1,    44,    45,    -1,  1891,    48,    -1,    50,    51,    52,
      -1,    54,    55,    -1,    -1,    58,    59,  1904,    -1,    -1,
      -1,    -1,    65,  1910,    -1,    68,    69,    -1,    71,    72,
      73,    -1,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   127,   128,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     183,   184,   185,   186,   187,    -1,   189,    -1,   191,   192,
     193,    -1,   195,   196,   197,   198,   199,   200,   201,    -1,
     203,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,
      -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   236,    -1,   238,    -1,   240,   241,   242,
     243,   244,     1,    -1,    -1,    -1,     5,     6,     7,    -1,
       9,    10,    11,    -1,    13,    -1,    15,    16,    17,    18,
      19,    -1,    -1,    -1,    -1,    -1,    25,    26,    27,    28,
      29,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    38,
      39,    40,    -1,    42,    -1,    44,    45,    -1,    -1,    48,
      -1,    50,    51,    52,    -1,    54,    55,    -1,    -1,    58,
      59,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,   128,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,    -1,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,   203,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   236,    -1,   238,
      -1,   240,   241,   242,   243,   244,     1,    -1,    -1,    -1,
       5,     6,     7,    -1,     9,    10,    11,    -1,    13,    -1,
      15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,
      25,    26,    27,    28,    29,    -1,    31,    -1,    -1,    -1,
      -1,    -1,    -1,    38,    39,    40,    -1,    42,    -1,    44,
      45,    -1,    -1,    48,    -1,    50,    51,    52,    -1,    54,
      55,    -1,    -1,    58,    59,    -1,    -1,    -1,    -1,    -1,
      65,    -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,   128,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,
     175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,
     185,   186,   187,    -1,   189,    -1,   191,   192,   193,    -1,
     195,   196,   197,   198,   199,   200,   201,    -1,   203,   204,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,
      -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   236,    -1,   238,    -1,   240,   241,   242,   243,   244,
       1,    -1,    -1,    -1,     5,     6,     7,    -1,     9,    10,
      11,    -1,    13,    -1,    15,    16,    17,    18,    19,    -1,
      -1,    -1,    -1,    -1,    25,    26,    27,    28,    29,    -1,
      31,    -1,    -1,    -1,    -1,    -1,    -1,    38,    39,    40,
      -1,    42,    -1,    44,    45,    -1,    -1,    48,    -1,    50,
      51,    52,    -1,    54,    55,    -1,    -1,    58,    59,    -1,
      -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,
      71,    72,    73,    -1,    75,    76,    77,    78,    79,    80,
      81,    82,    83,    84,    85,    86,    87,    88,    89,    90,
      91,    -1,    93,    94,    95,    -1,    -1,    98,    99,   100,
     101,   102,   103,   104,   105,   106,   107,   108,   109,   110,
     111,   112,   113,   114,   115,   116,   117,   118,   119,   120,
     121,   122,   123,   124,   125,   126,   127,   128,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   183,   184,   185,   186,   187,    -1,   189,    -1,
     191,   192,   193,    -1,   195,   196,   197,   198,   199,   200,
     201,    -1,   203,   204,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,
     221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   236,    -1,   238,    -1,   240,
     241,   242,   243,   244,     1,    -1,    -1,    -1,     5,     6,
       7,    -1,     9,    10,    11,    -1,    13,    -1,    15,    16,
      17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,    26,
      27,    28,    29,    -1,    31,    -1,    -1,    -1,    -1,    -1,
      -1,    38,    39,    40,    -1,    42,    -1,    44,    45,    -1,
      -1,    48,    -1,    50,    51,    52,    -1,    54,    55,    -1,
      -1,    58,    59,    -1,    -1,    -1,    -1,    -1,    65,    -1,
      -1,    68,    69,    -1,    71,    72,    73,    -1,    75,    76,
      77,    78,    79,    80,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    -1,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,   125,   126,
     127,   128,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,
     187,    -1,   189,    -1,   191,   192,   193,    -1,   195,   196,
     197,   198,   199,   200,   201,    -1,   203,   204,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,
     227,   228,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   236,
      -1,   238,    -1,   240,   241,   242,   243,   244,     1,    -1,
      -1,    -1,     5,     6,     7,    -1,     9,    10,    11,    -1,
      13,    -1,    15,    16,    17,    18,    19,    -1,    -1,    -1,
      -1,    -1,    25,    26,    27,    28,    29,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    38,    39,    40,    -1,    42,
      -1,    44,    45,    -1,    -1,    48,    -1,    50,    51,    52,
      -1,    54,    55,    -1,    -1,    58,    59,    -1,    -1,    -1,
      -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,
      73,    -1,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   127,   128,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     183,   184,   185,   186,   187,    -1,   189,    -1,   191,   192,
     193,    -1,   195,   196,   197,   198,   199,   200,   201,    -1,
     203,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,
      -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   236,    -1,   238,    -1,   240,   241,   242,
     243,   244,     1,    -1,    -1,    -1,     5,     6,     7,    -1,
       9,    10,    11,    -1,    13,    -1,    15,    16,    17,    18,
      19,    -1,    -1,    -1,    -1,    -1,    25,    26,    27,    28,
      29,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    38,
      39,    40,    -1,    42,    -1,    44,    45,    -1,    -1,    48,
      -1,    50,    51,    52,    -1,    54,    55,    -1,    -1,    58,
      59,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,   128,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,    -1,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,   203,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   236,    -1,   238,
      -1,   240,   241,   242,   243,   244,     1,    -1,    -1,    -1,
       5,     6,     7,    -1,     9,    10,    11,    -1,    13,    -1,
      15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,
      25,    26,    27,    28,    29,    -1,    31,    -1,    -1,    -1,
      -1,    -1,    -1,    38,    39,    40,    -1,    42,    -1,    44,
      45,    -1,    -1,    48,    -1,    50,    51,    52,    -1,    54,
      55,    -1,    -1,    58,    59,    -1,    -1,    -1,    -1,    -1,
      65,    -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,   128,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,
     175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,
     185,   186,   187,    -1,   189,    -1,   191,   192,   193,    -1,
     195,   196,   197,   198,   199,   200,   201,    -1,   203,   204,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,
      -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   236,    -1,   238,    -1,   240,   241,   242,   243,   244,
       5,     6,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,
      25,    -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,
      45,    -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,
      55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      65,    -1,    -1,    68,    69,    70,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,
     175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,
     185,   186,   187,    -1,   189,   190,   191,   192,   193,    -1,
     195,   196,   197,   198,   199,   200,   201,    -1,    -1,   204,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,
      -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,
       6,   236,    -1,   238,   239,   240,   241,    13,   243,    15,
      16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,
      -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,
      -1,    -1,    48,    49,    -1,    51,    -1,    -1,    -1,    55,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,
      -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,    75,
      76,    77,    78,    79,    80,    81,    82,    83,    84,    85,
      86,    87,    88,    89,    90,    91,    -1,    93,    94,    95,
      -1,    -1,    98,    99,   100,   101,   102,   103,   104,   105,
     106,   107,   108,   109,   110,   111,   112,   113,   114,   115,
     116,   117,   118,   119,   120,   121,   122,   123,   124,   125,
     126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,
     186,   187,    -1,   189,   190,   191,   192,   193,    -1,   195,
     196,   197,   198,   199,   200,   201,    -1,    -1,   204,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,
      -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,
     236,    -1,   238,    -1,   240,   241,    13,   243,    15,    16,
      17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,
      27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,
      -1,    48,    49,    -1,    51,    -1,    -1,    -1,    55,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,
      -1,    68,    69,    -1,    71,    72,    73,    -1,    75,    76,
      77,    78,    79,    80,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    -1,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,   125,   126,
     127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,
     187,    -1,   189,    -1,   191,   192,   193,    -1,   195,   196,
     197,   198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,
     227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,
      -1,   238,    -1,   240,   241,    -1,   243,    15,    16,    17,
      18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,
      -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,
      48,    -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,
      68,    69,    70,    71,    72,    73,    -1,    75,    76,    77,
      78,    79,    80,    81,    82,    83,    84,    85,    86,    87,
      88,    89,    90,    91,    -1,    93,    94,    95,    -1,    -1,
      98,    99,   100,   101,   102,   103,   104,   105,   106,   107,
     108,   109,   110,   111,   112,   113,   114,   115,   116,   117,
     118,   119,   120,   121,   122,   123,   124,   125,   126,   127,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,
      -1,   189,   190,   191,   192,   193,    -1,   195,   196,   197,
     198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,
     228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,    -1,
     238,    -1,   240,   241,    -1,   243,    15,    16,    17,    18,
      19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,    -1,
      -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,
      -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   150,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,   190,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,    -1,    -1,     5,     6,   236,    -1,   238,
     239,   240,   241,    -1,   243,    15,    16,    17,    18,    19,
      -1,    -1,    -1,    -1,    -1,    25,    -1,    27,    -1,    -1,
      -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,
      -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,    -1,
      -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,
      -1,    71,    72,    73,    -1,    75,    76,    77,    78,    79,
      80,    81,    82,    83,    84,    85,    86,    87,    88,    89,
      90,    91,    -1,    93,    94,    95,    -1,    -1,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,   125,   126,   127,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     150,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,   189,
     190,   191,   192,   193,    -1,   195,   196,   197,   198,   199,
     200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     220,   221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,
      -1,    -1,    -1,    -1,     5,     6,   236,    -1,   238,   239,
     240,   241,    -1,   243,    15,    16,    17,    18,    19,    -1,
      -1,    -1,    -1,    -1,    25,    -1,    27,    -1,    -1,    -1,
      31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,
      -1,    -1,    -1,    -1,    45,    -1,    -1,    48,    -1,    -1,
      51,    -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,
      71,    72,    73,    -1,    75,    76,    77,    78,    79,    80,
      81,    82,    83,    84,    85,    86,    87,    88,    89,    90,
      91,    -1,    93,    94,    95,    -1,    -1,    98,    99,   100,
     101,   102,   103,   104,   105,   106,   107,   108,   109,   110,
     111,   112,   113,   114,   115,   116,   117,   118,   119,   120,
     121,   122,   123,   124,   125,   126,   127,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   150,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   183,   184,   185,   186,   187,    -1,   189,   190,
     191,   192,   193,    -1,   195,   196,   197,   198,   199,   200,
     201,    -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,
     221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,    -1,
      -1,    -1,    -1,     5,     6,   236,    -1,   238,    -1,   240,
     241,    -1,   243,    15,    16,    17,    18,    19,    -1,    -1,
      -1,    -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,
      -1,    -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,
      -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,
      72,    73,    -1,    75,    76,    77,    78,    79,    80,    81,
      82,    83,    84,    85,    86,    87,    88,    89,    90,    91,
      -1,    93,    94,    95,    -1,    -1,    98,    99,   100,   101,
     102,   103,   104,   105,   106,   107,   108,   109,   110,   111,
     112,   113,   114,   115,   116,   117,   118,   119,   120,   121,
     122,   123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,
     142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   150,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   183,   184,   185,   186,   187,    -1,   189,    -1,   191,
     192,   193,    -1,   195,   196,   197,   198,   199,   200,   201,
      -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,
     222,    -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,
      -1,    -1,     5,     6,   236,    -1,   238,   239,   240,   241,
      -1,   243,    15,    16,    17,    18,    19,    -1,    -1,    -1,
      -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,
      -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,    -1,
      -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,
      73,    -1,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   150,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     183,   184,   185,   186,   187,    -1,   189,   190,   191,   192,
     193,    -1,   195,   196,   197,   198,   199,   200,   201,    -1,
      -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,
      -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,
      -1,     5,     6,   236,    -1,   238,    -1,   240,   241,    -1,
     243,    15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,
      -1,    25,    -1,    27,    -1,    -1,    -1,    31,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,
      -1,    45,    -1,    -1,    48,    -1,    -1,    51,    -1,    -1,
      -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,    73,
      -1,    75,    76,    77,    78,    79,    80,    81,    82,    83,
      84,    85,    86,    87,    88,    89,    90,    91,    -1,    93,
      94,    95,    -1,    -1,    98,    99,   100,   101,   102,   103,
     104,   105,   106,   107,   108,   109,   110,   111,   112,   113,
     114,   115,   116,   117,   118,   119,   120,   121,   122,   123,
     124,   125,   126,   127,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,
      -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,
     184,   185,   186,   187,    -1,   189,    -1,   191,   192,   193,
      -1,   195,   196,   197,   198,   199,   200,   201,    -1,    -1,
     204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,
     224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,
       5,     6,   236,    -1,   238,   239,   240,   241,    -1,   243,
      15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,
      25,    -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,
      45,    -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,
      55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      65,    -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,
     175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,
     185,   186,   187,    -1,   189,    -1,   191,   192,   193,    -1,
     195,   196,   197,   198,   199,   200,   201,    -1,    -1,   204,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,
      -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,
       6,   236,    -1,   238,   239,   240,   241,    -1,   243,    15,
      16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,
      -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,
      -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,    55,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,
      -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,    75,
      76,    77,    78,    79,    80,    81,    82,    83,    84,    85,
      86,    87,    88,    89,    90,    91,    -1,    93,    94,    95,
      -1,    -1,    98,    99,   100,   101,   102,   103,   104,   105,
     106,   107,   108,   109,   110,   111,   112,   113,   114,   115,
     116,   117,   118,   119,   120,   121,   122,   123,   124,   125,
     126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,
     186,   187,    -1,   189,    -1,   191,   192,   193,    -1,   195,
     196,   197,   198,   199,   200,   201,    -1,    -1,   204,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,
      -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,
     236,    -1,   238,   239,   240,   241,    -1,   243,    15,    16,
      17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,
      27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,
      -1,    48,    -1,    -1,    51,    -1,    -1,    -1,    55,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,
      -1,    68,    69,    -1,    71,    72,    73,    -1,    75,    76,
      77,    78,    79,    80,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    -1,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,   125,   126,
     127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,
     187,    -1,   189,   190,   191,   192,   193,    -1,   195,   196,
     197,   198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,
     227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,
      -1,   238,    -1,   240,   241,    -1,   243,    15,    16,    17,
      18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,
      -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,
      48,    -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,
      68,    69,    -1,    71,    72,    73,    -1,    75,    76,    77,
      78,    79,    80,    81,    82,    83,    84,    85,    86,    87,
      88,    89,    90,    91,    -1,    93,    94,    95,    -1,    -1,
      98,    99,   100,   101,   102,   103,   104,   105,   106,   107,
     108,   109,   110,   111,   112,   113,   114,   115,   116,   117,
     118,   119,   120,   121,   122,   123,   124,   125,   126,   127,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,
      -1,   189,    -1,   191,   192,   193,    -1,   195,   196,   197,
     198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,
     228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,    -1,
     238,    -1,   240,   241,    -1,   243,    15,    16,    17,    18,
      19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,    -1,
      -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,
      -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,    -1,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,    -1,    -1,     5,     6,   236,   237,   238,
      -1,   240,   241,    -1,   243,    15,    16,    17,    18,    19,
      -1,    -1,    -1,    -1,    -1,    25,    -1,    27,    -1,    -1,
      -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,
      -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,    -1,
      -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,
      -1,    71,    72,    73,    -1,    75,    76,    77,    78,    79,
      80,    81,    82,    83,    84,    85,    86,    87,    88,    89,
      90,    91,    -1,    93,    94,    95,    -1,    -1,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,   125,   126,   127,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,   189,
      -1,   191,   192,   193,    -1,   195,   196,   197,   198,   199,
     200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     220,   221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,
      -1,    -1,    -1,    -1,     5,     6,   236,   237,   238,    -1,
     240,   241,    -1,   243,    15,    16,    17,    18,    19,    -1,
      -1,    -1,    -1,    -1,    25,    -1,    27,    -1,    -1,    -1,
      31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,
      -1,    -1,    -1,    -1,    45,    -1,    -1,    48,    -1,    -1,
      51,    -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,
      71,    72,    73,    -1,    75,    76,    77,    78,    79,    80,
      81,    82,    83,    84,    85,    86,    87,    88,    89,    90,
      91,    -1,    93,    94,    95,    -1,    -1,    98,    99,   100,
     101,   102,   103,   104,   105,   106,   107,   108,   109,   110,
     111,   112,   113,   114,   115,   116,   117,   118,   119,   120,
     121,   122,   123,   124,   125,   126,   127,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   150,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   183,   184,   185,   186,   187,    -1,   189,    -1,
     191,   192,   193,    -1,   195,   196,   197,   198,   199,   200,
     201,    -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,
     221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,    -1,
      -1,    -1,    -1,     5,     6,   236,    -1,   238,    -1,   240,
     241,    13,   243,    15,    16,    17,    18,    19,    -1,    -1,
      -1,    -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,
      -1,    -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,
      -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,
      72,    73,    -1,    75,    76,    77,    78,    79,    80,    81,
      82,    83,    84,    85,    86,    87,    88,    89,    90,    91,
      -1,    93,    94,    95,    -1,    -1,    98,    99,   100,   101,
     102,   103,   104,   105,   106,   107,   108,   109,   110,   111,
     112,   113,   114,   115,   116,   117,   118,   119,   120,   121,
     122,   123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,
     142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   183,   184,   185,   186,   187,    -1,   189,    -1,   191,
     192,   193,    -1,   195,   196,   197,   198,   199,   200,   201,
      -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,
     222,    -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,
      -1,    -1,     5,     6,   236,    -1,   238,    -1,   240,   241,
      -1,   243,    15,    16,    17,    18,    19,    -1,    -1,    -1,
      -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,
      -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,    -1,
      -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,
      73,    -1,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   150,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     183,   184,   185,   186,   187,    -1,   189,    -1,   191,   192,
     193,    -1,   195,   196,   197,   198,   199,   200,   201,    -1,
      -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,
      -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,
      -1,     5,     6,   236,    -1,   238,    -1,   240,   241,    -1,
     243,    15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,
      -1,    25,    -1,    27,    -1,    -1,    -1,    31,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,
      -1,    45,    -1,    -1,    48,    -1,    -1,    51,    -1,    -1,
      -1,    55,    -1,    -1,    -1,    -1,    -1,    61,    -1,    -1,
      -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,    73,
      -1,    75,    76,    77,    78,    79,    80,    81,    82,    83,
      84,    85,    86,    87,    88,    89,    90,    91,    -1,    93,
      94,    95,    -1,    -1,    98,    99,   100,   101,   102,   103,
     104,   105,   106,   107,   108,   109,   110,   111,   112,   113,
     114,   115,   116,   117,   118,   119,   120,   121,   122,   123,
     124,   125,   126,   127,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,
      -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,
     184,   185,   186,   187,    -1,   189,    -1,   191,   192,   193,
      -1,   195,   196,   197,   198,   199,   200,   201,    -1,    -1,
     204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,
     224,    -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,
       5,     6,   236,    -1,   238,    -1,   240,   241,    -1,   243,
      15,    16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,
      25,    -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,
      45,    -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,
      55,    -1,    -1,    58,    -1,    -1,    -1,    -1,    -1,    -1,
      65,    -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,
     175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,
     185,   186,   187,    -1,   189,    -1,   191,   192,   193,    -1,
     195,   196,   197,   198,   199,   200,   201,    -1,    -1,   204,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,
      -1,    -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,
       6,   236,    -1,   238,    -1,   240,   241,    -1,   243,    15,
      16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,
      -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,
      -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,    55,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,
      -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,    75,
      76,    77,    78,    79,    80,    81,    82,    83,    84,    85,
      86,    87,    88,    89,    90,    91,    -1,    93,    94,    95,
      -1,    -1,    98,    99,   100,   101,   102,   103,   104,   105,
     106,   107,   108,   109,   110,   111,   112,   113,   114,   115,
     116,   117,   118,   119,   120,   121,   122,   123,   124,   125,
     126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,
     186,   187,    -1,   189,    -1,   191,   192,   193,    -1,   195,
     196,   197,   198,   199,   200,   201,    -1,    -1,   204,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,
      -1,   227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,
     236,    -1,   238,    -1,   240,   241,    -1,   243,    15,    16,
      17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,
      27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,
      -1,    48,    -1,    -1,    51,    -1,    -1,    -1,    55,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,
      -1,    68,    69,    -1,    71,    72,    73,    -1,    75,    76,
      77,    78,    79,    80,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    -1,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,   125,   126,
     127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,
     187,    -1,   189,    -1,   191,   192,   193,    -1,   195,   196,
     197,   198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,
     227,   228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,
      -1,   238,   239,   240,   241,    -1,   243,    15,    16,    17,
      18,    19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,
      -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,
      48,    -1,    -1,    51,    -1,    -1,    -1,    55,    56,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,
      68,    69,    -1,    71,    72,    73,    -1,    75,    76,    77,
      78,    79,    80,    81,    82,    83,    84,    85,    86,    87,
      88,    89,    90,    91,    -1,    93,    94,    95,    -1,    -1,
      98,    99,   100,   101,   102,   103,   104,   105,   106,   107,
     108,   109,   110,   111,   112,   113,   114,   115,   116,   117,
     118,   119,   120,   121,   122,   123,   124,   125,   126,   127,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,
      -1,   189,    -1,   191,   192,   193,    -1,   195,   196,   197,
     198,   199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,
     228,    -1,    -1,    -1,    -1,    -1,     5,     6,   236,    -1,
     238,    -1,   240,   241,    -1,   243,    15,    16,    17,    18,
      19,    -1,    -1,    -1,    -1,    -1,    25,    -1,    27,    -1,
      -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,
      -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,    -1,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,    -1,    -1,     5,     6,   236,    -1,   238,
      -1,   240,   241,    -1,   243,    15,    16,    17,    18,    19,
      -1,    -1,    -1,    -1,    -1,    25,    26,    27,    28,    -1,
      -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,
      -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,    -1,
      -1,    51,    52,    -1,    -1,    55,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,    69,
      -1,    71,    72,    73,    -1,    75,    76,    77,    78,    79,
      80,    81,    82,    83,    84,    85,    86,    87,    88,    89,
      90,    91,    -1,    93,    94,    95,    -1,    -1,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,   125,   126,   127,   128,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,   189,
      -1,   191,   192,   193,    -1,   195,   196,   197,   198,   199,
     200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     220,   221,   222,    -1,   224,    -1,    -1,   227,   228,    -1,
      -1,    -1,     5,     6,    -1,    -1,   236,    -1,   238,    -1,
     240,   241,    15,    16,    17,    18,    19,    -1,    -1,    -1,
      -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,    -1,
      -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,    -1,
      -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,    72,
      73,    -1,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,   142,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     183,   184,   185,   186,   187,    -1,   189,    -1,   191,   192,
     193,   194,   195,   196,   197,   198,   199,   200,   201,    -1,
      -1,   204,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,   221,   222,
      -1,   224,    -1,    -1,   227,   228,    -1,    -1,    -1,     5,
       6,    -1,    -1,   236,    -1,   238,    -1,   240,   241,    15,
      16,    17,    18,    19,    -1,    -1,    -1,    -1,    -1,    25,
      -1,    27,    -1,    -1,    -1,    31,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    39,    -1,    -1,    -1,    -1,    -1,    45,
      -1,    -1,    48,    -1,    -1,    51,    -1,    -1,    -1,    55,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    65,
      -1,    -1,    68,    69,    -1,    71,    72,    73,    -1,    75,
      76,    77,    78,    79,    80,    81,    82,    83,    84,    85,
      86,    87,    88,    89,    90,    91,    -1,    93,    94,    95,
      -1,    -1,    98,    99,   100,   101,   102,   103,   104,   105,
     106,   107,   108,   109,   110,   111,   112,   113,   114,   115,
     116,   117,   118,   119,   120,   121,   122,   123,   124,   125,
     126,   127,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   141,   142,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   150,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   173,    -1,   175,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   183,   184,   185,
     186,   187,    -1,   189,    -1,   191,   192,   193,    -1,   195,
     196,   197,   198,   199,   200,   201,    -1,    -1,   204,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   220,   221,   222,    -1,   224,    -1,
      -1,   227,   228,    -1,    -1,    -1,     5,     6,    -1,    -1,
     236,    -1,   238,    -1,   240,   241,    15,    16,    17,    18,
      19,    -1,    -1,    22,    -1,    -1,    25,    -1,    27,    -1,
      -1,    -1,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      39,    -1,    -1,    -1,    -1,    -1,    45,    -1,    -1,    48,
      -1,    -1,    51,    -1,    -1,    -1,    55,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    65,    -1,    -1,    68,
      69,    -1,    71,    72,    73,    -1,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,   127,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   141,   142,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   173,    -1,   175,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   183,   184,   185,   186,   187,    -1,
     189,    -1,   191,   192,   193,    -1,   195,   196,   197,   198,
     199,   200,   201,    -1,    -1,   204,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   220,   221,   222,    -1,   224,    -1,    -1,   227,   228,
      -1,    -1,    -1,     5,     6,    -1,    -1,   236,    -1,   238,
      -1,   240,   241,    15,    16,    17,    18,    19,    -1,    -1,
      -1,    -1,    -1,    25,    -1,    27,    -1,    -1,    -1,    31,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    39,    -1,    -1,
      -1,    -1,    -1,    45,    -1,    -1,    48,    -1,    -1,    51,
      -1,    -1,    -1,    55,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    65,    -1,    -1,    68,    69,    -1,    71,
      72,    73,    -1,    75,    76,    77,    78,    79,    80,    81,
      82,    83,    84,    85,    86,    87,    88,    89,    90,    91,
      -1,    93,    94,    95,    -1,    -1,    98,    99,   100,   101,
     102,   103,   104,   105,   106,   107,   108,   109,   110,   111,
     112,   113,   114,   115,   116,   117,   118,   119,   120,   121,
     122,   123,   124,   125,   126,   127,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   141,
     142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   173,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   183,   184,   185,   186,   187,    -1,   189,    -1,   191,
     192,   193,    -1,   195,   196,   197,   198,   199,   200,   201,
      -1,    19,   204,    -1,    -1,    -1,    -1,    25,    -1,    -1,
      -1,    21,    22,    31,    -1,    -1,    -1,    -1,   220,   221,
     222,    -1,   224,    41,    -1,   227,   228,    -1,    -1,    -1,
      -1,    49,    -1,    -1,   236,    -1,   238,    -1,   240,   241,
      -1,    -1,    -1,    -1,    -1,    -1,    64,    -1,    -1,    -1,
      -1,    -1,    -1,    71,    72,    73,    74,    75,    76,    77,
      78,    79,    80,    81,    82,    83,    84,    85,    86,    87,
      88,    89,    90,    91,    92,    93,    94,    95,    96,    97,
      98,    99,   100,   101,   102,   103,   104,   105,   106,   107,
     108,   109,   110,   111,   112,   113,   114,   115,   116,   117,
     118,   119,   120,   121,   122,   123,   124,   125,   126,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   139,
     140,   141,   142,   143,    -1,    -1,   146,   147,   148,   149,
      -1,   151,   152,   153,   154,   155,   156,   157,   158,    -1,
      -1,    -1,   162,   163,   164,   165,   166,   175,   168,   169,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    21,    22,    -1,
     188,    -1,    -1,    -1,    -1,    -1,    19,    -1,    -1,    -1,
      -1,    -1,    25,   201,    -1,    -1,    -1,    -1,    31,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    41,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    49,    -1,   218,   219,
     220,   221,   222,   223,   224,    -1,    -1,    -1,    -1,    -1,
      -1,    64,   240,    -1,    -1,   235,   236,   245,    71,    72,
      73,    74,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    92,
      93,    94,    95,    96,    97,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,    -1,   139,   140,   141,   142,   143,
      -1,    -1,   146,   147,   148,   149,    -1,   151,   152,   153,
     154,   155,   156,   157,   158,    -1,    -1,    -1,   162,   163,
     164,   165,   166,    -1,   168,   169,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   175,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   188,    21,    22,    -1,    19,
      -1,    -1,    -1,    -1,    -1,    25,    -1,    -1,   201,    -1,
     203,    31,   216,   217,   218,   219,   220,   221,   222,   223,
     224,    41,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    49,
      -1,   235,   236,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    64,    -1,    -1,   240,    -1,   242,
      -1,    71,    72,    73,    74,    75,    76,    77,    78,    79,
      80,    81,    82,    83,    84,    85,    86,    87,    88,    89,
      90,    91,    92,    93,    94,    95,    96,    97,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,   125,   126,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   139,   140,   141,   142,   143,    -1,
      -1,   146,    -1,    -1,   149,    -1,   151,   152,   153,   154,
     155,   156,   157,   158,    -1,    -1,    -1,   162,   163,   164,
     165,   166,    -1,   168,   169,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   175,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   188,    -1,
      19,    -1,    -1,    21,    22,    -1,    25,    -1,    -1,    -1,
      -1,   201,    31,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      38,    -1,    41,   218,   219,   220,   221,   222,   223,   224,
      49,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     235,   236,    -1,    -1,    -1,    64,    -1,    -1,    -1,    -1,
     240,    -1,    71,    72,    73,    74,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    92,    93,    94,    95,    96,    97,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,   125,   126,    21,    22,
      -1,    -1,    -1,   131,   132,   133,   134,   135,   136,   137,
     138,   139,   140,   141,   142,   143,   144,   145,   146,   147,
     148,    -1,   150,   151,   152,   153,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   167,
     168,   169,   170,   171,    -1,    -1,   175,    -1,   176,   177,
     178,   179,   180,   181,   182,    -1,    -1,    -1,    -1,   188,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   201,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   212,   213,    -1,   215,   216,   217,
     218,   219,   220,   221,   222,   223,   224,    21,    22,   227,
     228,    -1,    -1,    -1,    -1,    -1,    -1,   235,   236,    -1,
      -1,   240,    -1,    -1,    -1,    -1,   139,   140,   141,   142,
     143,    -1,    -1,   146,   147,   148,   149,    -1,   151,   152,
     153,   154,   155,   156,   157,   158,    -1,    -1,    -1,   162,
     163,   164,   165,   166,    -1,   168,   169,    -1,    -1,   172,
      -1,    -1,    -1,   176,   177,   178,    -1,    -1,    -1,   182,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    21,    22,
     213,   214,   215,   216,   217,   218,   219,   220,   221,   222,
     223,   224,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   235,   236,    -1,   139,   140,   141,   142,   143,
      -1,    -1,   146,   147,   148,   149,    -1,   151,   152,   153,
     154,   155,   156,   157,   158,    -1,    -1,    -1,   162,   163,
     164,   165,   166,    -1,   168,   169,    -1,    -1,   172,    -1,
      -1,    -1,   176,   177,   178,    -1,    -1,    -1,   182,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    21,
      22,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   213,
      -1,   215,   216,   217,   218,   219,   220,   221,   222,   223,
     224,    -1,    -1,    -1,    -1,    -1,   139,   140,   141,   142,
     143,   235,   236,   146,   147,   148,   149,    -1,   151,   152,
     153,   154,   155,   156,   157,   158,    -1,    -1,    -1,   162,
     163,   164,   165,   166,    -1,   168,   169,    -1,    -1,   172,
      -1,    -1,    -1,   176,   177,   178,    -1,    -1,    -1,   182,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      21,    22,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     213,    -1,   215,   216,   217,   218,   219,   220,   221,   222,
     223,   224,    -1,    -1,    -1,    -1,    -1,   139,   140,   141,
     142,   143,   235,   236,   146,   147,   148,   149,    -1,   151,
     152,   153,   154,   155,   156,   157,   158,    -1,    -1,    -1,
     162,   163,   164,   165,   166,    -1,   168,   169,    -1,    -1,
      -1,    -1,    -1,    -1,   176,   177,   178,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    21,    22,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   213,    -1,   215,   216,   217,   218,   219,   220,   221,
     222,   223,   224,    -1,    -1,    -1,    -1,    -1,   139,   140,
     141,   142,   143,   235,   236,   146,   147,   148,   149,    -1,
     151,   152,   153,   154,   155,   156,   157,   158,    -1,    -1,
      -1,   162,   163,   164,   165,   166,    -1,   168,   169,    -1,
      -1,    -1,    -1,    -1,    -1,   176,    -1,   178,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    21,    22,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   215,   216,   217,   218,   219,   220,
     221,   222,   223,   224,    -1,    -1,    -1,    -1,    -1,   139,
     140,   141,   142,   143,   235,   236,   146,   147,   148,   149,
      -1,   151,   152,   153,   154,   155,   156,   157,   158,    -1,
      -1,    -1,   162,   163,   164,   165,   166,    -1,   168,   169,
      -1,    -1,    -1,    -1,    -1,    -1,   176,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      21,    22,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   215,   216,   217,   218,   219,
     220,   221,   222,   223,   224,    -1,    -1,    -1,    -1,    -1,
     139,   140,   141,   142,   143,   235,   236,   146,   147,   148,
     149,    -1,   151,   152,   153,   154,   155,   156,   157,   158,
      -1,    -1,    -1,   162,   163,   164,   165,   166,    -1,   168,
     169,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   215,   216,   217,   218,
     219,   220,   221,   222,   223,   224,    -1,    -1,   139,   140,
     141,   142,    -1,    -1,    -1,    -1,   235,   236,   149,    -1,
     151,   152,   153,   154,   155,   156,   157,   158,    -1,    -1,
      -1,   162,   163,   164,   165,   166,    -1,   168,   169,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    19,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   220,
     221,   222,   223,   224,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   235,   236,    71,    72,    73,    19,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
      -1,    71,    72,    73,    -1,    75,    76,    77,    78,    79,
      80,    81,    82,    83,    84,    85,    86,    87,    88,    89,
      90,    91,    -1,    93,    94,    95,    -1,    -1,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   190,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   201,    -1,    -1,    -1,
      19,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
     190,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   201,    71,    72,    73,    19,    75,    76,    77,    78,
      79,    80,    81,    82,    83,    84,    85,    86,    87,    88,
      89,    90,    91,    -1,    93,    94,    95,    -1,    -1,    98,
      99,   100,   101,   102,   103,   104,   105,   106,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   116,   117,   118,
     119,   120,   121,   122,   123,   124,    -1,    71,    72,    73,
      -1,    75,    76,    77,    78,    79,    80,    81,    82,    83,
      84,    85,    86,    87,    88,    89,    90,    91,    -1,    93,
      94,    95,    -1,    -1,    98,    99,   100,   101,   102,   103,
     104,   105,   106,   107,   108,   109,   110,   111,   112,   113,
     114,   115,   116,   117,   118,   119,   120,   121,   122,   123,
     124,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   190,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   201,    -1,    -1,    -1,    19,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   190,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   201,    71,    72,
      73,    19,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    -1,
      93,    94,    95,    -1,    -1,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,    -1,    71,    72,    73,    -1,    75,    76,    77,
      78,    79,    80,    81,    82,    83,    84,    85,    86,    87,
      88,    89,    90,    91,    -1,    93,    94,    95,    -1,    -1,
      98,    99,   100,   101,   102,   103,   104,   105,   106,   107,
     108,   109,   110,   111,   112,   113,   114,   115,   116,   117,
     118,   119,   120,   121,   122,   123,   124,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   190,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   201,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    35,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,   190,    -1,    71,    -1,    73,    -1,    75,    76,
      77,    78,    79,   201,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    -1,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   141,   142,    71,    72,    73,    -1,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    -1,    93,    94,
      95,    -1,    -1,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
      -1,    -1,    -1,    -1,   201,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,   152,   153,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,   190,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,   201,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    71,    -1,    73,    -1,    75,
      76,    77,    78,    79,    -1,    81,    82,    83,    84,    85,
      86,    87,    88,    89,    90,    91,    -1,    93,    94,    95,
     235,   236,    98,    99,   100,   101,   102,   103,   104,   105,
     106,   107,   108,   109,   110,   111,   112,   113,   114,   115,
     116,   117,   118,   119,   120,   121,   122,   123,   124,    71,
      -1,    73,    -1,    75,    76,    77,    78,    79,    -1,    81,
      82,    83,    84,    85,    86,    87,    88,    89,    90,    91,
      -1,    93,    94,    95,    -1,    -1,    98,    99,   100,   101,
     102,   103,   104,   105,   106,   107,   108,   109,   110,   111,
     112,   113,   114,   115,   116,   117,   118,   119,   120,   121,
     122,   123,   124,    -1,    71,    -1,    73,    -1,    75,    76,
      77,    78,    79,    -1,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,   201,    93,    94,    95,    -1,
      -1,    98,    99,   100,   101,   102,   103,   104,   105,   106,
     107,   108,   109,   110,   111,   112,   113,   114,   115,   116,
     117,   118,   119,   120,   121,   122,   123,   124,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,   201,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,   201
};

/* YYSTOS[STATE-NUM] -- The symbol kind of the accessing symbol of
   state STATE-NUM.  */
static const yytype_int16 yystos[] =
{
       0,   247,     0,     7,    30,    32,    34,    40,    50,    56,
      80,   125,   126,   203,   224,   236,   242,   249,   250,   254,
     263,   265,   266,   271,   320,   327,   365,   455,   463,   472,
     482,   534,   539,   544,    19,    20,    69,   201,   310,   311,
     312,   192,   272,   273,   213,   268,   269,    57,    63,   460,
     461,   464,   201,   240,   252,   545,   535,   540,   175,   201,
     353,    34,    63,   130,   166,   228,   238,   315,   316,   317,
     318,   353,   249,   249,   249,     8,    36,    96,   326,   483,
      62,   451,   212,   211,   214,   211,   182,   201,   224,   235,
     267,   236,   267,   201,   249,   249,   451,   460,   460,   460,
     201,   175,   264,   317,   317,   317,   238,   176,   177,   178,
     211,   237,   473,   130,   325,     5,     6,   479,    57,    63,
     452,    15,    16,   173,   192,   193,   195,   196,   197,   198,
     201,   204,   220,   238,   256,   311,   192,   273,   223,   223,
     267,   223,   223,   235,   201,    22,    57,   270,   201,   462,
      57,    63,   251,   201,   201,   201,   201,   205,   262,   239,
     312,   317,   317,   317,   317,   203,   277,   278,    57,    63,
     466,    57,    63,   328,   330,   130,   130,    57,    63,   480,
     243,   456,   201,   205,   206,   207,   255,   192,   193,   194,
     198,    15,    16,   192,   193,   195,   196,   197,   198,   201,
     220,   256,   308,   309,   267,   267,   267,   201,   201,   237,
     201,   465,   212,   228,   253,   214,   493,   278,   278,   205,
     239,   203,   201,   467,   331,   484,   453,   174,   313,   421,
     205,   206,   207,   192,   193,   194,   198,   211,   239,   270,
     270,   212,    19,    25,    31,    41,    49,    64,    71,    72,
      73,    74,    75,    76,    77,    78,    79,    80,    81,    82,
      83,    84,    85,    86,    87,    88,    89,    90,    91,    92,
      93,    94,    95,    96,    97,    98,    99,   100,   101,   102,
     103,   104,   105,   106,   107,   108,   109,   110,   111,   112,
     113,   114,   115,   116,   117,   118,   119,   120,   121,   122,
     123,   124,   125,   126,   188,   240,   353,   487,   489,   490,
     494,   500,   502,   533,    66,    79,    94,    99,   101,   202,
     470,   471,   536,   541,   214,   468,    35,    71,    73,    75,
      76,    77,    78,    79,    81,    82,    83,    84,    85,    86,
      87,    88,    89,    90,    91,    93,    94,    95,    98,    99,
     100,   101,   102,   103,   104,   105,   106,   107,   108,   109,
     110,   111,   112,   113,   114,   115,   116,   117,   118,   119,
     120,   121,   122,   123,   124,   141,   142,   201,   323,   324,
     329,   129,   477,   478,   244,   249,   454,   311,   174,   201,
     447,   450,   308,   533,   218,   218,   218,   238,   218,   218,
     238,   493,   218,   218,   218,   218,   218,   238,   353,   218,
     238,    33,    60,    61,   147,   151,   213,   217,   220,   245,
     236,   499,   215,   202,   546,   243,   243,    75,    79,    93,
      94,    98,    99,   100,   101,   488,   471,    21,    22,    38,
     131,   132,   133,   134,   135,   136,   137,   138,   139,   140,
     141,   142,   143,   144,   145,   146,   147,   148,   150,   151,
     152,   153,   167,   168,   169,   170,   171,   176,   177,   178,
     179,   180,   181,   182,   212,   213,   215,   216,   217,   218,
     219,   220,   221,   222,   223,   224,   227,   228,   235,   236,
      35,    35,   238,   321,   278,   201,   278,   421,   278,   311,
     211,   214,   217,   445,   503,   511,   513,     5,     6,    15,
      16,    17,    18,    19,    25,    27,    31,    39,    45,    48,
      51,    55,    65,    68,    69,    80,   125,   126,   127,   141,
     142,   173,   183,   184,   185,   186,   187,   189,   191,   192,
     193,   195,   196,   197,   198,   199,   200,   204,   220,   221,
     222,   227,   228,   236,   238,   240,   241,   243,   261,   263,
     338,   353,   358,   370,   377,   380,   383,   387,   389,   391,
     392,   394,   399,   402,   403,   404,   419,   420,   487,   550,
     558,   569,   572,   585,   586,   589,   590,   515,   509,   201,
     218,   517,   519,   521,   523,   525,   527,   529,   531,   403,
     218,   238,   501,   505,   150,   350,   381,   403,    33,   217,
      33,   217,   236,   245,   237,   403,   236,   245,   500,   243,
     537,   542,   243,   201,   324,   201,   324,   201,   237,    22,
     201,   237,   187,   239,   421,   431,   432,   433,   149,   214,
     322,   172,   243,   335,   382,   214,   476,   485,   184,   201,
     446,   449,   278,   201,   500,   150,   167,   212,   444,   533,
     533,   498,   533,   218,   218,   218,   353,   355,   489,   549,
     558,   569,   572,   585,   586,   589,   590,   353,   218,     5,
     125,   126,   218,   238,   218,   238,   238,   218,   218,   218,
     238,   218,   238,   218,   238,   218,   218,   238,    19,   218,
     218,   404,   404,   184,   189,   218,   353,   393,   238,   238,
     238,   238,   238,   238,   260,   194,   404,   404,   404,   404,
     404,    13,    49,   350,   190,   201,   381,   551,   553,   584,
     238,   236,   319,   173,   243,   383,   388,   388,   388,   388,
     239,    21,    22,   139,   140,   141,   142,   143,   146,   147,
     148,   149,   151,   152,   153,   154,   155,   156,   157,   158,
     162,   163,   164,   165,   166,   168,   169,   172,   176,   177,
     178,   182,   213,   215,   216,   217,   218,   219,   220,   221,
     222,   223,   224,   235,   236,   238,   533,   533,   239,   219,
     495,   533,   321,   533,   321,   533,   321,   201,   434,   435,
     533,   201,   437,   438,   239,   507,   381,   352,   533,   403,
     239,   211,   588,   237,   237,   237,   403,   547,   434,   436,
     437,   439,   474,   201,   324,   131,   132,   133,   134,   135,
     136,   137,   138,   167,   179,   180,   181,   131,   132,   133,
     134,   135,   136,   137,   138,   150,   167,   179,   180,   181,
     212,   238,     7,    50,   364,   242,   211,   242,   239,   533,
     533,   150,   404,   336,   353,   242,   243,   481,   238,    43,
     211,   214,   445,   249,   444,   403,   219,   219,   219,   202,
     211,   248,   249,   497,   559,   561,   356,   238,   218,   238,
     378,   218,   218,   218,   579,   381,   500,   403,   583,   403,
     371,   373,   405,   403,   375,   403,   581,   381,   567,   570,
     381,   218,   563,   500,   238,   238,   395,   397,   403,   403,
     403,   403,   403,   403,   207,   208,   255,   238,    13,   237,
     238,   150,   167,   212,   440,   588,   211,   588,   239,   278,
      70,   236,   239,   381,   553,   318,     4,   386,   349,   319,
      19,   190,   201,   487,    19,   190,   201,   487,   404,   404,
     404,   404,   404,   404,   201,   404,   190,   201,   403,   190,
     201,   190,   201,   403,   403,   404,    19,   190,   201,   487,
      19,   190,   201,   487,    19,   190,   201,   487,   404,   404,
     487,   404,   404,   404,   585,   590,   404,   404,   404,   404,
      22,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   152,   153,   190,   201,   235,   236,   400,   487,
     403,   239,   381,   219,   219,   201,   491,   219,   322,   219,
     322,   219,   322,   214,   219,   497,   214,   219,   497,   352,
     588,   219,   497,   150,   403,   237,   201,   492,   249,   285,
     286,   285,   286,   201,   457,   459,   403,   184,   201,   441,
     442,   486,   433,   433,   433,   404,   349,   427,   403,   201,
     184,   201,   500,   444,   403,   249,   504,   512,   514,   533,
     500,   500,   533,    70,   381,   553,   557,   201,   403,   533,
     573,   575,   577,   500,   588,   219,   497,   211,   588,   239,
     500,   500,   500,   239,   500,   239,   500,   588,   500,   435,
     588,   565,   438,   219,   403,   403,   500,   321,   239,   239,
     239,   239,   239,   239,   403,   184,   201,   238,   299,   238,
     403,   403,   403,   239,   190,   201,    13,   351,   583,   201,
     239,   553,   551,   211,   239,   239,   237,   238,   321,     1,
      26,    28,    29,    38,    40,    44,    52,    54,    58,    59,
      65,   128,   201,   243,   244,   249,   274,   275,   284,   295,
     296,   298,   300,   301,   302,   303,   304,   305,   306,   307,
     339,   343,   346,   353,   354,   359,   360,   361,   362,   363,
     365,   369,   390,   404,   386,   218,   238,   218,   238,   238,
     238,   237,   238,   238,   238,   237,   237,   218,   238,   218,
     238,   218,   238,    19,   190,   201,   487,   214,   190,   201,
     403,   238,   238,   190,   201,   403,     1,   238,   237,   211,
     239,   516,   510,   211,   219,   242,   518,   219,   522,   219,
     526,   219,   533,   530,   434,   533,   532,   437,   219,   239,
     506,   533,   403,   212,   248,   458,   469,   249,   434,   538,
     437,   543,   212,   458,   469,   239,   238,    43,   211,   214,
     217,   440,   337,    40,   203,   244,   320,   428,   239,   238,
      43,   249,   444,   403,   249,   219,   219,   219,   553,   239,
     239,   239,   219,   497,   239,   219,   500,   435,   438,   219,
     239,   238,   500,   403,   239,   219,   219,   219,   219,   219,
     239,   219,   219,   239,   500,   219,   386,   239,   239,   219,
     322,   238,   214,   258,   238,    43,   201,   367,    20,   211,
     299,   239,   238,   167,   440,   238,   244,   588,   239,   211,
     237,   236,   551,   150,   167,   201,   212,   217,   384,   385,
     322,   150,   403,   335,    61,   403,   201,   201,   249,   192,
      58,   403,   278,   150,   403,   243,   347,   249,   249,    10,
      10,    11,   282,    13,     9,    42,   249,   201,   261,   342,
     249,   249,   249,   249,   249,    66,   366,   249,   131,   132,
     133,   134,   135,   136,   137,   138,   144,   145,   150,   159,
     160,   161,   167,   170,   171,   179,   180,   181,   212,   321,
     407,   403,   411,   403,   236,   239,   381,   551,   403,   403,
     239,   381,   403,   409,   403,   413,   403,   417,   403,   218,
     238,   404,   238,   237,   403,   236,   239,   381,   551,   238,
     237,   401,   239,   381,   201,   496,   201,   520,   524,   528,
     508,   501,   403,   201,   248,   548,   244,   244,   403,   457,
     475,   403,   201,   184,   201,   533,   403,   244,   201,   326,
     421,   426,   403,   201,   403,   249,   560,   562,   357,   239,
     238,   201,   379,   219,   219,   219,   580,   351,   219,   372,
     374,   406,   376,   582,   568,   571,   219,   564,   238,   278,
     396,   219,   239,   381,   259,   209,   403,   201,   211,   239,
     381,   184,   201,   238,    20,   167,   440,   403,   403,   403,
     299,   239,   551,   239,   201,   201,   238,   201,   201,   211,
     239,   278,   403,    14,   403,   212,   212,   214,   192,   335,
     403,   340,   349,   238,   238,   236,   313,   314,   314,   238,
     243,   238,   243,   368,   421,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   585,   590,   404,   404,
     585,   590,   404,   404,   404,   404,   404,   404,   404,   404,
     322,   500,   239,   533,   239,   551,   211,   239,   239,   239,
     239,   239,   239,   500,   239,   533,   239,   533,   239,   415,
     403,   403,   239,   551,   211,   239,   239,   403,   239,   501,
     212,   244,   244,   239,   238,    43,   440,    37,   332,   212,
      57,    63,   424,    67,   425,   249,   239,   249,   238,   238,
     403,   219,   574,   576,   578,   238,   239,   238,   238,   238,
     238,   238,   238,    70,   557,   238,   566,   238,   239,   403,
     335,   393,   398,   239,   257,   239,   201,   239,   238,    43,
     367,   381,   403,   403,   239,    20,   237,   201,   384,   382,
     335,   533,   403,   349,   348,   403,   403,   312,   238,   238,
      56,   403,   344,   367,   448,   449,   278,   219,   219,   237,
     551,   219,   219,   219,   533,   239,   239,   237,   551,   239,
     403,   403,   201,   403,   333,   533,    47,   425,    46,   129,
     422,   557,   557,   239,   238,   238,   238,   238,   350,   351,
     403,   403,   403,   403,   381,   557,   238,   557,   239,   393,
     205,   242,   403,   201,   239,   239,   167,   440,   381,   239,
     239,   341,   244,   239,   239,   237,   299,   403,   267,   239,
     349,   239,   244,   249,   449,   382,   408,   412,   239,   239,
     410,   414,   418,   219,   239,   239,   239,   243,   249,    33,
     423,   422,   424,   238,   551,   554,   555,   556,   556,   403,
     557,   557,   551,   552,   239,   239,   239,   239,   239,   239,
     588,   556,   557,   552,   403,   239,   242,   403,   403,   239,
     244,   332,    12,   283,   278,    20,   239,   239,   278,   345,
     214,   445,   416,   349,   429,   423,   441,   442,   443,   551,
     211,   588,   239,   239,   239,   556,   556,   239,   239,   239,
     552,   239,   242,   587,   403,   242,   284,   359,   360,   361,
     362,   404,   249,   297,   381,   278,   278,   335,   244,   500,
     444,   334,   329,   430,   239,   238,   239,   239,   239,    53,
     237,   587,   403,   243,   287,   290,   239,   335,   335,   444,
     403,   244,   249,   329,   551,   403,   237,   587,   288,    12,
      23,    24,   276,   279,   284,   278,   403,   249,   278,   239,
     244,   349,   278,   238,   249,   335,   249,   382,   289,   280,
     403,   244,   243,   291,   294,   239,   332,   292,   284,   278,
     349,   249,   281,   293,   291,   244,   279,   332
};

/* YYR1[RULE-NUM] -- Symbol kind of the left-hand side of rule RULE-NUM.  */
static const yytype_int16 yyr1[] =
{
       0,   246,   247,   247,   247,   247,   247,   247,   247,   247,
     247,   247,   247,   247,   247,   247,   247,   248,   248,   249,
     249,   250,   251,   251,   251,   252,   252,   253,   253,   254,
     255,   255,   255,   255,   256,   256,   257,   257,   258,   259,
     258,   260,   260,   260,   261,   262,   262,   264,   263,   265,
     266,   267,   267,   267,   267,   267,   267,   267,   268,   268,
     269,   269,   269,   270,   270,   271,   272,   272,   273,   273,
     274,   275,   275,   276,   276,   277,   277,   278,   278,   279,
     280,   279,   281,   279,   282,   282,   283,   283,   284,   284,
     284,   284,   284,   285,   285,   286,   286,   288,   289,   287,
     290,   287,   292,   293,   291,   294,   291,   296,   297,   295,
     298,   299,   299,   299,   299,   299,   299,   299,   299,   301,
     300,   302,   304,   303,   305,   306,   306,   307,   307,   308,
     308,   308,   308,   308,   308,   308,   308,   308,   308,   308,
     308,   308,   308,   309,   309,   310,   310,   310,   310,   311,
     311,   311,   311,   311,   311,   311,   311,   311,   311,   311,
     311,   311,   311,   311,   311,   311,   312,   312,   313,   313,
     314,   314,   314,   315,   315,   315,   315,   316,   316,   317,
     317,   317,   317,   317,   317,   317,   318,   318,   319,   319,
     320,   320,   321,   321,   321,   322,   322,   322,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   323,
     323,   323,   323,   323,   323,   323,   323,   323,   323,   324,
     324,   324,   324,   324,   324,   324,   324,   324,   324,   324,
     324,   324,   324,   324,   324,   324,   324,   324,   324,   324,
     324,   324,   324,   324,   324,   324,   324,   324,   324,   324,
     324,   324,   324,   324,   324,   324,   324,   324,   324,   324,
     324,   324,   324,   324,   324,   324,   324,   325,   325,   326,
     326,   327,   328,   328,   328,   329,   331,   330,   332,   333,
     334,   332,   336,   337,   335,   338,   338,   338,   338,   340,
     341,   339,   342,   342,   344,   345,   343,   346,   346,   346,
     346,   346,   346,   346,   346,   346,   346,   346,   346,   346,
     346,   346,   346,   346,   346,   346,   346,   346,   347,   348,
     346,   349,   349,   349,   350,   350,   351,   351,   352,   352,
     353,   353,   353,   354,   354,   356,   357,   355,   355,   358,
     358,   358,   358,   358,   358,   359,   360,   361,   361,   361,
     362,   362,   363,   364,   364,   364,   365,   365,   366,   366,
     367,   367,   368,   368,   369,   369,   369,   371,   372,   370,
     373,   374,   370,   375,   376,   370,   378,   379,   377,   380,
     380,   380,   381,   381,   381,   381,   382,   382,   382,   383,
     383,   383,   384,   384,   384,   384,   384,   385,   385,   386,
     386,   387,   388,   388,   389,   389,   389,   389,   389,   389,
     389,   389,   389,   390,   390,   390,   390,   390,   390,   390,
     390,   390,   390,   390,   390,   390,   390,   390,   390,   390,
     390,   390,   390,   390,   390,   390,   390,   390,   390,   391,
     391,   391,   392,   392,   392,   392,   392,   393,   393,   394,
     395,   396,   394,   397,   398,   394,   399,   399,   399,   399,
     399,   399,   399,   399,   399,   399,   399,   399,   400,   401,
     399,   402,   402,   402,   402,   402,   402,   402,   403,   403,
     403,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   405,   406,   404,
     404,   404,   404,   404,   407,   408,   404,   404,   404,   409,
     410,   404,   404,   404,   404,   411,   412,   404,   404,   404,
     413,   414,   404,   404,   404,   415,   416,   404,   404,   404,
     417,   418,   404,   404,   404,   404,   404,   404,   404,   404,
     404,   404,   404,   404,   404,   404,   404,   404,   404,   419,
     419,   419,   420,   420,   420,   420,   420,   420,   420,   420,
     420,   420,   420,   420,   420,   420,   420,   420,   420,   420,
     420,   420,   420,   421,   421,   422,   422,   422,   423,   423,
     424,   424,   424,   425,   425,   426,   427,   427,   427,   428,
     427,   429,   427,   430,   427,   431,   432,   432,   433,   433,
     433,   433,   433,   434,   434,   435,   435,   436,   436,   436,
     437,   437,   438,   438,   439,   439,   439,   440,   440,   441,
     441,   441,   442,   442,   443,   443,   444,   444,   444,   445,
     445,   446,   446,   446,   446,   446,   446,   447,   447,   448,
     448,   448,   449,   449,   449,   450,   450,   450,   451,   451,
     452,   452,   452,   453,   453,   454,   453,   455,   456,   455,
     457,   457,   458,   458,   459,   459,   459,   460,   460,   460,
     462,   461,   463,   463,   465,   464,   466,   466,   466,   467,
     468,   468,   469,   469,   470,   470,   471,   471,   473,   474,
     475,   472,   476,   476,   477,   477,   478,   479,   479,   479,
     479,   480,   480,   480,   481,   481,   483,   484,   485,   482,
     486,   486,   486,   486,   486,   486,   487,   487,   487,   487,
     487,   487,   487,   487,   487,   487,   487,   487,   487,   487,
     487,   487,   487,   487,   487,   487,   487,   487,   487,   487,
     487,   487,   487,   487,   487,   487,   487,   487,   487,   487,
     487,   487,   487,   487,   487,   487,   487,   487,   487,   487,
     487,   487,   487,   487,   487,   487,   488,   488,   488,   488,
     488,   488,   488,   488,   489,   490,   490,   490,   491,   491,
     491,   492,   492,   492,   492,   492,   493,   493,   493,   493,
     493,   494,   495,   496,   494,   497,   497,   498,   498,   499,
     499,   499,   499,   500,   500,   501,   501,   502,   502,   502,
     502,   503,   504,   502,   502,   502,   502,   505,   506,   502,
     507,   508,   502,   502,   502,   502,   502,   502,   502,   502,
     502,   502,   502,   502,   502,   509,   510,   502,   502,   511,
     512,   502,   513,   514,   502,   515,   516,   502,   502,   517,
     518,   502,   519,   520,   502,   502,   521,   522,   502,   523,
     524,   502,   502,   525,   526,   502,   527,   528,   502,   529,
     530,   502,   531,   532,   502,   533,   533,   533,   535,   536,
     537,   538,   534,   540,   541,   542,   543,   539,   545,   546,
     547,   548,   544,   549,   549,   549,   549,   549,   549,   549,
     550,   550,   550,   550,   550,   551,   551,   551,   551,   551,
     551,   551,   551,   552,   552,   553,   554,   554,   555,   555,
     556,   556,   557,   557,   559,   560,   558,   561,   562,   558,
     563,   564,   558,   565,   566,   558,   567,   568,   558,   569,
     570,   571,   569,   572,   573,   574,   572,   575,   576,   572,
     577,   578,   572,   572,   579,   580,   572,   572,   581,   582,
     572,   583,   583,   584,   585,   586,   586,   586,   587,   587,
     588,   588,   589,   589,   590
};

/* YYR2[RULE-NUM] -- Number of symbols on the right-hand side of rule RULE-NUM.  */
static const yytype_int8 yyr2[] =
{
       0,     2,     0,     2,     2,     2,     2,     2,     2,     3,
       3,     2,     2,     2,     2,     2,     2,     1,     1,     1,
       1,     2,     0,     1,     1,     1,     1,     0,     2,     5,
       1,     1,     2,     2,     3,     2,     0,     2,     0,     0,
       3,     0,     2,     5,     3,     1,     2,     0,     4,     2,
       2,     1,     2,     3,     3,     3,     3,     3,     0,     2,
       3,     5,     5,     0,     1,     2,     1,     3,     1,     3,
       3,     3,     2,     1,     1,     1,     2,     0,     1,     0,
       0,     4,     0,     8,     1,     1,     0,     2,     1,     1,
       1,     1,     1,     1,     2,     0,     1,     0,     0,     6,
       0,     3,     0,     0,     6,     0,     3,     0,     0,     9,
       7,     1,     4,     3,     3,     3,     6,     5,     5,     0,
      10,     3,     0,     8,     0,     7,     8,     4,     4,     1,
       1,     1,     1,     2,     2,     1,     1,     1,     2,     1,
       2,     1,     1,     1,     3,     1,     1,     1,     1,     3,
       3,     4,     3,     3,     4,     4,     3,     3,     3,     4,
       3,     4,     3,     3,     1,     5,     1,     3,     3,     4,
       0,     3,     1,     1,     1,     1,     1,     1,     4,     1,
       2,     3,     3,     3,     3,     2,     1,     3,     0,     3,
       0,     4,     0,     2,     3,     0,     2,     2,     1,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     3,     4,     4,     4,     4,     4,
       4,     4,     4,     4,     4,     4,     4,     4,     4,     3,
       2,     2,     3,     4,     4,     4,     4,     4,     4,     4,
       4,     4,     4,     4,     4,     3,     2,     2,     2,     2,
       2,     3,     3,     3,     3,     3,     4,     4,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     0,     1,     1,
       1,     4,     0,     1,     1,     3,     0,     5,     0,     0,
       0,     6,     0,     0,     6,     2,     2,     2,     2,     0,
       0,     6,     1,     1,     0,     0,     7,     1,     1,     1,
       2,     2,     1,     1,     1,     1,     2,     1,     2,     2,
       2,     2,     1,     1,     1,     2,     2,     2,     0,     0,
       6,     0,     2,     2,     0,     2,     0,     2,     1,     3,
       1,     3,     2,     2,     3,     0,     0,     5,     1,     2,
       5,     5,     5,     6,     2,     1,     1,     1,     2,     3,
       2,     3,     4,     1,     1,     0,     1,     1,     1,     0,
       1,     3,     8,     7,     4,     3,     5,     0,     0,     9,
       0,     0,     9,     0,     0,     9,     0,     0,     6,     5,
       8,    10,     1,     2,     3,     4,     1,     2,     3,     1,
       1,     1,     2,     2,     2,     2,     4,     1,     3,     0,
       4,     7,     7,     3,     1,     1,     1,     2,     1,     1,
       1,     1,     1,     1,     3,     3,     3,     3,     3,     3,
       3,     3,     3,     3,     3,     3,     3,     3,     3,     3,
       3,     3,     3,     3,     3,     3,     3,     3,     3,     6,
       8,     6,     5,     6,     8,     8,     6,     1,     4,     2,
       0,     0,     7,     0,     0,     8,     3,     4,     3,     5,
       6,     5,     6,     8,     8,     6,     5,     6,     0,     0,
       5,     3,     4,     4,     5,     4,     3,     4,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     2,     2,     2,     2,     3,     3,     3,     3,     3,
       3,     3,     3,     3,     3,     3,     3,     3,     3,     3,
       3,     3,     3,     3,     3,     3,     3,     2,     2,     2,
       2,     4,     3,     4,     5,     4,     4,     5,     4,     3,
       4,     3,     1,     1,     2,     4,     4,     0,     0,     9,
       1,     3,     3,     5,     0,     0,     8,     3,     3,     0,
       0,     8,     3,     3,     3,     0,     0,     8,     3,     3,
       0,     0,     8,     3,     4,     0,     0,     9,     4,     3,
       0,     0,     8,     3,     1,     1,     1,     1,     1,     1,
       1,     3,     3,     3,     1,     4,     3,     3,     3,     7,
       8,     7,     4,     4,     4,     4,     4,     1,     6,     7,
       6,     6,     7,     6,     7,     6,     6,     6,     7,     6,
       6,     6,     5,     0,     1,     0,     1,     1,     0,     1,
       0,     1,     1,     0,     1,     5,     0,     2,     6,     0,
       4,     0,     9,     0,    11,     3,     3,     4,     1,     1,
       3,     3,     3,     1,     3,     1,     3,     0,     1,     3,
       3,     1,     1,     3,     0,     1,     3,     1,     1,     1,
       2,     3,     3,     5,     1,     1,     1,     1,     1,     0,
       1,     1,     4,     3,     3,     6,     5,     1,     3,     0,
       2,     2,     4,     6,     5,     4,     6,     5,     0,     1,
       0,     1,     1,     0,     2,     0,     4,     6,     0,     6,
       1,     3,     1,     2,     0,     1,     3,     0,     1,     1,
       0,     5,     3,     3,     0,     6,     0,     1,     1,     1,
       0,     2,     0,     1,     1,     2,     0,     1,     0,     0,
       0,    13,     0,     2,     0,     1,     3,     1,     1,     2,
       2,     0,     1,     1,     1,     3,     0,     0,     0,     9,
       1,     4,     3,     3,     6,     5,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     1,     4,     4,     1,     3,
       3,     0,     1,     3,     3,     5,     0,     2,     2,     2,
       2,     4,     0,     0,     7,     1,     1,     1,     3,     3,
       2,     4,     3,     1,     2,     0,     4,     1,     1,     1,
       1,     0,     0,     6,     4,     4,     3,     0,     0,     7,
       0,     0,     8,     4,     2,     2,     3,     2,     3,     2,
       2,     3,     3,     3,     2,     0,     0,     6,     2,     0,
       0,     6,     0,     0,     6,     0,     0,     6,     1,     0,
       0,     6,     0,     0,     7,     1,     0,     0,     6,     0,
       0,     7,     1,     0,     0,     6,     0,     0,     7,     0,
       0,     6,     0,     0,     6,     1,     3,     3,     0,     0,
       0,     0,    12,     0,     0,     0,     0,    12,     0,     0,
       0,     0,    13,     1,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     3,     3,     5,     5,     6,
       6,     8,     8,     0,     1,     2,     3,     5,     1,     2,
       1,     0,     0,     1,     0,     0,    10,     0,     0,    10,
       0,     0,    10,     0,     0,    11,     0,     0,     7,     5,
       0,     0,    10,     3,     0,     0,    11,     0,     0,    11,
       0,     0,    10,     5,     0,     0,     9,     5,     0,     0,
      10,     1,     3,     0,     5,     5,     7,     9,     0,     3,
       0,     1,    11,    12,    13
};


enum { YYENOMEM = -2 };

#define yyerrok         (yyerrstatus = 0)
#define yyclearin       (yychar = DAS2_YYEMPTY)

#define YYACCEPT        goto yyacceptlab
#define YYABORT         goto yyabortlab
#define YYERROR         goto yyerrorlab
#define YYNOMEM         goto yyexhaustedlab


#define YYRECOVERING()  (!!yyerrstatus)

#define YYBACKUP(Token, Value)                                    \
  do                                                              \
    if (yychar == DAS2_YYEMPTY)                                        \
      {                                                           \
        yychar = (Token);                                         \
        yylval = (Value);                                         \
        YYPOPSTACK (yylen);                                       \
        yystate = *yyssp;                                         \
        goto yybackup;                                            \
      }                                                           \
    else                                                          \
      {                                                           \
        yyerror (&yylloc, scanner, YY_("syntax error: cannot back up")); \
        YYERROR;                                                  \
      }                                                           \
  while (0)

/* Backward compatibility with an undocumented macro.
   Use DAS2_YYerror or DAS2_YYUNDEF. */
#define YYERRCODE DAS2_YYUNDEF

/* YYLLOC_DEFAULT -- Set CURRENT to span from RHS[1] to RHS[N].
   If N is 0, then set CURRENT to the empty location which ends
   the previous symbol: RHS[0] (always defined).  */

#ifndef YYLLOC_DEFAULT
# define YYLLOC_DEFAULT(Current, Rhs, N)                                \
    do                                                                  \
      if (N)                                                            \
        {                                                               \
          (Current).first_line   = YYRHSLOC (Rhs, 1).first_line;        \
          (Current).first_column = YYRHSLOC (Rhs, 1).first_column;      \
          (Current).last_line    = YYRHSLOC (Rhs, N).last_line;         \
          (Current).last_column  = YYRHSLOC (Rhs, N).last_column;       \
        }                                                               \
      else                                                              \
        {                                                               \
          (Current).first_line   = (Current).last_line   =              \
            YYRHSLOC (Rhs, 0).last_line;                                \
          (Current).first_column = (Current).last_column =              \
            YYRHSLOC (Rhs, 0).last_column;                              \
        }                                                               \
    while (0)
#endif

#define YYRHSLOC(Rhs, K) ((Rhs)[K])


/* Enable debugging if requested.  */
#if DAS2_YYDEBUG

# ifndef YYFPRINTF
#  include <stdio.h> /* INFRINGES ON USER NAME SPACE */
#  define YYFPRINTF fprintf
# endif

# define YYDPRINTF(Args)                        \
do {                                            \
  if (yydebug)                                  \
    YYFPRINTF Args;                             \
} while (0)


/* YYLOCATION_PRINT -- Print the location on the stream.
   This macro was not mandated originally: define only if we know
   we won't break user code: when these are the locations we know.  */

# ifndef YYLOCATION_PRINT

#  if defined YY_LOCATION_PRINT

   /* Temporary convenience wrapper in case some people defined the
      undocumented and private YY_LOCATION_PRINT macros.  */
#   define YYLOCATION_PRINT(File, Loc)  YY_LOCATION_PRINT(File, *(Loc))

#  elif defined DAS2_YYLTYPE_IS_TRIVIAL && DAS2_YYLTYPE_IS_TRIVIAL

/* Print *YYLOCP on YYO.  Private, do not rely on its existence. */

YY_ATTRIBUTE_UNUSED
static int
yy_location_print_ (FILE *yyo, YYLTYPE const * const yylocp)
{
  int res = 0;
  int end_col = 0 != yylocp->last_column ? yylocp->last_column - 1 : 0;
  if (0 <= yylocp->first_line)
    {
      res += YYFPRINTF (yyo, "%d", yylocp->first_line);
      if (0 <= yylocp->first_column)
        res += YYFPRINTF (yyo, ".%d", yylocp->first_column);
    }
  if (0 <= yylocp->last_line)
    {
      if (yylocp->first_line < yylocp->last_line)
        {
          res += YYFPRINTF (yyo, "-%d", yylocp->last_line);
          if (0 <= end_col)
            res += YYFPRINTF (yyo, ".%d", end_col);
        }
      else if (0 <= end_col && yylocp->first_column < end_col)
        res += YYFPRINTF (yyo, "-%d", end_col);
    }
  return res;
}

#   define YYLOCATION_PRINT  yy_location_print_

    /* Temporary convenience wrapper in case some people defined the
       undocumented and private YY_LOCATION_PRINT macros.  */
#   define YY_LOCATION_PRINT(File, Loc)  YYLOCATION_PRINT(File, &(Loc))

#  else

#   define YYLOCATION_PRINT(File, Loc) ((void) 0)
    /* Temporary convenience wrapper in case some people defined the
       undocumented and private YY_LOCATION_PRINT macros.  */
#   define YY_LOCATION_PRINT  YYLOCATION_PRINT

#  endif
# endif /* !defined YYLOCATION_PRINT */


# define YY_SYMBOL_PRINT(Title, Kind, Value, Location)                    \
do {                                                                      \
  if (yydebug)                                                            \
    {                                                                     \
      YYFPRINTF (stderr, "%s ", Title);                                   \
      yy_symbol_print (stderr,                                            \
                  Kind, Value, Location, scanner); \
      YYFPRINTF (stderr, "\n");                                           \
    }                                                                     \
} while (0)


/*-----------------------------------.
| Print this symbol's value on YYO.  |
`-----------------------------------*/

static void
yy_symbol_value_print (FILE *yyo,
                       yysymbol_kind_t yykind, YYSTYPE const * const yyvaluep, YYLTYPE const * const yylocationp, yyscan_t scanner)
{
  FILE *yyoutput = yyo;
  YY_USE (yyoutput);
  YY_USE (yylocationp);
  YY_USE (scanner);
  if (!yyvaluep)
    return;
  YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
  YY_USE (yykind);
  YY_IGNORE_MAYBE_UNINITIALIZED_END
}


/*---------------------------.
| Print this symbol on YYO.  |
`---------------------------*/

static void
yy_symbol_print (FILE *yyo,
                 yysymbol_kind_t yykind, YYSTYPE const * const yyvaluep, YYLTYPE const * const yylocationp, yyscan_t scanner)
{
  YYFPRINTF (yyo, "%s %s (",
             yykind < YYNTOKENS ? "token" : "nterm", yysymbol_name (yykind));

  YYLOCATION_PRINT (yyo, yylocationp);
  YYFPRINTF (yyo, ": ");
  yy_symbol_value_print (yyo, yykind, yyvaluep, yylocationp, scanner);
  YYFPRINTF (yyo, ")");
}

/*------------------------------------------------------------------.
| yy_stack_print -- Print the state stack from its BOTTOM up to its |
| TOP (included).                                                   |
`------------------------------------------------------------------*/

static void
yy_stack_print (yy_state_t *yybottom, yy_state_t *yytop)
{
  YYFPRINTF (stderr, "Stack now");
  for (; yybottom <= yytop; yybottom++)
    {
      int yybot = *yybottom;
      YYFPRINTF (stderr, " %d", yybot);
    }
  YYFPRINTF (stderr, "\n");
}

# define YY_STACK_PRINT(Bottom, Top)                            \
do {                                                            \
  if (yydebug)                                                  \
    yy_stack_print ((Bottom), (Top));                           \
} while (0)


/*------------------------------------------------.
| Report that the YYRULE is going to be reduced.  |
`------------------------------------------------*/

static void
yy_reduce_print (yy_state_t *yyssp, YYSTYPE *yyvsp, YYLTYPE *yylsp,
                 int yyrule, yyscan_t scanner)
{
  int yylno = yyrline[yyrule];
  int yynrhs = yyr2[yyrule];
  int yyi;
  YYFPRINTF (stderr, "Reducing stack by rule %d (line %d):\n",
             yyrule - 1, yylno);
  /* The symbols being reduced.  */
  for (yyi = 0; yyi < yynrhs; yyi++)
    {
      YYFPRINTF (stderr, "   $%d = ", yyi + 1);
      yy_symbol_print (stderr,
                       YY_ACCESSING_SYMBOL (+yyssp[yyi + 1 - yynrhs]),
                       &yyvsp[(yyi + 1) - (yynrhs)],
                       &(yylsp[(yyi + 1) - (yynrhs)]), scanner);
      YYFPRINTF (stderr, "\n");
    }
}

# define YY_REDUCE_PRINT(Rule)          \
do {                                    \
  if (yydebug)                          \
    yy_reduce_print (yyssp, yyvsp, yylsp, Rule, scanner); \
} while (0)

/* Nonzero means print parse trace.  It is left uninitialized so that
   multiple parsers can coexist.  */
int yydebug;
#else /* !DAS2_YYDEBUG */
# define YYDPRINTF(Args) ((void) 0)
# define YY_SYMBOL_PRINT(Title, Kind, Value, Location)
# define YY_STACK_PRINT(Bottom, Top)
# define YY_REDUCE_PRINT(Rule)
#endif /* !DAS2_YYDEBUG */


/* YYINITDEPTH -- initial size of the parser's stacks.  */
#ifndef YYINITDEPTH
# define YYINITDEPTH 200
#endif

/* YYMAXDEPTH -- maximum size the stacks can grow to (effective only
   if the built-in stack extension method is used).

   Do not make this value too large; the results are undefined if
   YYSTACK_ALLOC_MAXIMUM < YYSTACK_BYTES (YYMAXDEPTH)
   evaluated with infinite-precision integer arithmetic.  */

#ifndef YYMAXDEPTH
# define YYMAXDEPTH 10000
#endif


/* Context of a parse error.  */
typedef struct
{
  yy_state_t *yyssp;
  yysymbol_kind_t yytoken;
  YYLTYPE *yylloc;
} yypcontext_t;

/* Put in YYARG at most YYARGN of the expected tokens given the
   current YYCTX, and return the number of tokens stored in YYARG.  If
   YYARG is null, return the number of expected tokens (guaranteed to
   be less than YYNTOKENS).  Return YYENOMEM on memory exhaustion.
   Return 0 if there are more than YYARGN expected tokens, yet fill
   YYARG up to YYARGN. */
static int
yypcontext_expected_tokens (const yypcontext_t *yyctx,
                            yysymbol_kind_t yyarg[], int yyargn)
{
  /* Actual size of YYARG. */
  int yycount = 0;
  int yyn = yypact[+*yyctx->yyssp];
  if (!yypact_value_is_default (yyn))
    {
      /* Start YYX at -YYN if negative to avoid negative indexes in
         YYCHECK.  In other words, skip the first -YYN actions for
         this state because they are default actions.  */
      int yyxbegin = yyn < 0 ? -yyn : 0;
      /* Stay within bounds of both yycheck and yytname.  */
      int yychecklim = YYLAST - yyn + 1;
      int yyxend = yychecklim < YYNTOKENS ? yychecklim : YYNTOKENS;
      int yyx;
      for (yyx = yyxbegin; yyx < yyxend; ++yyx)
        if (yycheck[yyx + yyn] == yyx && yyx != YYSYMBOL_YYerror
            && !yytable_value_is_error (yytable[yyx + yyn]))
          {
            if (!yyarg)
              ++yycount;
            else if (yycount == yyargn)
              return 0;
            else
              yyarg[yycount++] = YY_CAST (yysymbol_kind_t, yyx);
          }
    }
  if (yyarg && yycount == 0 && 0 < yyargn)
    yyarg[0] = YYSYMBOL_YYEMPTY;
  return yycount;
}




#ifndef yystrlen
# if defined __GLIBC__ && defined _STRING_H
#  define yystrlen(S) (YY_CAST (YYPTRDIFF_T, strlen (S)))
# else
/* Return the length of YYSTR.  */
static YYPTRDIFF_T
yystrlen (const char *yystr)
{
  YYPTRDIFF_T yylen;
  for (yylen = 0; yystr[yylen]; yylen++)
    continue;
  return yylen;
}
# endif
#endif

#ifndef yystpcpy
# if defined __GLIBC__ && defined _STRING_H && defined _GNU_SOURCE
#  define yystpcpy stpcpy
# else
/* Copy YYSRC to YYDEST, returning the address of the terminating '\0' in
   YYDEST.  */
static char *
yystpcpy (char *yydest, const char *yysrc)
{
  char *yyd = yydest;
  const char *yys = yysrc;

  while ((*yyd++ = *yys++) != '\0')
    continue;

  return yyd - 1;
}
# endif
#endif

#ifndef yytnamerr
/* Copy to YYRES the contents of YYSTR after stripping away unnecessary
   quotes and backslashes, so that it's suitable for yyerror.  The
   heuristic is that double-quoting is unnecessary unless the string
   contains an apostrophe, a comma, or backslash (other than
   backslash-backslash).  YYSTR is taken from yytname.  If YYRES is
   null, do not copy; instead, return the length of what the result
   would have been.  */
static YYPTRDIFF_T
yytnamerr (char *yyres, const char *yystr)
{
  if (*yystr == '"')
    {
      YYPTRDIFF_T yyn = 0;
      char const *yyp = yystr;
      for (;;)
        switch (*++yyp)
          {
          case '\'':
          case ',':
            goto do_not_strip_quotes;

          case '\\':
            if (*++yyp != '\\')
              goto do_not_strip_quotes;
            else
              goto append;

          append:
          default:
            if (yyres)
              yyres[yyn] = *yyp;
            yyn++;
            break;

          case '"':
            if (yyres)
              yyres[yyn] = '\0';
            return yyn;
          }
    do_not_strip_quotes: ;
    }

  if (yyres)
    return yystpcpy (yyres, yystr) - yyres;
  else
    return yystrlen (yystr);
}
#endif


static int
yy_syntax_error_arguments (const yypcontext_t *yyctx,
                           yysymbol_kind_t yyarg[], int yyargn)
{
  /* Actual size of YYARG. */
  int yycount = 0;
  /* There are many possibilities here to consider:
     - If this state is a consistent state with a default action, then
       the only way this function was invoked is if the default action
       is an error action.  In that case, don't check for expected
       tokens because there are none.
     - The only way there can be no lookahead present (in yychar) is if
       this state is a consistent state with a default action.  Thus,
       detecting the absence of a lookahead is sufficient to determine
       that there is no unexpected or expected token to report.  In that
       case, just report a simple "syntax error".
     - Don't assume there isn't a lookahead just because this state is a
       consistent state with a default action.  There might have been a
       previous inconsistent state, consistent state with a non-default
       action, or user semantic action that manipulated yychar.
     - Of course, the expected token list depends on states to have
       correct lookahead information, and it depends on the parser not
       to perform extra reductions after fetching a lookahead from the
       scanner and before detecting a syntax error.  Thus, state merging
       (from LALR or IELR) and default reductions corrupt the expected
       token list.  However, the list is correct for canonical LR with
       one exception: it will still contain any token that will not be
       accepted due to an error action in a later state.
  */
  if (yyctx->yytoken != YYSYMBOL_YYEMPTY)
    {
      int yyn;
      if (yyarg)
        yyarg[yycount] = yyctx->yytoken;
      ++yycount;
      yyn = yypcontext_expected_tokens (yyctx,
                                        yyarg ? yyarg + 1 : yyarg, yyargn - 1);
      if (yyn == YYENOMEM)
        return YYENOMEM;
      else
        yycount += yyn;
    }
  return yycount;
}

/* Copy into *YYMSG, which is of size *YYMSG_ALLOC, an error message
   about the unexpected token YYTOKEN for the state stack whose top is
   YYSSP.

   Return 0 if *YYMSG was successfully written.  Return -1 if *YYMSG is
   not large enough to hold the message.  In that case, also set
   *YYMSG_ALLOC to the required number of bytes.  Return YYENOMEM if the
   required number of bytes is too large to store.  */
static int
yysyntax_error (YYPTRDIFF_T *yymsg_alloc, char **yymsg,
                const yypcontext_t *yyctx)
{
  enum { YYARGS_MAX = 5 };
  /* Internationalized format string. */
  const char *yyformat = YY_NULLPTR;
  /* Arguments of yyformat: reported tokens (one for the "unexpected",
     one per "expected"). */
  yysymbol_kind_t yyarg[YYARGS_MAX];
  /* Cumulated lengths of YYARG.  */
  YYPTRDIFF_T yysize = 0;

  /* Actual size of YYARG. */
  int yycount = yy_syntax_error_arguments (yyctx, yyarg, YYARGS_MAX);
  if (yycount == YYENOMEM)
    return YYENOMEM;

  switch (yycount)
    {
#define YYCASE_(N, S)                       \
      case N:                               \
        yyformat = S;                       \
        break
    default: /* Avoid compiler warnings. */
      YYCASE_(0, YY_("syntax error"));
      YYCASE_(1, YY_("syntax error, unexpected %s"));
      YYCASE_(2, YY_("syntax error, unexpected %s, expecting %s"));
      YYCASE_(3, YY_("syntax error, unexpected %s, expecting %s or %s"));
      YYCASE_(4, YY_("syntax error, unexpected %s, expecting %s or %s or %s"));
      YYCASE_(5, YY_("syntax error, unexpected %s, expecting %s or %s or %s or %s"));
#undef YYCASE_
    }

  /* Compute error message size.  Don't count the "%s"s, but reserve
     room for the terminator.  */
  yysize = yystrlen (yyformat) - 2 * yycount + 1;
  {
    int yyi;
    for (yyi = 0; yyi < yycount; ++yyi)
      {
        YYPTRDIFF_T yysize1
          = yysize + yytnamerr (YY_NULLPTR, yytname[yyarg[yyi]]);
        if (yysize <= yysize1 && yysize1 <= YYSTACK_ALLOC_MAXIMUM)
          yysize = yysize1;
        else
          return YYENOMEM;
      }
  }

  if (*yymsg_alloc < yysize)
    {
      *yymsg_alloc = 2 * yysize;
      if (! (yysize <= *yymsg_alloc
             && *yymsg_alloc <= YYSTACK_ALLOC_MAXIMUM))
        *yymsg_alloc = YYSTACK_ALLOC_MAXIMUM;
      return -1;
    }

  /* Avoid sprintf, as that infringes on the user's name space.
     Don't have undefined behavior even if the translation
     produced a string with the wrong number of "%s"s.  */
  {
    char *yyp = *yymsg;
    int yyi = 0;
    while ((*yyp = *yyformat) != '\0')
      if (*yyp == '%' && yyformat[1] == 's' && yyi < yycount)
        {
          yyp += yytnamerr (yyp, yytname[yyarg[yyi++]]);
          yyformat += 2;
        }
      else
        {
          ++yyp;
          ++yyformat;
        }
  }
  return 0;
}


/*-----------------------------------------------.
| Release the memory associated to this symbol.  |
`-----------------------------------------------*/

static void
yydestruct (const char *yymsg,
            yysymbol_kind_t yykind, YYSTYPE *yyvaluep, YYLTYPE *yylocationp, yyscan_t scanner)
{
  YY_USE (yyvaluep);
  YY_USE (yylocationp);
  YY_USE (scanner);
  if (!yymsg)
    yymsg = "Deleting";
  YY_SYMBOL_PRINT (yymsg, yykind, yyvaluep, yylocationp);

  YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
  switch (yykind)
    {
    case YYSYMBOL_NAME: /* "name"  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_module_name: /* module_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_character_sequence: /* character_sequence  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_string_constant: /* string_constant  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_format_string: /* format_string  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_optional_format_string: /* optional_format_string  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_string_builder_body: /* string_builder_body  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_string_builder: /* string_builder  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_reader: /* expr_reader  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_require_module_name: /* require_module_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_optional_require_guard: /* optional_require_guard  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_expression_label: /* expression_label  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_goto: /* expression_goto  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_else: /* expression_else  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_else_one_liner: /* expression_else_one_liner  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_if_one_liner: /* expression_if_one_liner  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_if_block: /* expression_if_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_else_block: /* expression_else_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_if_then_else: /* expression_if_then_else  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_if_then_else_oneliner: /* expression_if_then_else_oneliner  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_for_variable_name_with_pos_list: /* for_variable_name_with_pos_list  */
            { delete ((*yyvaluep).pNameWithPosList); }
        break;

    case YYSYMBOL_expression_for_loop: /* expression_for_loop  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_unsafe: /* expression_unsafe  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_while_loop: /* expression_while_loop  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_with: /* expression_with  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_with_alias: /* expression_with_alias  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_annotation_argument_value: /* annotation_argument_value  */
            { delete ((*yyvaluep).aa); }
        break;

    case YYSYMBOL_annotation_argument_value_list: /* annotation_argument_value_list  */
            { delete ((*yyvaluep).aaList); }
        break;

    case YYSYMBOL_annotation_argument_name: /* annotation_argument_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_annotation_argument: /* annotation_argument  */
            { delete ((*yyvaluep).aa); }
        break;

    case YYSYMBOL_annotation_argument_list: /* annotation_argument_list  */
            { delete ((*yyvaluep).aaList); }
        break;

    case YYSYMBOL_metadata_argument_list: /* metadata_argument_list  */
            { delete ((*yyvaluep).aaList); }
        break;

    case YYSYMBOL_optional_for_annotations: /* optional_for_annotations  */
            { delete ((*yyvaluep).aaList); }
        break;

    case YYSYMBOL_annotation_declaration_name: /* annotation_declaration_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_annotation_declaration_basic: /* annotation_declaration_basic  */
            { /* gc owns AnnotationDeclaration */ }
        break;

    case YYSYMBOL_annotation_declaration: /* annotation_declaration  */
            { /* gc owns AnnotationDeclaration */ }
        break;

    case YYSYMBOL_annotation_list: /* annotation_list  */
            { delete ((*yyvaluep).faList); }
        break;

    case YYSYMBOL_optional_annotation_list: /* optional_annotation_list  */
            { delete ((*yyvaluep).faList); }
        break;

    case YYSYMBOL_optional_annotation_list_with_emit_semis: /* optional_annotation_list_with_emit_semis  */
            { delete ((*yyvaluep).faList); }
        break;

    case YYSYMBOL_optional_function_argument_list: /* optional_function_argument_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_optional_function_type: /* optional_function_type  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_function_name: /* function_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_das_type_name: /* das_type_name  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_function_declaration_header: /* function_declaration_header  */
            { ((*yyvaluep).pFuncDecl)->delRef(); }
        break;

    case YYSYMBOL_function_declaration: /* function_declaration  */
            { ((*yyvaluep).pFuncDecl)->delRef(); }
        break;

    case YYSYMBOL_expression_block_finally: /* expression_block_finally  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_block: /* expression_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_call_pipe_no_bracket: /* expr_call_pipe_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_data_block: /* data_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_data_element_name: /* data_element_name  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_data_element: /* data_element  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_any: /* expression_any  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expressions: /* expressions  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_optional_expr_list: /* optional_expr_list  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_optional_expr_map_tuple_list: /* optional_expr_map_tuple_list  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_type_declaration_no_options_list: /* type_declaration_no_options_list  */
            { deleteTypeDeclarationList(((*yyvaluep).pTypeDeclList)); }
        break;

    case YYSYMBOL_name_in_namespace: /* name_in_namespace  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_expression_delete: /* expression_delete  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_new_type_declaration: /* new_type_declaration  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_expr_new: /* expr_new  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_break: /* expression_break  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_continue: /* expression_continue  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_return: /* expression_return  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_yield: /* expression_yield  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expression_try_catch: /* expression_try_catch  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_tuple_expansion: /* tuple_expansion  */
            { delete ((*yyvaluep).pNameList); }
        break;

    case YYSYMBOL_tuple_expansion_variable_declaration: /* tuple_expansion_variable_declaration  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_expression_let: /* expression_let  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_cast: /* expr_cast  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_type_decl: /* expr_type_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_type_info: /* expr_type_info  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_list: /* expr_list  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_block_or_simple_block: /* block_or_simple_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_capture_entry: /* capture_entry  */
            { delete ((*yyvaluep).pCapt); }
        break;

    case YYSYMBOL_capture_list: /* capture_list  */
            { delete ((*yyvaluep).pCaptList); }
        break;

    case YYSYMBOL_optional_capture_list: /* optional_capture_list  */
            { delete ((*yyvaluep).pCaptList); }
        break;

    case YYSYMBOL_expr_full_block: /* expr_full_block  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_full_block_assumed_piped: /* expr_full_block_assumed_piped  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_numeric_const: /* expr_numeric_const  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_assign_no_bracket: /* expr_assign_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_named_call: /* expr_named_call  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_method_call_no_bracket: /* expr_method_call_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_func_addr_name: /* func_addr_name  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_func_addr_expr: /* func_addr_expr  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_field_no_bracket: /* expr_field_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_call: /* expr_call  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr: /* expr  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_no_bracket: /* expr_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_generator: /* expr_generator  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_mtag_no_bracket: /* expr_mtag_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_optional_field_annotation: /* optional_field_annotation  */
            { delete ((*yyvaluep).aaList); }
        break;

    case YYSYMBOL_structure_variable_declaration: /* structure_variable_declaration  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_struct_variable_declaration_list: /* struct_variable_declaration_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_function_argument_declaration_no_type: /* function_argument_declaration_no_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_function_argument_declaration_type: /* function_argument_declaration_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_function_argument_list: /* function_argument_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_tuple_type: /* tuple_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_tuple_type_list: /* tuple_type_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_tuple_alias_type_list: /* tuple_alias_type_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_variant_type: /* variant_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_variant_type_list: /* variant_type_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_variant_alias_type_list: /* variant_alias_type_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_variable_declaration_no_type: /* variable_declaration_no_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_variable_declaration_type: /* variable_declaration_type  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_variable_declaration: /* variable_declaration  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_let_variable_name_with_pos_list: /* let_variable_name_with_pos_list  */
            { delete ((*yyvaluep).pNameWithPosList); }
        break;

    case YYSYMBOL_global_let_variable_name_with_pos_list: /* global_let_variable_name_with_pos_list  */
            { delete ((*yyvaluep).pNameWithPosList); }
        break;

    case YYSYMBOL_variable_declaration_list: /* variable_declaration_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_let_variable_declaration: /* let_variable_declaration  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_global_let_variable_declaration: /* global_let_variable_declaration  */
            { delete ((*yyvaluep).pVarDecl); }
        break;

    case YYSYMBOL_global_variable_declaration_list: /* global_variable_declaration_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_enum_expression: /* enum_expression  */
            { delete ((*yyvaluep).pEnumPair); }
        break;

    case YYSYMBOL_enum_list: /* enum_list  */
            { /* gc owns Enumeration */ }
        break;

    case YYSYMBOL_enum_name: /* enum_name  */
            { /* $$->delRef(); // if enum rule returns, module already has the link */ }
        break;

    case YYSYMBOL_optional_structure_parent: /* optional_structure_parent  */
            { delete ((*yyvaluep).s); }
        break;

    case YYSYMBOL_optional_struct_variable_declaration_list: /* optional_struct_variable_declaration_list  */
            { deleteVariableDeclarationList(((*yyvaluep).pVarDeclList)); }
        break;

    case YYSYMBOL_variable_name_with_pos_list: /* variable_name_with_pos_list  */
            { delete ((*yyvaluep).pNameWithPosList); }
        break;

    case YYSYMBOL_structure_type_declaration: /* structure_type_declaration  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_auto_type_declaration: /* auto_type_declaration  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_bitfield_bits: /* bitfield_bits  */
            { delete ((*yyvaluep).pNameList); }
        break;

    case YYSYMBOL_bitfield_alias_bits: /* bitfield_alias_bits  */
            { deleteNameExprList(((*yyvaluep).pNameExprList)); }
        break;

    case YYSYMBOL_bitfield_type_declaration: /* bitfield_type_declaration  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_table_type_pair: /* table_type_pair  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_dim_list: /* dim_list  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_type_declaration_no_options: /* type_declaration_no_options  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_optional_expr_list_in_braces: /* optional_expr_list_in_braces  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_type_declaration_no_options_no_dim: /* type_declaration_no_options_no_dim  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_type_declaration: /* type_declaration  */
            { /* gc owns TypeDecl */ }
        break;

    case YYSYMBOL_make_decl: /* make_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_decl_no_bracket: /* make_decl_no_bracket  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_struct_fields: /* make_struct_fields  */
            { /* gc owns MakeStruct */ }
        break;

    case YYSYMBOL_make_variant_dim: /* make_variant_dim  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_struct_single: /* make_struct_single  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_struct_dim_list: /* make_struct_dim_list  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_struct_dim_decl: /* make_struct_dim_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_optional_make_struct_dim_decl: /* optional_make_struct_dim_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_struct_decl: /* make_struct_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_tuple_call: /* make_tuple_call  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_dim_decl: /* make_dim_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_expr_map_tuple_list: /* expr_map_tuple_list  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_table_decl: /* make_table_decl  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_make_table_call: /* make_table_call  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_array_comprehension_where: /* array_comprehension_where  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_table_comprehension: /* table_comprehension  */
            { /* gc_node; */ }
        break;

    case YYSYMBOL_array_comprehension: /* array_comprehension  */
            { /* gc_node; */ }
        break;

      default:
        break;
    }
  YY_IGNORE_MAYBE_UNINITIALIZED_END
}






/*----------.
| yyparse.  |
`----------*/

int
yyparse (yyscan_t scanner)
{
/* Lookahead token kind.  */
int yychar;


/* The semantic value of the lookahead symbol.  */
/* Default value used for initialization, for pacifying older GCCs
   or non-GCC compilers.  */
YY_INITIAL_VALUE (static YYSTYPE yyval_default;)
YYSTYPE yylval YY_INITIAL_VALUE (= yyval_default);

/* Location data for the lookahead symbol.  */
static YYLTYPE yyloc_default
# if defined DAS2_YYLTYPE_IS_TRIVIAL && DAS2_YYLTYPE_IS_TRIVIAL
  = { 1, 1, 1, 1 }
# endif
;
YYLTYPE yylloc = yyloc_default;

    /* Number of syntax errors so far.  */
    int yynerrs = 0;

    yy_state_fast_t yystate = 0;
    /* Number of tokens to shift before error messages enabled.  */
    int yyerrstatus = 0;

    /* Refer to the stacks through separate pointers, to allow yyoverflow
       to reallocate them elsewhere.  */

    /* Their size.  */
    YYPTRDIFF_T yystacksize = YYINITDEPTH;

    /* The state stack: array, bottom, top.  */
    yy_state_t yyssa[YYINITDEPTH];
    yy_state_t *yyss = yyssa;
    yy_state_t *yyssp = yyss;

    /* The semantic value stack: array, bottom, top.  */
    YYSTYPE yyvsa[YYINITDEPTH];
    YYSTYPE *yyvs = yyvsa;
    YYSTYPE *yyvsp = yyvs;

    /* The location stack: array, bottom, top.  */
    YYLTYPE yylsa[YYINITDEPTH];
    YYLTYPE *yyls = yylsa;
    YYLTYPE *yylsp = yyls;

  int yyn;
  /* The return value of yyparse.  */
  int yyresult;
  /* Lookahead symbol kind.  */
  yysymbol_kind_t yytoken = YYSYMBOL_YYEMPTY;
  /* The variables used to return semantic value and location from the
     action routines.  */
  YYSTYPE yyval;
  YYLTYPE yyloc;

  /* The locations where the error started and ended.  */
  YYLTYPE yyerror_range[3];

  /* Buffer for error messages, and its allocated size.  */
  char yymsgbuf[128];
  char *yymsg = yymsgbuf;
  YYPTRDIFF_T yymsg_alloc = sizeof yymsgbuf;

#define YYPOPSTACK(N)   (yyvsp -= (N), yyssp -= (N), yylsp -= (N))

  /* The number of symbols on the RHS of the reduced rule.
     Keep to zero when no symbol should be popped.  */
  int yylen = 0;

  YYDPRINTF ((stderr, "Starting parse\n"));

  yychar = DAS2_YYEMPTY; /* Cause a token to be read.  */

  yylsp[0] = yylloc;
  goto yysetstate;


/*------------------------------------------------------------.
| yynewstate -- push a new state, which is found in yystate.  |
`------------------------------------------------------------*/
yynewstate:
  /* In all cases, when you get here, the value and location stacks
     have just been pushed.  So pushing a state here evens the stacks.  */
  yyssp++;


/*--------------------------------------------------------------------.
| yysetstate -- set current state (the top of the stack) to yystate.  |
`--------------------------------------------------------------------*/
yysetstate:
  YYDPRINTF ((stderr, "Entering state %d\n", yystate));
  YY_ASSERT (0 <= yystate && yystate < YYNSTATES);
  YY_IGNORE_USELESS_CAST_BEGIN
  *yyssp = YY_CAST (yy_state_t, yystate);
  YY_IGNORE_USELESS_CAST_END
  YY_STACK_PRINT (yyss, yyssp);

  if (yyss + yystacksize - 1 <= yyssp)
#if !defined yyoverflow && !defined YYSTACK_RELOCATE
    YYNOMEM;
#else
    {
      /* Get the current used size of the three stacks, in elements.  */
      YYPTRDIFF_T yysize = yyssp - yyss + 1;

# if defined yyoverflow
      {
        /* Give user a chance to reallocate the stack.  Use copies of
           these so that the &'s don't force the real ones into
           memory.  */
        yy_state_t *yyss1 = yyss;
        YYSTYPE *yyvs1 = yyvs;
        YYLTYPE *yyls1 = yyls;

        /* Each stack pointer address is followed by the size of the
           data in use in that stack, in bytes.  This used to be a
           conditional around just the two extra args, but that might
           be undefined if yyoverflow is a macro.  */
        yyoverflow (YY_("memory exhausted"),
                    &yyss1, yysize * YYSIZEOF (*yyssp),
                    &yyvs1, yysize * YYSIZEOF (*yyvsp),
                    &yyls1, yysize * YYSIZEOF (*yylsp),
                    &yystacksize);
        yyss = yyss1;
        yyvs = yyvs1;
        yyls = yyls1;
      }
# else /* defined YYSTACK_RELOCATE */
      /* Extend the stack our own way.  */
      if (YYMAXDEPTH <= yystacksize)
        YYNOMEM;
      yystacksize *= 2;
      if (YYMAXDEPTH < yystacksize)
        yystacksize = YYMAXDEPTH;

      {
        yy_state_t *yyss1 = yyss;
        union yyalloc *yyptr =
          YY_CAST (union yyalloc *,
                   YYSTACK_ALLOC (YY_CAST (YYSIZE_T, YYSTACK_BYTES (yystacksize))));
        if (! yyptr)
          YYNOMEM;
        YYSTACK_RELOCATE (yyss_alloc, yyss);
        YYSTACK_RELOCATE (yyvs_alloc, yyvs);
        YYSTACK_RELOCATE (yyls_alloc, yyls);
#  undef YYSTACK_RELOCATE
        if (yyss1 != yyssa)
          YYSTACK_FREE (yyss1);
      }
# endif

      yyssp = yyss + yysize - 1;
      yyvsp = yyvs + yysize - 1;
      yylsp = yyls + yysize - 1;

      YY_IGNORE_USELESS_CAST_BEGIN
      YYDPRINTF ((stderr, "Stack size increased to %ld\n",
                  YY_CAST (long, yystacksize)));
      YY_IGNORE_USELESS_CAST_END

      if (yyss + yystacksize - 1 <= yyssp)
        YYABORT;
    }
#endif /* !defined yyoverflow && !defined YYSTACK_RELOCATE */


  if (yystate == YYFINAL)
    YYACCEPT;

  goto yybackup;


/*-----------.
| yybackup.  |
`-----------*/
yybackup:
  /* Do appropriate processing given the current state.  Read a
     lookahead token if we need one and don't already have one.  */

  /* First try to decide what to do without reference to lookahead token.  */
  yyn = yypact[yystate];
  if (yypact_value_is_default (yyn))
    goto yydefault;

  /* Not known => get a lookahead token if don't already have one.  */

  /* YYCHAR is either empty, or end-of-input, or a valid lookahead.  */
  if (yychar == DAS2_YYEMPTY)
    {
      YYDPRINTF ((stderr, "Reading a token\n"));
      yychar = yylex (&yylval, &yylloc, scanner);
    }

  if (yychar <= DAS2_YYEOF)
    {
      yychar = DAS2_YYEOF;
      yytoken = YYSYMBOL_YYEOF;
      YYDPRINTF ((stderr, "Now at end of input.\n"));
    }
  else if (yychar == DAS2_YYerror)
    {
      /* The scanner already issued an error message, process directly
         to error recovery.  But do not keep the error token as
         lookahead, it is too special and may lead us to an endless
         loop in error recovery. */
      yychar = DAS2_YYUNDEF;
      yytoken = YYSYMBOL_YYerror;
      yyerror_range[1] = yylloc;
      goto yyerrlab1;
    }
  else
    {
      yytoken = YYTRANSLATE (yychar);
      YY_SYMBOL_PRINT ("Next token is", yytoken, &yylval, &yylloc);
    }

  /* If the proper action on seeing token YYTOKEN is to reduce or to
     detect an error, take that action.  */
  yyn += yytoken;
  if (yyn < 0 || YYLAST < yyn || yycheck[yyn] != yytoken)
    goto yydefault;
  yyn = yytable[yyn];
  if (yyn <= 0)
    {
      if (yytable_value_is_error (yyn))
        goto yyerrlab;
      yyn = -yyn;
      goto yyreduce;
    }

  /* Count tokens shifted since error; after three, turn off error
     status.  */
  if (yyerrstatus)
    yyerrstatus--;

  /* Shift the lookahead token.  */
  YY_SYMBOL_PRINT ("Shifting", yytoken, &yylval, &yylloc);
  yystate = yyn;
  YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
  *++yyvsp = yylval;
  YY_IGNORE_MAYBE_UNINITIALIZED_END
  *++yylsp = yylloc;

  /* Discard the shifted token.  */
  yychar = DAS2_YYEMPTY;
  goto yynewstate;


/*-----------------------------------------------------------.
| yydefault -- do the default action for the current state.  |
`-----------------------------------------------------------*/
yydefault:
  yyn = yydefact[yystate];
  if (yyn == 0)
    goto yyerrlab;
  goto yyreduce;


/*-----------------------------.
| yyreduce -- do a reduction.  |
`-----------------------------*/
yyreduce:
  /* yyn is the number of a rule to reduce with.  */
  yylen = yyr2[yyn];

  /* If YYLEN is nonzero, implement the default value of the action:
     '$$ = $1'.

     Otherwise, the following line sets YYVAL to garbage.
     This behavior is undocumented and Bison
     users should not rely upon it.  Assigning to YYVAL
     unconditionally makes the parser a bit smaller, and it avoids a
     GCC warning that YYVAL may be used uninitialized.  */
  yyval = yyvsp[1-yylen];

  /* Default location. */
  YYLLOC_DEFAULT (yyloc, (yylsp - yylen), yylen);
  yyerror_range[1] = yyloc;
  YY_REDUCE_PRINT (yyn);
  switch (yyn)
    {
  case 3: /* program: program module_declaration  */
                                   {
            if ( yyextra->das_has_type_declarations ) {
                das2_yyerror(scanner,"module name has to be first declaration",tokAt(scanner,(yylsp[0])), CompilationError::invalid_module);
            }
        }
    break;

  case 4: /* program: program structure_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 5: /* program: program enum_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 6: /* program: program global_let  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 7: /* program: program global_function_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 11: /* program: program alias_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 12: /* program: program variant_alias_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 13: /* program: program tuple_alias_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 14: /* program: program bitfield_alias_declaration  */
                                                { yyextra->das_has_type_declarations = true; }
    break;

  case 21: /* top_level_reader_macro: expr_reader SEMICOLON  */
                                   {
        (void)(yyvsp[-1].pExpression); // gc_node — Expression, don't delete
    }
    break;

  case 22: /* optional_public_or_private_module: %empty  */
                        { (yyval.b) = yyextra->g_Program->policies.default_module_public; }
    break;

  case 23: /* optional_public_or_private_module: "public"  */
                        { (yyval.b) = true; }
    break;

  case 24: /* optional_public_or_private_module: "private"  */
                        { (yyval.b) = false; }
    break;

  case 25: /* module_name: '$'  */
                    { (yyval.s) = new string("$"); }
    break;

  case 26: /* module_name: "name"  */
                    { (yyval.s) = (yyvsp[0].s); }
    break;

  case 27: /* optional_not_required: %empty  */
        { (yyval.b) = false; }
    break;

  case 28: /* optional_not_required: '!' "inscope"  */
                        { (yyval.b) = true; }
    break;

  case 29: /* module_declaration: "module" module_name optional_shared optional_public_or_private_module optional_not_required  */
                                                                                                                                    {
        yyextra->g_Program->thisModuleName = *(yyvsp[-3].s);
        yyextra->g_Program->thisModule->isPublic = (yyvsp[-1].b);
        yyextra->g_Program->thisModule->isModule = true;
        yyextra->g_Program->thisModule->visibleEverywhere = (yyvsp[0].b);
        if ( yyextra->g_Program->thisModule->name.empty() ) {
            yyextra->g_Program->library.renameModule(yyextra->g_Program->thisModule.get(),*(yyvsp[-3].s));
        } else if ( yyextra->g_Program->thisModule->name != *(yyvsp[-3].s) ){
            das2_yyerror(scanner,"this module already has a name " + yyextra->g_Program->thisModule->name,tokAt(scanner,(yylsp[-3])),
                CompilationError::already_declared_module_name);
        }
        if ( !yyextra->g_Program->policies.ignore_shared_modules ) {
            yyextra->g_Program->promoteToBuiltin = (yyvsp[-2].b);
        }
        delete (yyvsp[-3].s);
    }
    break;

  case 30: /* character_sequence: STRING_CHARACTER  */
                                                                                  { (yyval.s) = new string(); *(yyval.s) += (yyvsp[0].ch); }
    break;

  case 31: /* character_sequence: STRING_CHARACTER_ESC  */
                                                                                  { (yyval.s) = new string(); *(yyval.s) += "\\\\"; }
    break;

  case 32: /* character_sequence: character_sequence STRING_CHARACTER  */
                                                                                  { (yyval.s) = (yyvsp[-1].s); *(yyvsp[-1].s) += (yyvsp[0].ch); }
    break;

  case 33: /* character_sequence: character_sequence STRING_CHARACTER_ESC  */
                                                                                  { (yyval.s) = (yyvsp[-1].s); *(yyvsp[-1].s) += "\\\\"; }
    break;

  case 34: /* string_constant: "start of the string" character_sequence "end of the string"  */
                                                           { (yyval.s) = (yyvsp[-1].s); }
    break;

  case 35: /* string_constant: "start of the string" "end of the string"  */
                                                           { (yyval.s) = new string(); }
    break;

  case 36: /* format_string: %empty  */
        { (yyval.s) = new string(); }
    break;

  case 37: /* format_string: format_string STRING_CHARACTER  */
                                                 { (yyval.s) = (yyvsp[-1].s); (yyvsp[-1].s)->push_back((yyvsp[0].ch)); }
    break;

  case 38: /* optional_format_string: %empty  */
        { (yyval.s) = new string(""); }
    break;

  case 39: /* $@1: %empty  */
            { das2_strfmt(scanner); }
    break;

  case 40: /* optional_format_string: ':' $@1 format_string  */
                                                         { (yyval.s) = (yyvsp[0].s); }
    break;

  case 41: /* string_builder_body: %empty  */
        {
        (yyval.pExpression) = new ExprStringBuilder(tokAt(scanner,(yyloc)));
    }
    break;

  case 42: /* string_builder_body: string_builder_body character_sequence  */
                                                                                  {
        bool err;
        auto esconst = unescapeString(*(yyvsp[0].s),&err);
        if ( err ) das2_yyerror(scanner,"invalid escape sequence",tokAt(scanner,(yylsp[-1])), CompilationError::invalid_escape);
        auto sc = new ExprConstString(tokAt(scanner,(yylsp[0])),esconst);
        delete (yyvsp[0].s);
        static_cast<ExprStringBuilder *>((yyvsp[-1].pExpression))->elements.push_back(sc);
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 43: /* string_builder_body: string_builder_body "{" expr optional_format_string "}"  */
                                                                                                                                     {
        auto se = (yyvsp[-2].pExpression);
        if ( !(yyvsp[-1].s)->empty() ) {
            auto call_fmt = new ExprCall(tokRangeAt(scanner,(yylsp[-2]),(yylsp[-1])), "_::fmt");
            call_fmt->arguments.push_back(new ExprConstString(tokAt(scanner,(yylsp[-1])),":" + *(yyvsp[-1].s)));
            call_fmt->arguments.push_back(se);
            se = call_fmt;
        }
        static_cast<ExprStringBuilder *>((yyvsp[-4].pExpression))->elements.push_back(se);
        (yyval.pExpression) = (yyvsp[-4].pExpression);
        delete (yyvsp[-1].s);
    }
    break;

  case 44: /* string_builder: "start of the string" string_builder_body "end of the string"  */
                                                                   {
        auto strb = static_cast<ExprStringBuilder *>((yyvsp[-1].pExpression));
        if ( strb->elements.size()==0 ) {
            (yyval.pExpression) = new ExprConstString(tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),"");
            // gc_node — don't delete $sb
        } else if ( strb->elements.size()==1 && strb->elements[0]->rtti_isStringConstant() ) {
            auto sconst = static_cast<ExprConstString*>(strb->elements[0]);
            (yyval.pExpression) = new ExprConstString(tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),sconst->text);
            // gc_node — don't delete $sb
        } else {
            (yyval.pExpression) = (yyvsp[-1].pExpression);
            (yyval.pExpression)->at = tokRangeAt(scanner,(yylsp[-2]),(yylsp[0]));
        }
    }
    break;

  case 45: /* reader_character_sequence: STRING_CHARACTER  */
                               {
        if ( !yyextra->g_ReaderMacro->accept(yyextra->g_Program.get(), yyextra->g_Program->thisModule.get(), yyextra->g_ReaderExpr, (yyvsp[0].ch), tokAt(scanner,(yylsp[0]))) ) {
            das2_yyend_reader(scanner);
        }
    }
    break;

  case 46: /* reader_character_sequence: reader_character_sequence STRING_CHARACTER  */
                                                                {
        if ( !yyextra->g_ReaderMacro->accept(yyextra->g_Program.get(), yyextra->g_Program->thisModule.get(), yyextra->g_ReaderExpr, (yyvsp[0].ch), tokAt(scanner,(yylsp[0]))) ) {
            das2_yyend_reader(scanner);
        }
    }
    break;

  case 47: /* $@2: %empty  */
                                        {
        auto macros = yyextra->g_Program->getReaderMacro(*(yyvsp[0].s));
        if ( macros.size()==0 ) {
            das2_yyerror(scanner,"reader macro " + *(yyvsp[0].s) + " not found",tokAt(scanner,(yylsp[0])),
                CompilationError::lookup_macro);
            if ( yychar == '~' ) {
                yyextra->g_ReaderMacro = das_unknown_reader_macro();
                yyextra->g_ReaderExpr = new ExprReader(tokAt(scanner,(yylsp[-1])),yyextra->g_ReaderMacro);
                yyclearin ;
                das2_yybegin_reader(scanner);
            }
        } else if ( macros.size()>1 ) {
            string options;
            for ( auto & x : macros ) {
                options += "\t" + x->module->name + "::" + x->name + "\n";
            }
            das2_yyerror(scanner,"too many options for the reader macro " + *(yyvsp[0].s) +  "\n" + options, tokAt(scanner,(yylsp[0])),
                CompilationError::ambiguous_macro);
        } else if ( yychar != '~' ) {
            das2_yyerror(scanner,"expecting ~ after the reader macro", tokAt(scanner,(yylsp[0])),
                CompilationError::invalid_macro);
        } else {
            yyextra->g_ReaderMacro = macros.back();
            yyextra->g_ReaderExpr = new ExprReader(tokAt(scanner,(yylsp[-1])),yyextra->g_ReaderMacro);
            yyclearin ;
            das2_yybegin_reader(scanner);
        }
    }
    break;

  case 48: /* expr_reader: '%' name_in_namespace $@2 reader_character_sequence  */
                                     {
        yyextra->g_ReaderExpr->at = tokRangeAt(scanner,(yylsp[-3]),(yylsp[0]));
        (yyval.pExpression) = yyextra->g_ReaderExpr;
        int thisLine = 0;
        FileInfo * info = nullptr;
        if ( auto seqt = yyextra->g_ReaderMacro->suffix(yyextra->g_Program.get(), yyextra->g_Program->thisModule.get(), yyextra->g_ReaderExpr, thisLine, info, tokAt(scanner,(yylsp[0]))) ) {
            das2_accept_sequence(scanner,seqt,strlen(seqt),thisLine,info,yyextra->g_ReaderExpr->at);
            yylloc.first_column = (yylsp[0]).first_column;
            yylloc.first_line = (yylsp[0]).first_line;
            yylloc.last_column = (yylsp[0]).last_column;
            yylloc.last_line = (yylsp[0]).last_line;
        }
        delete (yyvsp[-2].s);
        yyextra->g_ReaderMacro = nullptr;
        yyextra->g_ReaderExpr = nullptr;
    }
    break;

  case 49: /* options_declaration: "options" annotation_argument_list  */
                                                   {
        for ( auto & opt : *(yyvsp[0].aaList) ) {
            if ( yyextra->g_Access->isOptionAllowed(opt.name, yyextra->g_Program->thisModule->fileName) ) {
                if ( yyextra->g_Access->isOptionBlocked(opt.name, yyextra->g_Program->thisModule->fileName) ) {
                    // blocked: ok to write, silently ignored (not applied)
                } else {
                    yyextra->g_Program->options.push_back(opt);
                }
            } else {
                das2_yyerror(scanner,"option " + opt.name + " is not allowed here",
                    tokAt(scanner,(yylsp[0])), CompilationError::invalid_options);
            }
        }
        delete (yyvsp[0].aaList);
    }
    break;

  case 51: /* require_module_name: "name"  */
                   {
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 52: /* require_module_name: '%' require_module_name  */
                                     {
        *(yyvsp[0].s) = "%" + *(yyvsp[0].s);
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 53: /* require_module_name: '.' '/' require_module_name  */
                                         {
        *(yyvsp[0].s) = "./" + *(yyvsp[0].s);
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 54: /* require_module_name: ".." '/' require_module_name  */
                                            {
        *(yyvsp[0].s) = "../" + *(yyvsp[0].s);
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 55: /* require_module_name: '%' '/' require_module_name  */
                                         {
        *(yyvsp[0].s) = "%/" + *(yyvsp[0].s);
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 56: /* require_module_name: require_module_name '.' "name"  */
                                                {
        *(yyvsp[-2].s) += ".";
        *(yyvsp[-2].s) += *(yyvsp[0].s);
        delete (yyvsp[0].s);
        (yyval.s) = (yyvsp[-2].s);
    }
    break;

  case 57: /* require_module_name: require_module_name '/' "name"  */
                                                {
        *(yyvsp[-2].s) += "/";
        *(yyvsp[-2].s) += *(yyvsp[0].s);
        delete (yyvsp[0].s);
        (yyval.s) = (yyvsp[-2].s);
    }
    break;

  case 58: /* optional_require_guard: %empty  */
                                            { (yyval.s) = nullptr; }
    break;

  case 59: /* optional_require_guard: '?' require_module_name  */
                                            { (yyval.s) = (yyvsp[0].s); }
    break;

  case 60: /* require_module: optional_require_guard require_module_name is_public_module  */
                                                                                       {
        ast_requireModule(scanner,(yyvsp[-1].s),nullptr,(yyvsp[0].b),tokAt(scanner,(yylsp[-1])),(yyvsp[-2].s));
    }
    break;

  case 61: /* require_module: optional_require_guard require_module_name "as" "name" is_public_module  */
                                                                                                            {
        ast_requireModule(scanner,(yyvsp[-3].s),(yyvsp[-1].s),(yyvsp[0].b),tokAt(scanner,(yylsp[-3])),(yyvsp[-4].s));
    }
    break;

  case 62: /* require_module: optional_require_guard '[' "name" ']' is_public_module  */
                                                                                {
        ast_requireModuleGroup(scanner,(yyvsp[-2].s),(yyvsp[0].b),tokAt(scanner,(yylsp[-2])),(yyvsp[-4].s));
    }
    break;

  case 63: /* is_public_module: %empty  */
                    { (yyval.b) = false; }
    break;

  case 64: /* is_public_module: "public"  */
                    { (yyval.b) = true; }
    break;

  case 68: /* expect_error: "integer constant"  */
                   {
        yyextra->g_Program->expectErrors[CompilationError((yyvsp[0].i))] ++;
    }
    break;

  case 69: /* expect_error: "integer constant" ':' "integer constant"  */
                                      {
        yyextra->g_Program->expectErrors[CompilationError((yyvsp[-2].i))] += (yyvsp[0].i);
    }
    break;

  case 70: /* expression_label: "label" "integer constant" ':'  */
                                          {
        (yyval.pExpression) = new ExprLabel(tokAt(scanner,(yylsp[-2])),(yyvsp[-1].i));
    }
    break;

  case 71: /* expression_goto: "goto" "label" "integer constant"  */
                                                {
        (yyval.pExpression) = new ExprGoto(tokAt(scanner,(yylsp[-2])),(yyvsp[0].i));
    }
    break;

  case 72: /* expression_goto: "goto" expr  */
                               {
        (yyval.pExpression) = new ExprGoto(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
    }
    break;

  case 73: /* elif_or_static_elif: "elif"  */
                          { (yyval.b) = false; }
    break;

  case 74: /* elif_or_static_elif: "static_elif"  */
                          { (yyval.b) = true; }
    break;

  case 79: /* expression_else: %empty  */
                                                           { (yyval.pExpression) = nullptr; }
    break;

  case 80: /* $@3: %empty  */
                                           {
    }
    break;

  case 81: /* expression_else: "else" optional_emit_semis $@3 expression_else_block  */
                                   {
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 82: /* $@4: %empty  */
                                                                        {
    }
    break;

  case 83: /* expression_else: elif_or_static_elif '(' expr ')' optional_emit_semis $@4 expression_else_block expression_else  */
                                                         {
        auto eite = new ExprIfThenElse(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),(yyvsp[-1].pExpression),(yyvsp[0].pExpression));
        eite->isStatic = (yyvsp[-7].b);
        (yyval.pExpression) = eite;
    }
    break;

  case 84: /* if_or_static_if: "if"  */
                        { (yyval.b) = false; }
    break;

  case 85: /* if_or_static_if: "static_if"  */
                        { (yyval.b) = true; }
    break;

  case 86: /* expression_else_one_liner: %empty  */
        { (yyval.pExpression) = nullptr; }
    break;

  case 87: /* expression_else_one_liner: "else" expression_if_one_liner  */
                                                      {
            (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 88: /* expression_if_one_liner: expr_no_bracket  */
                                              { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 89: /* expression_if_one_liner: expression_return  */
                                            { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 90: /* expression_if_one_liner: expression_yield  */
                                            { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 91: /* expression_if_one_liner: expression_break  */
                                            { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 92: /* expression_if_one_liner: expression_continue  */
                                            { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 97: /* $@5: %empty  */
                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 98: /* $@6: %empty  */
                         {
        yyextra->pop_nesteds();
    }
    break;

  case 99: /* expression_if_block: '{' $@5 expressions $@6 '}' expression_block_finally  */
                                        {
        (yyval.pExpression) = (yyvsp[-3].pExpression);
        (yyval.pExpression)->at = tokRangeAt(scanner,(yylsp[-5]),(yylsp[0]));
        if ( (yyvsp[0].pExpression) ) {
            auto pF = (ExprBlock *) (yyvsp[0].pExpression);
            auto pB = (ExprBlock *) (yyval.pExpression);
            swap ( pB->finalList, pF->list );
            // gc_node — don't delete Expression
        }
    }
    break;

  case 100: /* $@7: %empty  */
       {
        yyextra->das_keyword = false;
    }
    break;

  case 101: /* expression_if_block: $@7 expression_if_one_liner SEMICOLON  */
                                               {
        (yyval.pExpression) = (yyvsp[-1].pExpression);
        (yyloc) = (yylsp[-1]);
    }
    break;

  case 102: /* $@8: %empty  */
                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 103: /* $@9: %empty  */
                         {
        yyextra->pop_nesteds();
    }
    break;

  case 104: /* expression_else_block: '{' $@8 expressions $@9 '}' expression_block_finally  */
                                        {
        (yyval.pExpression) = (yyvsp[-3].pExpression);
        (yyval.pExpression)->at = tokRangeAt(scanner,(yylsp[-5]),(yylsp[0]));
        if ( (yyvsp[0].pExpression) ) {
            auto pF = (ExprBlock *) (yyvsp[0].pExpression);
            auto pB = (ExprBlock *) (yyval.pExpression);
            swap ( pB->finalList, pF->list );
            // gc_node — don't delete Expression
        }
    }
    break;

  case 105: /* $@10: %empty  */
       {
        yyextra->das_keyword = false;
    }
    break;

  case 106: /* expression_else_block: $@10 expression_if_one_liner SEMICOLON  */
                                               {
        (yyval.pExpression) = (yyvsp[-1].pExpression);
        (yyloc) = (yylsp[-1]);
    }
    break;

  case 107: /* $@11: %empty  */
        {
        yyextra->das_keyword = true;
    }
    break;

  case 108: /* $@12: %empty  */
                                                                  {
    }
    break;

  case 109: /* expression_if_then_else: $@11 if_or_static_if '(' expr ')' optional_emit_semis $@12 expression_if_block expression_else  */
                                                       {
        yyextra->das_keyword = false;
        auto blk = (yyvsp[-1].pExpression)->rtti_isBlock() ? static_cast<ExprBlock *>((yyvsp[-1].pExpression)) : ast_wrapInBlock((yyvsp[-1].pExpression));
        auto eite = new ExprIfThenElse(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),blk,(yyvsp[0].pExpression));
        eite->isStatic = (yyvsp[-7].b);
        (yyval.pExpression) = eite;
    }
    break;

  case 110: /* expression_if_then_else_oneliner: expression_if_one_liner "if" '(' expr ')' expression_else_one_liner SEMICOLON  */
                                                                                                                      {
        (yyval.pExpression) = new ExprIfThenElse(tokRangeAt(scanner,(yylsp[-6]),(yylsp[-1])),(yyvsp[-3].pExpression),ast_wrapInBlock((yyvsp[-6].pExpression)),(yyvsp[-1].pExpression) ? ast_wrapInBlock((yyvsp[-1].pExpression)) : nullptr);
    }
    break;

  case 111: /* for_variable_name_with_pos_list: "name"  */
                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[0].s);
    }
    break;

  case 112: /* for_variable_name_with_pos_list: "$i" '(' expr ')'  */
                                     {
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = pSL;
    }
    break;

  case 113: /* for_variable_name_with_pos_list: "name" "aka" "name"  */
                                         {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 114: /* for_variable_name_with_pos_list: '(' tuple_expansion ')'  */
                                       {
        auto pSL = new vector<VariableNameAndPosition>();
        for ( auto & x : *(yyvsp[-1].pNameList) ) {
            das_checkName(scanner,x,tokAt(scanner,(yylsp[-1])));
        }
        pSL->push_back(VariableNameAndPosition((yyvsp[-1].pNameList),tokAt(scanner,(yylsp[-1]))));
        (yyval.pNameWithPosList) = pSL;
    }
    break;

  case 115: /* for_variable_name_with_pos_list: for_variable_name_with_pos_list ',' "name"  */
                                                             {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = (yyvsp[-2].pNameWithPosList);
        delete (yyvsp[0].s);
    }
    break;

  case 116: /* for_variable_name_with_pos_list: for_variable_name_with_pos_list ',' "$i" '(' expr ')'  */
                                                                               {
        (yyvsp[-5].pNameWithPosList)->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = (yyvsp[-5].pNameWithPosList);
    }
    break;

  case 117: /* for_variable_name_with_pos_list: for_variable_name_with_pos_list ',' "name" "aka" "name"  */
                                                                                   {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-4].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = (yyvsp[-4].pNameWithPosList);
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 118: /* for_variable_name_with_pos_list: for_variable_name_with_pos_list ',' '(' tuple_expansion ')'  */
                                                                                 {
        for ( auto & x : *(yyvsp[-1].pNameList) ) {
            das_checkName(scanner,x,tokAt(scanner,(yylsp[-1])));
        }
        (yyvsp[-4].pNameWithPosList)->push_back(VariableNameAndPosition((yyvsp[-1].pNameList),tokAt(scanner,(yylsp[-1]))));
        (yyval.pNameWithPosList) = (yyvsp[-4].pNameWithPosList);
    }
    break;

  case 119: /* $@13: %empty  */
        {
        yyextra->das_keyword = true;
    }
    break;

  case 120: /* expression_for_loop: $@13 "for" optional_for_annotations '(' for_variable_name_with_pos_list "in" expr_list ')' optional_emit_semis expression_block  */
                                                                                                                                                                    {
        yyextra->das_keyword = false;
        (yyval.pExpression) = ast_forLoop(scanner,(yyvsp[-5].pNameWithPosList),(yyvsp[-3].pExpression),(yyvsp[0].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),(yyvsp[-7].aaList));
    }
    break;

  case 121: /* expression_unsafe: "unsafe" optional_emit_semis expression_block  */
                                                                    {
        auto pUnsafe = new ExprUnsafe(tokAt(scanner,(yyloc)));
        pUnsafe->body = (yyvsp[0].pExpression);
        (yyval.pExpression) = pUnsafe;
    }
    break;

  case 122: /* $@14: %empty  */
        {
        yyextra->das_keyword = true;
    }
    break;

  case 123: /* expression_while_loop: $@14 "while" optional_for_annotations '(' expr ')' optional_emit_semis expression_block  */
                                                                                                                        {
        yyextra->das_keyword = false;
        auto pWhile = new ExprWhile(tokAt(scanner,(yyloc)));
        pWhile->cond = (yyvsp[-3].pExpression);
        pWhile->body = (yyvsp[0].pExpression);
        if ( (yyvsp[-5].aaList) ) { pWhile->annotations = move(*(yyvsp[-5].aaList)); delete (yyvsp[-5].aaList); }
        ((ExprBlock *)(yyvsp[0].pExpression))->inTheLoop = true;
        (yyval.pExpression) = pWhile;
    }
    break;

  case 124: /* with_keyword_on: %empty  */
        {
        yyextra->das_keyword = true;
    }
    break;

  case 125: /* expression_with: with_keyword_on "with" '(' expr ')' optional_emit_semis expression_block  */
                                                                                                     {
        yyextra->das_keyword = false;
        auto pWith = new ExprWith(tokAt(scanner,(yyloc)));
        pWith->with = (yyvsp[-3].pExpression);
        pWith->body = (yyvsp[0].pExpression);
        (yyval.pExpression) = pWith;
    }
    break;

  case 126: /* expression_with: with_keyword_on "with" '(' "module" require_module_name ')' optional_emit_semis expression_block  */
                                                                                                                               {
        yyextra->das_keyword = false;
        auto pWith = new ExprWith(tokAt(scanner,(yyloc)));
        { // single-name targets honor `require foo as bar` aliases
            auto ita = yyextra->das_module_alias.find(*(yyvsp[-3].s));
            if ( ita != yyextra->das_module_alias.end() ) *(yyvsp[-3].s) = ita->second;
        }
        pWith->moduleName = *(yyvsp[-3].s);
        delete (yyvsp[-3].s);
        if ( yyextra->g_Access ) { // .das_project may demand unsafe for this target module
            auto fi = pWith->at.fileInfo;
            pWith->moduleUnsafeByProject = yyextra->g_Access->isWithModuleUnsafe(pWith->moduleName, fi ? fi->name : "");
        }
        pWith->body = (yyvsp[0].pExpression);
        (yyval.pExpression) = pWith;
    }
    break;

  case 127: /* expression_with_alias: "assume" "name" '=' expr  */
                                                      {
        (yyval.pExpression) = new ExprAssume(tokAt(scanner,(yyloc)), *(yyvsp[-2].s), ExpressionPtr((yyvsp[0].pExpression)));
        delete (yyvsp[-2].s);
    }
    break;

  case 128: /* expression_with_alias: "typedef" "name" '=' type_declaration  */
                                                                {
        (yyval.pExpression) = new ExprAssume(tokAt(scanner,(yyloc)), *(yyvsp[-2].s), TypeDeclPtr((yyvsp[0].pTypeDecl)));
        delete (yyvsp[-2].s);
    }
    break;

  case 129: /* annotation_argument_value: string_constant  */
                                 { (yyval.aa) = new AnnotationArgument("",*(yyvsp[0].s)); delete (yyvsp[0].s); }
    break;

  case 130: /* annotation_argument_value: "name"  */
                                 { (yyval.aa) = new AnnotationArgument("",*(yyvsp[0].s)); delete (yyvsp[0].s); }
    break;

  case 131: /* annotation_argument_value: "integer constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",(yyvsp[0].i)); }
    break;

  case 132: /* annotation_argument_value: "long integer constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",int64_t((yyvsp[0].i64))); }
    break;

  case 133: /* annotation_argument_value: '-' "long integer constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",int64_t(0ull - uint64_t((yyvsp[0].i64)))); }
    break;

  case 134: /* annotation_argument_value: '-' "int64 minimum magnitude (requires minus)"  */
                                 { (yyval.aa) = new AnnotationArgument("",int64_t(INT64_MIN)); }
    break;

  case 135: /* annotation_argument_value: "unsigned long integer constant"  */
                                     { (yyval.aa) = new AnnotationArgument("",uint64_t((yyvsp[0].ui64))); }
    break;

  case 136: /* annotation_argument_value: "unsigned integer constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",uint64_t((yyvsp[0].ui))); }
    break;

  case 137: /* annotation_argument_value: "unsigned int8 constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",uint64_t((yyvsp[0].ui))); }
    break;

  case 138: /* annotation_argument_value: '-' "integer constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",int32_t(0u - uint32_t((yyvsp[0].i)))); }
    break;

  case 139: /* annotation_argument_value: "floating point constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",float((yyvsp[0].fd))); }
    break;

  case 140: /* annotation_argument_value: '-' "floating point constant"  */
                                 { (yyval.aa) = new AnnotationArgument("",-float((yyvsp[0].fd))); }
    break;

  case 141: /* annotation_argument_value: "true"  */
                                 { (yyval.aa) = new AnnotationArgument("",true); }
    break;

  case 142: /* annotation_argument_value: "false"  */
                                 { (yyval.aa) = new AnnotationArgument("",false); }
    break;

  case 143: /* annotation_argument_value_list: annotation_argument_value  */
                                       {
        (yyval.aaList) = new AnnotationArgumentList();
        (yyval.aaList)->push_back(*(yyvsp[0].aa));
        delete (yyvsp[0].aa);
    }
    break;

  case 144: /* annotation_argument_value_list: annotation_argument_value_list ',' annotation_argument_value  */
                                                                                {
            (yyval.aaList) = (yyvsp[-2].aaList);
            (yyval.aaList)->push_back(*(yyvsp[0].aa));
            delete (yyvsp[0].aa);
    }
    break;

  case 145: /* annotation_argument_name: "name"  */
                    { (yyval.s) = (yyvsp[0].s); }
    break;

  case 146: /* annotation_argument_name: "type"  */
                    { (yyval.s) = new string("type"); }
    break;

  case 147: /* annotation_argument_name: "in"  */
                    { (yyval.s) = new string("in"); }
    break;

  case 148: /* annotation_argument_name: "default"  */
                    { (yyval.s) = new string("default"); }
    break;

  case 149: /* annotation_argument: annotation_argument_name '=' string_constant  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[0].s); delete (yyvsp[-2].s); }
    break;

  case 150: /* annotation_argument: annotation_argument_name '=' "name"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[0].s); delete (yyvsp[-2].s); }
    break;

  case 151: /* annotation_argument: annotation_argument_name '=' "@@" "name"  */
                                                                      { (yyval.aa) = new AnnotationArgument(*(yyvsp[-3].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-3]))); delete (yyvsp[0].s); delete (yyvsp[-3].s); }
    break;

  case 152: /* annotation_argument: annotation_argument_name '=' "integer constant"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),(yyvsp[0].i),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 153: /* annotation_argument: annotation_argument_name '=' "long integer constant"  */
                                                               { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),int64_t((yyvsp[0].i64)),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 154: /* annotation_argument: annotation_argument_name '=' '-' "long integer constant"  */
                                                                   { (yyval.aa) = new AnnotationArgument(*(yyvsp[-3].s),int64_t(0ull - uint64_t((yyvsp[0].i64))),tokAt(scanner,(yylsp[-3]))); delete (yyvsp[-3].s); }
    break;

  case 155: /* annotation_argument: annotation_argument_name '=' '-' "int64 minimum magnitude (requires minus)"  */
                                                                { (yyval.aa) = new AnnotationArgument(*(yyvsp[-3].s),int64_t(INT64_MIN),tokAt(scanner,(yylsp[-3]))); delete (yyvsp[-3].s); }
    break;

  case 156: /* annotation_argument: annotation_argument_name '=' "unsigned long integer constant"  */
                                                                        { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),uint64_t((yyvsp[0].ui64)),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 157: /* annotation_argument: annotation_argument_name '=' "unsigned integer constant"  */
                                                                   { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),uint64_t((yyvsp[0].ui)),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 158: /* annotation_argument: annotation_argument_name '=' "unsigned int8 constant"  */
                                                                { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),uint64_t((yyvsp[0].ui)),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 159: /* annotation_argument: annotation_argument_name '=' '-' "integer constant"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-3].s),int32_t(0u - uint32_t((yyvsp[0].i))),tokAt(scanner,(yylsp[-3]))); delete (yyvsp[-3].s); }
    break;

  case 160: /* annotation_argument: annotation_argument_name '=' "floating point constant"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),float((yyvsp[0].fd)),tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 161: /* annotation_argument: annotation_argument_name '=' '-' "floating point constant"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-3].s),-float((yyvsp[0].fd)),tokAt(scanner,(yylsp[-3]))); delete (yyvsp[-3].s); }
    break;

  case 162: /* annotation_argument: annotation_argument_name '=' "true"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),true,tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 163: /* annotation_argument: annotation_argument_name '=' "false"  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[-2].s),false,tokAt(scanner,(yylsp[-2]))); delete (yyvsp[-2].s); }
    break;

  case 164: /* annotation_argument: annotation_argument_name  */
                                                                    { (yyval.aa) = new AnnotationArgument(*(yyvsp[0].s),true,tokAt(scanner,(yylsp[0]))); delete (yyvsp[0].s); }
    break;

  case 165: /* annotation_argument: annotation_argument_name '=' '(' annotation_argument_value_list ')'  */
                                                                                          {
        { (yyval.aa) = new AnnotationArgument(*(yyvsp[-4].s),(yyvsp[-1].aaList),tokAt(scanner,(yylsp[-4]))); delete (yyvsp[-4].s); }
    }
    break;

  case 166: /* annotation_argument_list: annotation_argument  */
                                  {
        (yyval.aaList) = ast_annotationArgumentListEntry(scanner,new AnnotationArgumentList(),(yyvsp[0].aa));
    }
    break;

  case 167: /* annotation_argument_list: annotation_argument_list ',' annotation_argument  */
                                                                    {
        (yyval.aaList) = ast_annotationArgumentListEntry(scanner,(yyvsp[-2].aaList),(yyvsp[0].aa));
    }
    break;

  case 168: /* metadata_argument_list: "@field" annotation_argument optional_emit_semis  */
                                                              {
        (yyval.aaList) = ast_annotationArgumentListEntry(scanner,new AnnotationArgumentList(),(yyvsp[-1].aa));
    }
    break;

  case 169: /* metadata_argument_list: metadata_argument_list "@field" annotation_argument optional_emit_semis  */
                                                                                           {
        (yyval.aaList) = ast_annotationArgumentListEntry(scanner,(yyvsp[-3].aaList),(yyvsp[-1].aa));
    }
    break;

  case 170: /* optional_for_annotations: %empty  */
                    {
        (yyval.aaList) = nullptr;
    }
    break;

  case 171: /* optional_for_annotations: '[' annotation_argument_list ']'  */
                                               {
        (yyval.aaList) = (yyvsp[-1].aaList);
    }
    break;

  case 172: /* optional_for_annotations: metadata_argument_list  */
                                     {
        (yyval.aaList) = (yyvsp[0].aaList);
    }
    break;

  case 173: /* annotation_declaration_name: name_in_namespace  */
                                    { (yyval.s) = (yyvsp[0].s); }
    break;

  case 174: /* annotation_declaration_name: "require"  */
                                    { (yyval.s) = new string("require"); }
    break;

  case 175: /* annotation_declaration_name: "private"  */
                                    { (yyval.s) = new string("private"); }
    break;

  case 176: /* annotation_declaration_name: "template"  */
                                    { (yyval.s) = new string("template"); }
    break;

  case 177: /* annotation_declaration_basic: annotation_declaration_name  */
                                          {
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner,(yylsp[0]));
        if ( yyextra->g_Access->isAnnotationAllowed(*(yyvsp[0].s), yyextra->g_Program->thisModuleName) ) {
            if ( auto ann = findAnnotation(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0]))) ) {
                (yyval.fa)->annotation = ann;
            } else {
                (yyval.fa)->annotation = new Annotation(*(yyvsp[0].s));
                das2_yyerror(scanner,"annotation " + *(yyvsp[0].s) + " is not found",
                            tokAt(scanner,(yylsp[0])), CompilationError::lookup_annotation);
            }
        } else {
            (yyval.fa)->annotation = new Annotation(*(yyvsp[0].s));
            das2_yyerror(scanner,"annotation " + *(yyvsp[0].s) + " is not allowed here",
                        tokAt(scanner,(yylsp[0])), CompilationError::invalid_annotation);
        }
        delete (yyvsp[0].s);
    }
    break;

  case 178: /* annotation_declaration_basic: annotation_declaration_name '(' annotation_argument_list ')'  */
                                                                                 {
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner,(yylsp[-3]));
        if ( yyextra->g_Access->isAnnotationAllowed(*(yyvsp[-3].s), yyextra->g_Program->thisModuleName) ) {
            if ( auto ann = findAnnotation(scanner,*(yyvsp[-3].s),tokAt(scanner,(yylsp[-3]))) ) {
                (yyval.fa)->annotation = ann;
            } else {
                (yyval.fa)->annotation = new Annotation(*(yyvsp[-3].s));
                das2_yyerror(scanner,"annotation " + *(yyvsp[-3].s) + " is not found",
                            tokAt(scanner,(yylsp[-3])), CompilationError::lookup_annotation);
            }
        } else {
            (yyval.fa)->annotation = new Annotation(*(yyvsp[-3].s));
            das2_yyerror(scanner,"annotation " + *(yyvsp[-3].s) + " is not allowed here",
                        tokAt(scanner,(yylsp[-3])), CompilationError::invalid_annotation);
        }
        swap ( (yyval.fa)->arguments, *(yyvsp[-1].aaList) );
        delete (yyvsp[-1].aaList);
        delete (yyvsp[-3].s);
    }
    break;

  case 179: /* annotation_declaration: annotation_declaration_basic  */
                                          {
        (yyval.fa) = (yyvsp[0].fa);
    }
    break;

  case 180: /* annotation_declaration: '!' annotation_declaration  */
                                              {
        if ( !(yyvsp[0].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[0].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[0])),
                CompilationError::invalid_annotation);
            (yyvsp[0].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner, (yylsp[-1]));
        (yyval.fa)->annotation = newLogicAnnotation(LogicAnnotationOp::Not,(yyvsp[0].fa),nullptr);
    }
    break;

  case 181: /* annotation_declaration: annotation_declaration "&&" annotation_declaration  */
                                                                              {
        if ( !(yyvsp[-2].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[-2].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[-2])),
                CompilationError::invalid_annotation);
            (yyvsp[-2].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        if ( !(yyvsp[0].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[0].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[0])),
                CompilationError::invalid_annotation);
            (yyvsp[0].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner, (yylsp[-1]));
        (yyval.fa)->annotation = newLogicAnnotation(LogicAnnotationOp::And,(yyvsp[-2].fa),(yyvsp[0].fa));
    }
    break;

  case 182: /* annotation_declaration: annotation_declaration "||" annotation_declaration  */
                                                                            {
        if ( !(yyvsp[-2].fa)->annotation || !(yyvsp[-2].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[-2].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[-2])),
                CompilationError::invalid_annotation);
            (yyvsp[-2].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        if ( !(yyvsp[0].fa)->annotation || !(yyvsp[0].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[0].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[0])),
                CompilationError::invalid_annotation);
            (yyvsp[0].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner, (yylsp[-1]));
        (yyval.fa)->annotation = newLogicAnnotation(LogicAnnotationOp::Or,(yyvsp[-2].fa),(yyvsp[0].fa));
    }
    break;

  case 183: /* annotation_declaration: annotation_declaration "^^" annotation_declaration  */
                                                                              {
        if ( !(yyvsp[-2].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[-2].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[-2])),
                CompilationError::invalid_annotation);
            (yyvsp[-2].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        if ( !(yyvsp[0].fa)->annotation->rtti_isFunctionAnnotation() || !((FunctionAnnotation *)((yyvsp[0].fa)->annotation))->isSpecialized() ) {
            das2_yyerror(scanner,"can only run logical operations on contracts", tokAt(scanner, (yylsp[0])),
                CompilationError::invalid_annotation);
            (yyvsp[0].fa) = nullptr; // gc_node — don't delete AnnotationDeclaration
        }
        (yyval.fa) = new AnnotationDeclaration();
        (yyval.fa)->at = tokAt(scanner, (yylsp[-1]));
        (yyval.fa)->annotation = newLogicAnnotation(LogicAnnotationOp::Xor,(yyvsp[-2].fa),(yyvsp[0].fa));
    }
    break;

  case 184: /* annotation_declaration: '(' annotation_declaration ')'  */
                                            {
        (yyval.fa) = (yyvsp[-1].fa);
    }
    break;

  case 185: /* annotation_declaration: "|>" annotation_declaration  */
                                          {
        (yyval.fa) = (yyvsp[0].fa);
        (yyvsp[0].fa)->inherited = true;
    }
    break;

  case 186: /* annotation_list: annotation_declaration  */
                                    {
            (yyval.faList) = new AnnotationList();
            (yyval.faList)->push_back(AnnotationDeclarationPtr((yyvsp[0].fa)));
    }
    break;

  case 187: /* annotation_list: annotation_list ',' annotation_declaration  */
                                                              {
        (yyval.faList) = (yyvsp[-2].faList);
        (yyval.faList)->push_back(AnnotationDeclarationPtr((yyvsp[0].fa)));
    }
    break;

  case 188: /* optional_annotation_list: %empty  */
                                       { (yyval.faList) = nullptr; }
    break;

  case 189: /* optional_annotation_list: '[' annotation_list ']'  */
                                       { (yyval.faList) = (yyvsp[-1].faList); }
    break;

  case 190: /* optional_annotation_list_with_emit_semis: %empty  */
                                       { (yyval.faList) = nullptr; }
    break;

  case 191: /* optional_annotation_list_with_emit_semis: '[' annotation_list ']' optional_emit_semis  */
                                                          { (yyval.faList) = (yyvsp[-2].faList); }
    break;

  case 192: /* optional_function_argument_list: %empty  */
                                                { (yyval.pVarDeclList) = nullptr; }
    break;

  case 193: /* optional_function_argument_list: '(' ')'  */
                                                { (yyval.pVarDeclList) = nullptr; }
    break;

  case 194: /* optional_function_argument_list: '(' function_argument_list ')'  */
                                                { (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList); }
    break;

  case 195: /* optional_function_type: %empty  */
        {
        (yyval.pTypeDecl) = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yyloc));
    }
    break;

  case 196: /* optional_function_type: ':' type_declaration  */
                                        {
        (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl);
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
    }
    break;

  case 197: /* optional_function_type: "->" type_declaration  */
                                           {
        (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl);
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
    }
    break;

  case 198: /* function_name: "name"  */
                          {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyval.s) = (yyvsp[0].s);
    }
    break;

  case 199: /* function_name: "operator" '!'  */
                             { (yyval.s) = new string("!"); }
    break;

  case 200: /* function_name: "operator" '='  */
                             { (yyval.s) = new string("="); }
    break;

  case 201: /* function_name: "operator" "<-"  */
                             { (yyval.s) = new string("<-"); }
    break;

  case 202: /* function_name: "operator" '~'  */
                             { (yyval.s) = new string("~"); }
    break;

  case 203: /* function_name: "operator" "+="  */
                             { (yyval.s) = new string("+="); }
    break;

  case 204: /* function_name: "operator" "-="  */
                             { (yyval.s) = new string("-="); }
    break;

  case 205: /* function_name: "operator" "*="  */
                             { (yyval.s) = new string("*="); }
    break;

  case 206: /* function_name: "operator" "/="  */
                             { (yyval.s) = new string("/="); }
    break;

  case 207: /* function_name: "operator" "%="  */
                             { (yyval.s) = new string("%="); }
    break;

  case 208: /* function_name: "operator" "&="  */
                             { (yyval.s) = new string("&="); }
    break;

  case 209: /* function_name: "operator" "|="  */
                             { (yyval.s) = new string("|="); }
    break;

  case 210: /* function_name: "operator" "^="  */
                             { (yyval.s) = new string("^="); }
    break;

  case 211: /* function_name: "operator" "&&="  */
                                { (yyval.s) = new string("&&="); }
    break;

  case 212: /* function_name: "operator" "||="  */
                                { (yyval.s) = new string("||="); }
    break;

  case 213: /* function_name: "operator" "^^="  */
                                { (yyval.s) = new string("^^="); }
    break;

  case 214: /* function_name: "operator" "&&"  */
                             { (yyval.s) = new string("&&"); }
    break;

  case 215: /* function_name: "operator" "||"  */
                             { (yyval.s) = new string("||"); }
    break;

  case 216: /* function_name: "operator" "^^"  */
                             { (yyval.s) = new string("^^"); }
    break;

  case 217: /* function_name: "operator" '+'  */
                             { (yyval.s) = new string("+"); }
    break;

  case 218: /* function_name: "operator" '-'  */
                             { (yyval.s) = new string("-"); }
    break;

  case 219: /* function_name: "operator" '*'  */
                             { (yyval.s) = new string("*"); }
    break;

  case 220: /* function_name: "operator" '/'  */
                             { (yyval.s) = new string("/"); }
    break;

  case 221: /* function_name: "operator" '%'  */
                             { (yyval.s) = new string("%"); }
    break;

  case 222: /* function_name: "operator" '<'  */
                             { (yyval.s) = new string("<"); }
    break;

  case 223: /* function_name: "operator" '>'  */
                             { (yyval.s) = new string(">"); }
    break;

  case 224: /* function_name: "operator" ".."  */
                             { (yyval.s) = new string("interval"); }
    break;

  case 225: /* function_name: "operator" "=="  */
                             { (yyval.s) = new string("=="); }
    break;

  case 226: /* function_name: "operator" "!="  */
                             { (yyval.s) = new string("!="); }
    break;

  case 227: /* function_name: "operator" "<="  */
                             { (yyval.s) = new string("<="); }
    break;

  case 228: /* function_name: "operator" ">="  */
                             { (yyval.s) = new string(">="); }
    break;

  case 229: /* function_name: "operator" '&'  */
                             { (yyval.s) = new string("&"); }
    break;

  case 230: /* function_name: "operator" '|'  */
                             { (yyval.s) = new string("|"); }
    break;

  case 231: /* function_name: "operator" '^'  */
                             { (yyval.s) = new string("^"); }
    break;

  case 232: /* function_name: "++" "operator"  */
                             { (yyval.s) = new string("++"); }
    break;

  case 233: /* function_name: "--" "operator"  */
                             { (yyval.s) = new string("--"); }
    break;

  case 234: /* function_name: "operator" "++"  */
                             { (yyval.s) = new string("+++"); }
    break;

  case 235: /* function_name: "operator" "--"  */
                             { (yyval.s) = new string("---"); }
    break;

  case 236: /* function_name: "operator" "<<"  */
                             { (yyval.s) = new string("<<"); }
    break;

  case 237: /* function_name: "operator" ">>"  */
                             { (yyval.s) = new string(">>"); }
    break;

  case 238: /* function_name: "operator" "<<="  */
                             { (yyval.s) = new string("<<="); }
    break;

  case 239: /* function_name: "operator" ">>="  */
                             { (yyval.s) = new string(">>="); }
    break;

  case 240: /* function_name: "operator" "<<<"  */
                             { (yyval.s) = new string("<<<"); }
    break;

  case 241: /* function_name: "operator" ">>>"  */
                             { (yyval.s) = new string(">>>"); }
    break;

  case 242: /* function_name: "operator" "<<<="  */
                             { (yyval.s) = new string("<<<="); }
    break;

  case 243: /* function_name: "operator" ">>>="  */
                             { (yyval.s) = new string(">>>="); }
    break;

  case 244: /* function_name: "operator" '[' ']'  */
                             { (yyval.s) = new string("[]"); }
    break;

  case 245: /* function_name: "operator" '[' ']' '='  */
                                 { (yyval.s) = new string("[]="); }
    break;

  case 246: /* function_name: "operator" '[' ']' "<-"  */
                                    { (yyval.s) = new string("[]<-"); }
    break;

  case 247: /* function_name: "operator" '[' ']' ":="  */
                                      { (yyval.s) = new string("[]:="); }
    break;

  case 248: /* function_name: "operator" '[' ']' "+="  */
                                     { (yyval.s) = new string("[]+="); }
    break;

  case 249: /* function_name: "operator" '[' ']' "-="  */
                                     { (yyval.s) = new string("[]-="); }
    break;

  case 250: /* function_name: "operator" '[' ']' "*="  */
                                     { (yyval.s) = new string("[]*="); }
    break;

  case 251: /* function_name: "operator" '[' ']' "/="  */
                                     { (yyval.s) = new string("[]/="); }
    break;

  case 252: /* function_name: "operator" '[' ']' "%="  */
                                     { (yyval.s) = new string("[]%="); }
    break;

  case 253: /* function_name: "operator" '[' ']' "&="  */
                                     { (yyval.s) = new string("[]&="); }
    break;

  case 254: /* function_name: "operator" '[' ']' "|="  */
                                     { (yyval.s) = new string("[]|="); }
    break;

  case 255: /* function_name: "operator" '[' ']' "^="  */
                                     { (yyval.s) = new string("[]^="); }
    break;

  case 256: /* function_name: "operator" '[' ']' "&&="  */
                                        { (yyval.s) = new string("[]&&="); }
    break;

  case 257: /* function_name: "operator" '[' ']' "||="  */
                                        { (yyval.s) = new string("[]||="); }
    break;

  case 258: /* function_name: "operator" '[' ']' "^^="  */
                                        { (yyval.s) = new string("[]^^="); }
    break;

  case 259: /* function_name: "operator" "?[" ']'  */
                                { (yyval.s) = new string("?[]"); }
    break;

  case 260: /* function_name: "operator" '.'  */
                             { (yyval.s) = new string("."); }
    break;

  case 261: /* function_name: "operator" "?."  */
                             { (yyval.s) = new string("?."); }
    break;

  case 262: /* function_name: "operator" '.' "name"  */
                                       { (yyval.s) = new string(".`"+*(yyvsp[0].s)); delete (yyvsp[0].s); }
    break;

  case 263: /* function_name: "operator" '.' "name" ":="  */
                                             { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`clone"); delete (yyvsp[-1].s); }
    break;

  case 264: /* function_name: "operator" '.' "name" "+="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`+="); delete (yyvsp[-1].s); }
    break;

  case 265: /* function_name: "operator" '.' "name" "-="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`-="); delete (yyvsp[-1].s); }
    break;

  case 266: /* function_name: "operator" '.' "name" "*="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`*="); delete (yyvsp[-1].s); }
    break;

  case 267: /* function_name: "operator" '.' "name" "/="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`/="); delete (yyvsp[-1].s); }
    break;

  case 268: /* function_name: "operator" '.' "name" "%="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`%="); delete (yyvsp[-1].s); }
    break;

  case 269: /* function_name: "operator" '.' "name" "&="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`&="); delete (yyvsp[-1].s); }
    break;

  case 270: /* function_name: "operator" '.' "name" "|="  */
                                          { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`|="); delete (yyvsp[-1].s); }
    break;

  case 271: /* function_name: "operator" '.' "name" "^="  */
                                           { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`^="); delete (yyvsp[-1].s); }
    break;

  case 272: /* function_name: "operator" '.' "name" "&&="  */
                                              { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`&&="); delete (yyvsp[-1].s); }
    break;

  case 273: /* function_name: "operator" '.' "name" "||="  */
                                            { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`||="); delete (yyvsp[-1].s); }
    break;

  case 274: /* function_name: "operator" '.' "name" "^^="  */
                                              { (yyval.s) = new string(".`"+*(yyvsp[-1].s)+"`^^="); delete (yyvsp[-1].s); }
    break;

  case 275: /* function_name: "operator" "?." "name"  */
                                       { (yyval.s) = new string("?.`"+*(yyvsp[0].s)); delete (yyvsp[0].s);}
    break;

  case 276: /* function_name: "operator" ":="  */
                                { (yyval.s) = new string("clone"); }
    break;

  case 277: /* function_name: "operator" "delete"  */
                                { (yyval.s) = new string("finalize"); }
    break;

  case 278: /* function_name: "operator" "??"  */
                           { (yyval.s) = new string("??"); }
    break;

  case 279: /* function_name: "operator" "is"  */
                            { (yyval.s) = new string("`is"); }
    break;

  case 280: /* function_name: "operator" "as"  */
                            { (yyval.s) = new string("`as"); }
    break;

  case 281: /* function_name: "operator" "is" "name"  */
                                       { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "`is`" + *(yyvsp[0].s); }
    break;

  case 282: /* function_name: "operator" "as" "name"  */
                                       { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "`as`" + *(yyvsp[0].s); }
    break;

  case 283: /* function_name: "operator" "is" das_type_name  */
                                                { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "`is`" + *(yyvsp[0].s); }
    break;

  case 284: /* function_name: "operator" "as" das_type_name  */
                                                { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "`as`" + *(yyvsp[0].s); }
    break;

  case 285: /* function_name: "operator" '?' "as"  */
                                { (yyval.s) = new string("?as"); }
    break;

  case 286: /* function_name: "operator" '?' "as" "name"  */
                                           { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "?as`" + *(yyvsp[0].s); }
    break;

  case 287: /* function_name: "operator" '?' "as" das_type_name  */
                                                    { (yyval.s) = (yyvsp[0].s); *(yyvsp[0].s) = "?as`" + *(yyvsp[0].s); }
    break;

  case 288: /* function_name: das_type_name  */
                            { (yyval.s) = (yyvsp[0].s); }
    break;

  case 289: /* das_type_name: "bool"  */
                     { (yyval.s) = new string("bool"); }
    break;

  case 290: /* das_type_name: "string"  */
                     { (yyval.s) = new string("string"); }
    break;

  case 291: /* das_type_name: "int"  */
                     { (yyval.s) = new string("int"); }
    break;

  case 292: /* das_type_name: "int2"  */
                     { (yyval.s) = new string("int2"); }
    break;

  case 293: /* das_type_name: "int3"  */
                     { (yyval.s) = new string("int3"); }
    break;

  case 294: /* das_type_name: "int4"  */
                     { (yyval.s) = new string("int4"); }
    break;

  case 295: /* das_type_name: "uint"  */
                     { (yyval.s) = new string("uint"); }
    break;

  case 296: /* das_type_name: "uint2"  */
                     { (yyval.s) = new string("uint2"); }
    break;

  case 297: /* das_type_name: "uint3"  */
                     { (yyval.s) = new string("uint3"); }
    break;

  case 298: /* das_type_name: "uint4"  */
                     { (yyval.s) = new string("uint4"); }
    break;

  case 299: /* das_type_name: "float"  */
                     { (yyval.s) = new string("float"); }
    break;

  case 300: /* das_type_name: "float2"  */
                     { (yyval.s) = new string("float2"); }
    break;

  case 301: /* das_type_name: "float3"  */
                     { (yyval.s) = new string("float3"); }
    break;

  case 302: /* das_type_name: "float4"  */
                     { (yyval.s) = new string("float4"); }
    break;

  case 303: /* das_type_name: "range"  */
                     { (yyval.s) = new string("range"); }
    break;

  case 304: /* das_type_name: "urange"  */
                     { (yyval.s) = new string("urange"); }
    break;

  case 305: /* das_type_name: "range64"  */
                     { (yyval.s) = new string("range64"); }
    break;

  case 306: /* das_type_name: "urange64"  */
                     { (yyval.s) = new string("urange64"); }
    break;

  case 307: /* das_type_name: "int64"  */
                     { (yyval.s) = new string("int64"); }
    break;

  case 308: /* das_type_name: "uint64"  */
                     { (yyval.s) = new string("uint64"); }
    break;

  case 309: /* das_type_name: "double"  */
                     { (yyval.s) = new string("double"); }
    break;

  case 310: /* das_type_name: "int8"  */
                     { (yyval.s) = new string("int8"); }
    break;

  case 311: /* das_type_name: "uint8"  */
                     { (yyval.s) = new string("uint8"); }
    break;

  case 312: /* das_type_name: "int16"  */
                     { (yyval.s) = new string("int16"); }
    break;

  case 313: /* das_type_name: "uint16"  */
                     { (yyval.s) = new string("uint16"); }
    break;

  case 314: /* das_type_name: "float16"  */
                     { (yyval.s) = new string("float16"); }
    break;

  case 315: /* das_type_name: "half2"  */
                     { (yyval.s) = new string("half2"); }
    break;

  case 316: /* das_type_name: "half3"  */
                     { (yyval.s) = new string("half3"); }
    break;

  case 317: /* das_type_name: "half4"  */
                     { (yyval.s) = new string("half4"); }
    break;

  case 318: /* das_type_name: "half8"  */
                     { (yyval.s) = new string("half8"); }
    break;

  case 319: /* das_type_name: "short2"  */
                     { (yyval.s) = new string("short2"); }
    break;

  case 320: /* das_type_name: "short3"  */
                     { (yyval.s) = new string("short3"); }
    break;

  case 321: /* das_type_name: "short4"  */
                     { (yyval.s) = new string("short4"); }
    break;

  case 322: /* das_type_name: "short8"  */
                     { (yyval.s) = new string("short8"); }
    break;

  case 323: /* das_type_name: "ushort2"  */
                     { (yyval.s) = new string("ushort2"); }
    break;

  case 324: /* das_type_name: "ushort3"  */
                     { (yyval.s) = new string("ushort3"); }
    break;

  case 325: /* das_type_name: "ushort4"  */
                     { (yyval.s) = new string("ushort4"); }
    break;

  case 326: /* das_type_name: "ushort8"  */
                     { (yyval.s) = new string("ushort8"); }
    break;

  case 327: /* das_type_name: "byte2"  */
                     { (yyval.s) = new string("byte2"); }
    break;

  case 328: /* das_type_name: "byte3"  */
                     { (yyval.s) = new string("byte3"); }
    break;

  case 329: /* das_type_name: "byte4"  */
                     { (yyval.s) = new string("byte4"); }
    break;

  case 330: /* das_type_name: "byte8"  */
                     { (yyval.s) = new string("byte8"); }
    break;

  case 331: /* das_type_name: "byte16"  */
                     { (yyval.s) = new string("byte16"); }
    break;

  case 332: /* das_type_name: "ubyte2"  */
                     { (yyval.s) = new string("ubyte2"); }
    break;

  case 333: /* das_type_name: "ubyte3"  */
                     { (yyval.s) = new string("ubyte3"); }
    break;

  case 334: /* das_type_name: "ubyte4"  */
                     { (yyval.s) = new string("ubyte4"); }
    break;

  case 335: /* das_type_name: "ubyte8"  */
                     { (yyval.s) = new string("ubyte8"); }
    break;

  case 336: /* das_type_name: "ubyte16"  */
                     { (yyval.s) = new string("ubyte16"); }
    break;

  case 337: /* optional_template: %empty  */
                                        { (yyval.b) = false; }
    break;

  case 338: /* optional_template: "template"  */
                                        { (yyval.b) = true; }
    break;

  case 341: /* global_function_declaration: optional_annotation_list_with_emit_semis def_or_function optional_template function_declaration  */
                                                                                                                                      {
        (yyvsp[0].pFuncDecl)->atDecl = tokRangeAt(scanner,(yylsp[-2]),(yylsp[0]));
        (yyvsp[0].pFuncDecl)->isTemplate = (yyvsp[-1].b);
        assignDefaultArguments((yyvsp[0].pFuncDecl));
        runFunctionAnnotations(scanner, yyextra, (yyvsp[0].pFuncDecl), (yyvsp[-3].faList), tokAt(scanner,(yylsp[-3])));
        if ( (yyvsp[0].pFuncDecl)->isGeneric() ) {
            implAddGenericFunction(scanner,(yyvsp[0].pFuncDecl));
        } else {
            if ( !yyextra->g_Program->addFunction((yyvsp[0].pFuncDecl)) ) {
                das2_yyerror(scanner,"function is already defined " +
                    (yyvsp[0].pFuncDecl)->getMangledName(),(yyvsp[0].pFuncDecl)->at,
                        CompilationError::already_declared_function);
            }
        }
        (yyvsp[0].pFuncDecl)->delRef();
    }
    break;

  case 342: /* optional_public_or_private_function: %empty  */
                        { (yyval.b) = yyextra->g_thisStructure ? !yyextra->g_thisStructure->privateStructure : yyextra->g_Program->thisModule->isPublic; }
    break;

  case 343: /* optional_public_or_private_function: "private"  */
                        { (yyval.b) = false; }
    break;

  case 344: /* optional_public_or_private_function: "public"  */
                        { (yyval.b) = true; }
    break;

  case 345: /* function_declaration_header: function_name optional_function_argument_list optional_function_type  */
                                                                                                {
        (yyval.pFuncDecl) = ast_functionDeclarationHeader(scanner,(yyvsp[-2].s),(yyvsp[-1].pVarDeclList),(yyvsp[0].pTypeDecl),tokAt(scanner,(yylsp[-2])));
    }
    break;

  case 346: /* $@15: %empty  */
                                                     {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeFunction(tak);
        }
    }
    break;

  case 347: /* function_declaration: optional_public_or_private_function $@15 function_declaration_header optional_emit_semis block_or_simple_block  */
                                                                                         {
        (yyvsp[-2].pFuncDecl)->body = (yyvsp[0].pExpression);
        (yyvsp[-2].pFuncDecl)->privateFunction = !(yyvsp[-4].b);
        (yyval.pFuncDecl) = (yyvsp[-2].pFuncDecl);
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterFunction((yyvsp[-2].pFuncDecl),tak);
        }
    }
    break;

  case 348: /* expression_block_finally: %empty  */
        {
        (yyval.pExpression) = nullptr;
    }
    break;

  case 349: /* $@16: %empty  */
                  {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 350: /* $@17: %empty  */
                             {
        yyextra->pop_nesteds();
    }
    break;

  case 351: /* expression_block_finally: "finally" $@16 '{' expressions $@17 '}'  */
          {
        (yyval.pExpression) = (yyvsp[-2].pExpression);
    }
    break;

  case 352: /* $@18: %empty  */
                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 353: /* $@19: %empty  */
                         {
        yyextra->pop_nesteds();
    }
    break;

  case 354: /* expression_block: '{' $@18 expressions $@19 '}' expression_block_finally  */
                                        {
        (yyval.pExpression) = (yyvsp[-3].pExpression);
        (yyval.pExpression)->at = tokRangeAt(scanner,(yylsp[-5]),(yylsp[0]));
        if ( (yyvsp[0].pExpression) ) {
            auto pF = (ExprBlock *) (yyvsp[0].pExpression);
            auto pB = (ExprBlock *) (yyval.pExpression);
            swap ( pB->finalList, pF->list );
            // gc_node — don't delete Expression
        }
    }
    break;

  case 355: /* expr_call_pipe_no_bracket: expr_call expr_full_block_assumed_piped  */
                                                           {
        if ( (yyvsp[-1].pExpression)->rtti_isCallLikeExpr() ) {
            auto pCall = (ExprLooksLikeCall *) (yyvsp[-1].pExpression);
            pCall->arguments.push_back((yyvsp[0].pExpression));
            pCall->pipedCallArgument = true;
            pCall->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else if ( (yyvsp[-1].pExpression)->rtti_isNamedCall() ) {
            // piped block on a named call: pad-aware resolution lands it on the block param
            auto nc = (ExprNamedCall *) (yyvsp[-1].pExpression);
            nc->nonNamedArguments.push_back((yyvsp[0].pExpression));
            nc->pipedCallArgument = true;
            nc->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else {
            das2_yyerror(scanner,"piped block requires a function call",tokAt(scanner,(yylsp[0])),
                CompilationError::cant_pipe);
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        }
    }
    break;

  case 356: /* expr_call_pipe_no_bracket: expr_method_call_no_bracket expr_full_block_assumed_piped  */
                                                                             {
        if ( (yyvsp[-1].pExpression)->rtti_isCallLikeExpr() ) {
            auto pCall = (ExprLooksLikeCall *) (yyvsp[-1].pExpression);
            pCall->arguments.push_back((yyvsp[0].pExpression));
            pCall->pipedCallArgument = true;
            pCall->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else if ( (yyvsp[-1].pExpression)->rtti_isNamedCall() ) {
            // piped block on a named call: pad-aware resolution lands it on the block param
            auto nc = (ExprNamedCall *) (yyvsp[-1].pExpression);
            nc->nonNamedArguments.push_back((yyvsp[0].pExpression));
            nc->pipedCallArgument = true;
            nc->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else {
            das2_yyerror(scanner,"piped block requires a function call",tokAt(scanner,(yylsp[0])),
                CompilationError::cant_pipe);
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        }
    }
    break;

  case 357: /* expr_call_pipe_no_bracket: expr_field_no_bracket expr_full_block_assumed_piped  */
                                                                       {
        if ( (yyvsp[-1].pExpression)->rtti_isCallLikeExpr() ) {
            auto pCall = (ExprLooksLikeCall *) (yyvsp[-1].pExpression);
            pCall->arguments.push_back((yyvsp[0].pExpression));
            pCall->pipedCallArgument = true;
            pCall->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else if ( (yyvsp[-1].pExpression)->rtti_isNamedCall() ) {
            // piped block on a named call: pad-aware resolution lands it on the block param
            auto nc = (ExprNamedCall *) (yyvsp[-1].pExpression);
            nc->nonNamedArguments.push_back((yyvsp[0].pExpression));
            nc->pipedCallArgument = true;
            nc->at = tokAt(scanner,(yyloc));
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        } else {
            das2_yyerror(scanner,"piped block requires a function call",tokAt(scanner,(yylsp[0])),
                CompilationError::cant_pipe);
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        }
    }
    break;

  case 358: /* expr_call_pipe_no_bracket: expr_named_call expr_full_block_assumed_piped  */
                                                                 {
        // free-function named call + piped block: pad-aware resolution lands it on the block param
        auto nc = (ExprNamedCall *) (yyvsp[-1].pExpression);
        nc->nonNamedArguments.push_back((yyvsp[0].pExpression));
        nc->pipedCallArgument = true;
        nc->at = tokAt(scanner,(yyloc));
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 359: /* $@20: %empty  */
                         {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
        ast_openDataBlock(scanner,*(yyvsp[-1].s),tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 360: /* $@21: %empty  */
                        {
        yyextra->pop_nesteds();
    }
    break;

  case 361: /* data_block: "name" '{' $@20 expressions $@21 '}'  */
          {
        (yyval.pExpression) = ast_dataBlock(scanner,(yyvsp[-2].pExpression),tokAt(scanner,(yyloc)));
        delete (yyvsp[-5].s);
    }
    break;

  case 362: /* data_element_name: "name"  */
                            { (yyval.pExpression) = ast_dataElementName(*(yyvsp[0].s),tokAt(scanner,(yylsp[0]))); delete (yyvsp[0].s); }
    break;

  case 363: /* data_element_name: string_builder  */
                            { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 364: /* $@22: %empty  */
                                                            {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
        ast_openDataElement(scanner,(yyvsp[-1].pExpression),tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 365: /* $@23: %empty  */
                        {
        yyextra->pop_nesteds();
    }
    break;

  case 366: /* data_element: name_in_namespace data_element_name '{' $@22 expressions $@23 '}'  */
          {
        (yyval.pExpression) = ast_dataElement(scanner,*(yyvsp[-6].s),(yyvsp[-5].pExpression),(yyvsp[-2].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[-6])));
        delete (yyvsp[-6].s);
    }
    break;

  case 367: /* expression_any: SEMICOLON  */
                                                  { (yyval.pExpression) = nullptr; }
    break;

  case 368: /* expression_any: data_block  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 369: /* expression_any: data_element  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 370: /* expression_any: expr_assign_no_bracket SEMICOLON  */
                                                    { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 371: /* expression_any: expression_delete SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 372: /* expression_any: expression_let  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 373: /* expression_any: expression_while_loop  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 374: /* expression_any: expression_unsafe  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 375: /* expression_any: expression_with  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 376: /* expression_any: expression_with_alias SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 377: /* expression_any: expression_for_loop  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 378: /* expression_any: expression_break SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 379: /* expression_any: expression_continue SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 380: /* expression_any: expression_return SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 381: /* expression_any: expression_yield SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 382: /* expression_any: expression_if_then_else  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 383: /* expression_any: expression_if_then_else_oneliner  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 384: /* expression_any: expression_try_catch  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 385: /* expression_any: expression_label SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 386: /* expression_any: expression_goto SEMICOLON  */
                                                  { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 387: /* expression_any: "pass" SEMICOLON  */
                                                  { (yyval.pExpression) = nullptr; }
    break;

  case 388: /* $@24: %empty  */
                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 389: /* $@25: %empty  */
                         {
        yyextra->pop_nesteds();
    }
    break;

  case 390: /* expression_any: '{' $@24 expressions $@25 '}' expression_block_finally  */
                                        {
        (yyval.pExpression) = (yyvsp[-3].pExpression);
        (yyval.pExpression)->at = tokRangeAt(scanner,(yylsp[-5]),(yylsp[0]));
        if ( (yyvsp[0].pExpression) ) {
            auto pF = (ExprBlock *) (yyvsp[0].pExpression);
            auto pB = (ExprBlock *) (yyval.pExpression);
            swap ( pB->finalList, pF->list );
            // gc_node — don't delete Expression
        }
    }
    break;

  case 391: /* expressions: %empty  */
        {
        (yyval.pExpression) = new ExprBlock();
        (yyval.pExpression)->at = LineInfo(yyextra->g_FileAccessStack.back(),
            yylloc.first_column,yylloc.first_line,yylloc.last_column,yylloc.last_line);
    }
    break;

  case 392: /* expressions: expressions expression_any  */
                                                        {
        (yyval.pExpression) = (yyvsp[-1].pExpression);
        if ( (yyvsp[0].pExpression) ) {
            static_cast<ExprBlock*>((yyvsp[-1].pExpression))->list.push_back((yyvsp[0].pExpression));
        }
    }
    break;

  case 393: /* expressions: expressions error  */
                                 {
        (void)(yyvsp[-1].pExpression); /* gc_node — don't delete Expression */ (yyval.pExpression) = nullptr; YYABORT;
    }
    break;

  case 394: /* optional_expr_list: %empty  */
        { (yyval.pExpression) = nullptr; }
    break;

  case 395: /* optional_expr_list: expr_list optional_comma  */
                                            { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 396: /* optional_expr_map_tuple_list: %empty  */
        { (yyval.pExpression) = nullptr; }
    break;

  case 397: /* optional_expr_map_tuple_list: expr_map_tuple_list optional_comma  */
                                                      { (yyval.pExpression) = (yyvsp[-1].pExpression); }
    break;

  case 398: /* type_declaration_no_options_list: type_declaration  */
                               {
        (yyval.pTypeDeclList) = new vector<Expression *>();
        (yyval.pTypeDeclList)->push_back(new ExprTypeDecl(tokAt(scanner,(yylsp[0])),(yyvsp[0].pTypeDecl)));
    }
    break;

  case 399: /* type_declaration_no_options_list: type_declaration_no_options_list c_or_s type_declaration  */
                                                                              {
        (yyval.pTypeDeclList) = (yyvsp[-2].pTypeDeclList);
        (yyval.pTypeDeclList)->push_back(new ExprTypeDecl(tokAt(scanner,(yylsp[0])),(yyvsp[0].pTypeDecl)));
    }
    break;

  case 400: /* name_in_namespace: "name"  */
                                               { (yyval.s) = (yyvsp[0].s); }
    break;

  case 401: /* name_in_namespace: "name" "::" "name"  */
                                               {
            auto ita = yyextra->das_module_alias.find(*(yyvsp[-2].s));
            if ( ita == yyextra->das_module_alias.end() ) {
                *(yyvsp[-2].s) += "::";
            } else {
                *(yyvsp[-2].s) = ita->second + "::";
            }
            *(yyvsp[-2].s) += *(yyvsp[0].s);
            delete (yyvsp[0].s);
            (yyval.s) = (yyvsp[-2].s);
        }
    break;

  case 402: /* name_in_namespace: "::" "name"  */
                                               { *(yyvsp[0].s) = "::" + *(yyvsp[0].s); (yyval.s) = (yyvsp[0].s); }
    break;

  case 403: /* expression_delete: "delete" expr  */
                                      {
        (yyval.pExpression) = new ExprDelete(tokAt(scanner,(yyloc)), (yyvsp[0].pExpression));
    }
    break;

  case 404: /* expression_delete: "delete" "explicit" expr  */
                                                   {
        auto delExpr = new ExprDelete(tokAt(scanner,(yyloc)), (yyvsp[0].pExpression));
        delExpr->native = true;
        (yyval.pExpression) = delExpr;
    }
    break;

  case 405: /* $@26: %empty  */
           { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 406: /* $@27: %empty  */
                                                                                                               { yyextra->das_arrow_depth --; }
    break;

  case 407: /* new_type_declaration: '<' $@26 type_declaration '>' $@27  */
                                                                                                                                                {
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 408: /* new_type_declaration: structure_type_declaration  */
                                               {
        (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl);
    }
    break;

  case 409: /* expr_new: "new" new_type_declaration  */
                                                       {
        (yyval.pExpression) = new ExprNew(tokAt(scanner,(yyloc)),(yyvsp[0].pTypeDecl),false);
    }
    break;

  case 410: /* expr_new: "new" new_type_declaration '(' use_initializer ')'  */
                                                                                     {
        (yyval.pExpression) = new ExprNew(tokAt(scanner,(yyloc)),(yyvsp[-3].pTypeDecl),true);
        ((ExprNew *)(yyval.pExpression))->initializer = (yyvsp[-1].b);
    }
    break;

  case 411: /* expr_new: "new" new_type_declaration '(' expr_list ')'  */
                                                                                    {
        auto pNew = new ExprNew(tokAt(scanner,(yyloc)),(yyvsp[-3].pTypeDecl),true);
        (yyval.pExpression) = parseFunctionArguments(pNew,(yyvsp[-1].pExpression));
    }
    break;

  case 412: /* expr_new: "new" new_type_declaration '(' make_struct_single ')'  */
                                                                                      {
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->at = tokRangeAt(scanner,(yylsp[-3]),(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-3].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = true; // $init;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        (yyval.pExpression) = new ExprAscend(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression));
    }
    break;

  case 413: /* expr_new: "new" new_type_declaration '(' "uninitialized" make_struct_single ')'  */
                                                                                                        {
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->at = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-4].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = false; // $init;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        (yyval.pExpression) = new ExprAscend(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression));
    }
    break;

  case 414: /* expr_new: "new" make_decl  */
                                    {
        (yyval.pExpression) = new ExprAscend(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
    }
    break;

  case 415: /* expression_break: "break"  */
                       { (yyval.pExpression) = new ExprBreak(tokAt(scanner,(yylsp[0]))); }
    break;

  case 416: /* expression_continue: "continue"  */
                          { (yyval.pExpression) = new ExprContinue(tokAt(scanner,(yylsp[0]))); }
    break;

  case 417: /* expression_return: "return"  */
                        {
        (yyval.pExpression) = new ExprReturn(tokAt(scanner,(yylsp[0])),nullptr);
    }
    break;

  case 418: /* expression_return: "return" expr  */
                                      {
        (yyval.pExpression) = new ExprReturn(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
    }
    break;

  case 419: /* expression_return: "return" "<-" expr  */
                                             {
        auto pRet = new ExprReturn(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
        pRet->moveSemantics = true;
        (yyval.pExpression) = pRet;
    }
    break;

  case 420: /* expression_yield: "yield" expr  */
                                     {
        (yyval.pExpression) = new ExprYield(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
    }
    break;

  case 421: /* expression_yield: "yield" "<-" expr  */
                                            {
        auto pRet = new ExprYield(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression));
        pRet->moveSemantics = true;
        (yyval.pExpression) = pRet;
    }
    break;

  case 422: /* expression_try_catch: "try" expression_block "recover" expression_block  */
                                                                                       {
        (yyval.pExpression) = new ExprTryCatch(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression));
    }
    break;

  case 423: /* kwd_let_var_or_nothing: "let"  */
                 { (yyval.b) = true; }
    break;

  case 424: /* kwd_let_var_or_nothing: "var"  */
                 { (yyval.b) = false; }
    break;

  case 425: /* kwd_let_var_or_nothing: %empty  */
                    { (yyval.b) = true; }
    break;

  case 426: /* kwd_let: "let"  */
                 { (yyval.b) = true; }
    break;

  case 427: /* kwd_let: "var"  */
                 { (yyval.b) = false; }
    break;

  case 428: /* optional_in_scope: "inscope"  */
                    { (yyval.b) = true; }
    break;

  case 429: /* optional_in_scope: %empty  */
                     { (yyval.b) = false; }
    break;

  case 430: /* tuple_expansion: "name"  */
                    {
        (yyval.pNameList) = new vector<string>();
        (yyval.pNameList)->push_back(*(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 431: /* tuple_expansion: tuple_expansion ',' "name"  */
                                             {
        (yyvsp[-2].pNameList)->push_back(*(yyvsp[0].s));
        delete (yyvsp[0].s);
        (yyval.pNameList) = (yyvsp[-2].pNameList);
    }
    break;

  case 432: /* tuple_expansion_variable_declaration: '(' tuple_expansion ')' ':' type_declaration_no_options copy_or_move_or_clone expr SEMICOLON  */
                                                                                                                                {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-6].pNameList),tokAt(scanner,(yylsp[-6])),(yyvsp[-3].pTypeDecl),(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
        (yyval.pVarDecl)->isTupleExpansion = true;
        (yyval.pVarDecl)->atEnd = tokAt(scanner,(yylsp[-1]));
    }
    break;

  case 433: /* tuple_expansion_variable_declaration: '(' tuple_expansion ')' optional_ref copy_or_move_or_clone expr SEMICOLON  */
                                                                                                        {
        auto typeDecl = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-5])));
        typeDecl->ref = (yyvsp[-3].b);
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-5].pNameList),tokAt(scanner,(yylsp[-5])),typeDecl,(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
        (yyval.pVarDecl)->isTupleExpansion = true;
        (yyval.pVarDecl)->atEnd = tokAt(scanner,(yylsp[-1]));
    }
    break;

  case 434: /* expression_let: kwd_let optional_in_scope optional_field_annotation let_variable_declaration  */
                                                                                                {
        (yyvsp[0].pVarDecl)->annotation = (yyvsp[-1].aaList);
        (yyval.pExpression) = ast_Let(scanner,(yyvsp[-3].b),(yyvsp[-2].b),(yyvsp[0].pVarDecl),tokAt(scanner,(yylsp[-3])),tokAt(scanner,(yylsp[0])));
    }
    break;

  case 435: /* expression_let: kwd_let optional_in_scope tuple_expansion_variable_declaration  */
                                                                             {
        (yyval.pExpression) = ast_Let(scanner,(yyvsp[-2].b),(yyvsp[-1].b),(yyvsp[0].pVarDecl),tokAt(scanner,(yylsp[-2])),tokAt(scanner,(yylsp[0])));
    }
    break;

  case 436: /* expression_let: kwd_let optional_in_scope '{' variable_declaration_list '}'  */
                                                                               {
        (yyval.pExpression) = ast_LetList(scanner,(yyvsp[-4].b),(yyvsp[-3].b),*(yyvsp[-1].pVarDeclList),tokAt(scanner,(yylsp[-4])),tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 437: /* $@28: %empty  */
                          { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 438: /* $@29: %empty  */
                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 439: /* expr_cast: "cast" '<' $@28 type_declaration_no_options '>' $@29 '(' expr ')'  */
                                                                                                                                                                                            {
        (yyval.pExpression) = new ExprCast(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),(yyvsp[-5].pTypeDecl));
    }
    break;

  case 440: /* $@30: %empty  */
                            { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 441: /* $@31: %empty  */
                                                                                                                                       { yyextra->das_arrow_depth --; }
    break;

  case 442: /* expr_cast: "upcast" '<' $@30 type_declaration_no_options '>' $@31 '(' expr ')'  */
                                                                                                                                                                                              {
        auto pCast = new ExprCast(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),(yyvsp[-5].pTypeDecl));
        pCast->upcast = true;
        (yyval.pExpression) = pCast;
    }
    break;

  case 443: /* $@32: %empty  */
                                 { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 444: /* $@33: %empty  */
                                                                                                                                            { yyextra->das_arrow_depth --; }
    break;

  case 445: /* expr_cast: "reinterpret" '<' $@32 type_declaration_no_options '>' $@33 '(' expr ')'  */
                                                                                                                                                                                                   {
        auto pCast = new ExprCast(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),(yyvsp[-5].pTypeDecl));
        pCast->reinterpret = true;
        (yyval.pExpression) = pCast;
    }
    break;

  case 446: /* $@34: %empty  */
                         { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 447: /* $@35: %empty  */
                                                                                                                         { yyextra->das_arrow_depth --; }
    break;

  case 448: /* expr_type_decl: "type" '<' $@34 type_declaration '>' $@35  */
                                                                                                                                                          {
        (yyval.pExpression) = new ExprTypeDecl(tokAt(scanner,(yylsp[-5])),(yyvsp[-2].pTypeDecl));
    }
    break;

  case 449: /* expr_type_info: "typeinfo" name_in_namespace '(' expr ')'  */
                                                                          {
            if ( (yyvsp[-1].pExpression)->rtti_isTypeDecl() ) {
                auto ptd = (ExprTypeDecl *)(yyvsp[-1].pExpression);
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-3].s),ptd->typeexpr);
                // gc_node — don't delete Expression
            } else {
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-3].s),(yyvsp[-1].pExpression));
            }
            delete (yyvsp[-3].s);
    }
    break;

  case 450: /* expr_type_info: "typeinfo" name_in_namespace '<' "name" '>' '(' expr ')'  */
                                                                                                {
            if ( (yyvsp[-1].pExpression)->rtti_isTypeDecl() ) {
                auto ptd = (ExprTypeDecl *)(yyvsp[-1].pExpression);
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-6].s),ptd->typeexpr,*(yyvsp[-4].s));
                // gc_node — don't delete Expression
            } else {
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-6].s),(yyvsp[-1].pExpression),*(yyvsp[-4].s));
            }
            delete (yyvsp[-6].s);
            delete (yyvsp[-4].s);
    }
    break;

  case 451: /* expr_type_info: "typeinfo" name_in_namespace '<' "name" c_or_s "name" '>' '(' expr ')'  */
                                                                                                                        {
            if ( (yyvsp[-1].pExpression)->rtti_isTypeDecl() ) {
                auto ptd = (ExprTypeDecl *)(yyvsp[-1].pExpression);
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-8].s),ptd->typeexpr,*(yyvsp[-6].s),*(yyvsp[-4].s));
                // gc_node — don't delete Expression
            } else {
                (yyval.pExpression) = new ExprTypeInfo(tokAt(scanner,(yyloc)),*(yyvsp[-8].s),(yyvsp[-1].pExpression),*(yyvsp[-6].s),*(yyvsp[-4].s));
            }
            delete (yyvsp[-8].s);
            delete (yyvsp[-6].s);
            delete (yyvsp[-4].s);
    }
    break;

  case 452: /* expr_list: expr  */
                      {
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 453: /* expr_list: "<-" expr  */
                             {
            (yyval.pExpression) = ast_makeMoveArgument(scanner, (yyvsp[0].pExpression), tokAt(scanner,(yyloc)));
    }
    break;

  case 454: /* expr_list: expr_list ',' expr  */
                                        {
            (yyval.pExpression) = new ExprSequence(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression));
    }
    break;

  case 455: /* expr_list: expr_list ',' "<-" expr  */
                                                   {
            (yyval.pExpression) = new ExprSequence(tokAt(scanner,(yyloc)),(yyvsp[-3].pExpression),ast_makeMoveArgument(scanner, (yyvsp[0].pExpression), tokAt(scanner,(yylsp[0]))));
    }
    break;

  case 456: /* block_or_simple_block: expression_block  */
                                    { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 457: /* block_or_simple_block: "=>" expr_no_bracket  */
                                                   {
            auto retE = new ExprReturn(tokAt(scanner,(yyloc)), (yyvsp[0].pExpression));
            auto blkE = new ExprBlock();
            blkE->at = tokAt(scanner,(yyloc));
            blkE->generated = true;
            blkE->list.push_back(retE);
            (yyval.pExpression) = blkE;
    }
    break;

  case 458: /* block_or_simple_block: "=>" "<-" expr_no_bracket  */
                                                          {
            auto retE = new ExprReturn(tokAt(scanner,(yyloc)), (yyvsp[0].pExpression));
            retE->moveSemantics = true;
            auto blkE = new ExprBlock();
            blkE->at = tokAt(scanner,(yyloc));
            blkE->generated = true;
            blkE->list.push_back(retE);
            (yyval.pExpression) = blkE;
    }
    break;

  case 459: /* block_or_lambda: '$'  */
                { (yyval.i) = 0;   /* block */  }
    break;

  case 460: /* block_or_lambda: '@'  */
                { (yyval.i) = 1;   /* lambda */ }
    break;

  case 461: /* block_or_lambda: "@@"  */
                  { (yyval.i) = 2;   /* local function */ }
    break;

  case 462: /* capture_entry: '&' "name"  */
                                    { (yyval.pCapt) = new CaptureEntry(*(yyvsp[0].s),CaptureMode::capture_by_reference); delete (yyvsp[0].s); }
    break;

  case 463: /* capture_entry: '=' "name"  */
                                    { (yyval.pCapt) = new CaptureEntry(*(yyvsp[0].s),CaptureMode::capture_by_copy); delete (yyvsp[0].s); }
    break;

  case 464: /* capture_entry: "<-" "name"  */
                                    { (yyval.pCapt) = new CaptureEntry(*(yyvsp[0].s),CaptureMode::capture_by_move); delete (yyvsp[0].s); }
    break;

  case 465: /* capture_entry: ":=" "name"  */
                                    { (yyval.pCapt) = new CaptureEntry(*(yyvsp[0].s),CaptureMode::capture_by_clone); delete (yyvsp[0].s); }
    break;

  case 466: /* capture_entry: "name" '(' "name" ')'  */
                                    { (yyval.pCapt) = ast_makeCaptureEntry(scanner,tokAt(scanner,(yylsp[-3])),*(yyvsp[-3].s),*(yyvsp[-1].s)); delete (yyvsp[-3].s); delete (yyvsp[-1].s); }
    break;

  case 467: /* capture_list: capture_entry  */
                         {
        (yyval.pCaptList) = new vector<CaptureEntry>();
        (yyval.pCaptList)->push_back(*(yyvsp[0].pCapt));
        delete (yyvsp[0].pCapt);
    }
    break;

  case 468: /* capture_list: capture_list ',' capture_entry  */
                                               {
        (yyvsp[-2].pCaptList)->push_back(*(yyvsp[0].pCapt));
        delete (yyvsp[0].pCapt);
        (yyval.pCaptList) = (yyvsp[-2].pCaptList);
    }
    break;

  case 469: /* optional_capture_list: %empty  */
        { (yyval.pCaptList) = nullptr; }
    break;

  case 470: /* optional_capture_list: "capture" '(' capture_list ')'  */
                                             { (yyval.pCaptList) = (yyvsp[-1].pCaptList); }
    break;

  case 471: /* expr_full_block: block_or_lambda optional_annotation_list optional_capture_list optional_function_argument_list optional_function_type optional_emit_semis block_or_simple_block  */
                                                                                                                {
        (yyval.pExpression) = ast_makeBlock(scanner,(yyvsp[-6].i),(yyvsp[-5].faList),(yyvsp[-4].pCaptList),(yyvsp[-3].pVarDeclList),(yyvsp[-2].pTypeDecl),(yyvsp[0].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),tokAt(scanner,(yylsp[-5])),tokAt(scanner,(yylsp[-4])));
    }
    break;

  case 472: /* expr_full_block_assumed_piped: block_or_lambda optional_annotation_list optional_capture_list optional_function_argument_list optional_function_type optional_emit_semis block_or_simple_block  */
                                                                                                                {
        (yyval.pExpression) = ast_makeBlock(scanner,(yyvsp[-6].i),(yyvsp[-5].faList),(yyvsp[-4].pCaptList),(yyvsp[-3].pVarDeclList),(yyvsp[-2].pTypeDecl),(yyvsp[0].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),tokAt(scanner,(yylsp[-5])),tokAt(scanner,(yylsp[-4])));
    }
    break;

  case 473: /* expr_full_block_assumed_piped: '{' expressions '}'  */
                                   {
        // block span is brace-to-brace (@$), not the statements' span (@block)
        (yyval.pExpression) = ast_makeBlock(scanner,0,nullptr,nullptr,nullptr,new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc))),(yyvsp[-1].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yyloc)),tokAt(scanner,(yyloc)),LineInfo());
    }
    break;

  case 474: /* expr_numeric_const: "integer constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstInt>(tokAt(scanner,(yylsp[0])),(int32_t)(yyvsp[0].i)); }
    break;

  case 475: /* expr_numeric_const: "unsigned integer constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstUInt>(tokAt(scanner,(yylsp[0])),(uint32_t)(yyvsp[0].ui)); }
    break;

  case 476: /* expr_numeric_const: "long integer constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstInt64>(tokAt(scanner,(yylsp[0])),(int64_t)(yyvsp[0].i64)); }
    break;

  case 477: /* expr_numeric_const: '-' "int64 minimum magnitude (requires minus)"  */
                                             { (yyval.pExpression) = newConstLiteral<ExprConstInt64>(tokAt(scanner,(yyloc)),int64_t(INT64_MIN)); }
    break;

  case 478: /* expr_numeric_const: "unsigned long integer constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstUInt64>(tokAt(scanner,(yylsp[0])),(uint64_t)(yyvsp[0].ui64)); }
    break;

  case 479: /* expr_numeric_const: "unsigned int8 constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstUInt8>(tokAt(scanner,(yylsp[0])),(uint8_t)(yyvsp[0].ui)); }
    break;

  case 480: /* expr_numeric_const: "floating point constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstFloat>(tokAt(scanner,(yylsp[0])),(float)(yyvsp[0].fd)); }
    break;

  case 481: /* expr_numeric_const: "float16 constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstFloat16>(tokAt(scanner,(yylsp[0])),(float)(yyvsp[0].fd)); }
    break;

  case 482: /* expr_numeric_const: "double constant"  */
                                              { (yyval.pExpression) = newConstLiteral<ExprConstDouble>(tokAt(scanner,(yylsp[0])),(double)(yyvsp[0].d)); }
    break;

  case 483: /* expr_assign_no_bracket: expr_no_bracket  */
                                                        { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 484: /* expr_assign_no_bracket: expr_no_bracket '=' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprCopy(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression)); }
    break;

  case 485: /* expr_assign_no_bracket: expr_no_bracket "<-" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 486: /* expr_assign_no_bracket: expr_no_bracket "<-" make_table_decl  */
                                                                   { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 487: /* expr_assign_no_bracket: expr_no_bracket "<-" array_comprehension  */
                                                                     { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 488: /* expr_assign_no_bracket: expr_no_bracket ":=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprClone(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 489: /* expr_assign_no_bracket: expr_no_bracket "!==" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprCopy(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression),true); }
    break;

  case 490: /* expr_assign_no_bracket: expr_no_bracket "!<-" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression),true); }
    break;

  case 491: /* expr_assign_no_bracket: expr_no_bracket "!<-" make_table_decl  */
                                                                      { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression),true); }
    break;

  case 492: /* expr_assign_no_bracket: expr_no_bracket "!<-" array_comprehension  */
                                                                        { (yyval.pExpression) = new ExprMove(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression),true); }
    break;

  case 493: /* expr_assign_no_bracket: expr_no_bracket "!:=" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprClone(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression),true); }
    break;

  case 494: /* expr_assign_no_bracket: expr_no_bracket "&=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"&=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 495: /* expr_assign_no_bracket: expr_no_bracket "|=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"|=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 496: /* expr_assign_no_bracket: expr_no_bracket "^=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"^=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 497: /* expr_assign_no_bracket: expr_no_bracket "&&=" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"&&=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 498: /* expr_assign_no_bracket: expr_no_bracket "||=" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"||=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 499: /* expr_assign_no_bracket: expr_no_bracket "^^=" expr_no_bracket  */
                                                                      { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"^^=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 500: /* expr_assign_no_bracket: expr_no_bracket "+=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"+=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 501: /* expr_assign_no_bracket: expr_no_bracket "-=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"-=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 502: /* expr_assign_no_bracket: expr_no_bracket "*=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"*=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 503: /* expr_assign_no_bracket: expr_no_bracket "/=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"/=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 504: /* expr_assign_no_bracket: expr_no_bracket "%=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"%=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 505: /* expr_assign_no_bracket: expr_no_bracket "<<=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<<=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 506: /* expr_assign_no_bracket: expr_no_bracket ">>=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">>=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 507: /* expr_assign_no_bracket: expr_no_bracket "<<<=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<<<=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 508: /* expr_assign_no_bracket: expr_no_bracket ">>>=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">>>=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 509: /* expr_named_call: name_in_namespace '(' '[' make_struct_fields ']' ')'  */
                                                                         {
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->arguments = (yyvsp[-2].pMakeStruct);
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 510: /* expr_named_call: name_in_namespace '(' expr_list ',' '[' make_struct_fields ']' ')'  */
                                                                                                  {
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-7].s));
        nc->nonNamedArguments = sequenceToList((yyvsp[-5].pExpression));
        nc->arguments = (yyvsp[-2].pMakeStruct);
        delete (yyvsp[-7].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 511: /* expr_named_call: name_in_namespace '(' expr_list ',' make_struct_fields ')'  */
                                                                                          {
        // bracket-less mixed named call: foo(pos..., name = value) -- named args are a strict suffix
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->nonNamedArguments = sequenceToList((yyvsp[-3].pExpression));
        nc->arguments = (yyvsp[-1].pMakeStruct);
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 512: /* expr_method_call_no_bracket: expr_no_bracket "->" "name" '(' ')'  */
                                                                    {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-4]),(yylsp[-2])), tokAt(scanner,(yylsp[-2])), (yyvsp[-4].pExpression), *(yyvsp[-2].s));
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
        delete (yyvsp[-2].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 513: /* expr_method_call_no_bracket: expr_no_bracket "->" "name" '(' expr_list ')'  */
                                                                                         {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-5]),(yylsp[-3])), tokAt(scanner,(yylsp[-3])), (yyvsp[-5].pExpression), *(yyvsp[-3].s));
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-5]),(yyloc));
        auto callArgs = sequenceToList((yyvsp[-1].pExpression));
        pInvoke->arguments.insert ( pInvoke->arguments.end(), callArgs.begin(), callArgs.end() );
        delete (yyvsp[-3].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 514: /* expr_method_call_no_bracket: expr_no_bracket "->" "name" '(' '[' make_struct_fields ']' ')'  */
                                                                                                     {
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-2].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-7].pExpression));
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 515: /* expr_method_call_no_bracket: expr_no_bracket "->" "name" '(' expr_list ',' make_struct_fields ')'  */
                                                                                                                      {
        // bracket-less mixed named method call: a->m(pos..., name = value)
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-1].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-7].pExpression));
        auto callArgs = sequenceToList((yyvsp[-3].pExpression));
        nc->nonNamedArguments.insert ( nc->nonNamedArguments.end(), callArgs.begin(), callArgs.end() );
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 516: /* expr_method_call_no_bracket: expr_no_bracket "->" "name" '(' make_struct_fields ')'  */
                                                                                             {
        // bracket-less all-named method call, no positional: a->m(name = value)
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-3].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-1].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-5].pExpression));
        delete (yyvsp[-3].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 517: /* func_addr_name: name_in_namespace  */
                                    {
        (yyval.pExpression) = new ExprAddr(tokAt(scanner,(yylsp[0])),*(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 518: /* func_addr_name: "$i" '(' expr ')'  */
                                          {
        auto expr = new ExprAddr(tokAt(scanner,(yylsp[-3])),"``MACRO``TAG``ADDR``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression), expr, "i");
    }
    break;

  case 519: /* func_addr_expr: "@@" func_addr_name  */
                                            {
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 520: /* $@36: %empty  */
                      { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 521: /* $@37: %empty  */
                                                                                                                                      { yyextra->das_arrow_depth --; }
    break;

  case 522: /* func_addr_expr: "@@" '<' $@36 type_declaration_no_options '>' $@37 func_addr_name  */
                                                                                                                                                                                             {
        auto expr = (ExprAddr *) ((yyvsp[0].pExpression)->rtti_isAddr() ? (yyvsp[0].pExpression) : (((ExprTag *) (yyvsp[0].pExpression))->value));
        expr->funcType = (yyvsp[-3].pTypeDecl);
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 523: /* $@38: %empty  */
                      { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 524: /* $@39: %empty  */
                                                                                                                                                                    { yyextra->das_arrow_depth --; }
    break;

  case 525: /* func_addr_expr: "@@" '<' $@38 optional_function_argument_list optional_function_type '>' $@39 func_addr_name  */
                                                                                                                                                                                                                           {
        auto expr = (ExprAddr *) ((yyvsp[0].pExpression)->rtti_isAddr() ? (yyvsp[0].pExpression) : (((ExprTag *) (yyvsp[0].pExpression))->value));
        expr->funcType = new TypeDecl(Type::tFunction, expr->at);
        expr->funcType->firstType = (yyvsp[-3].pTypeDecl);
        if ( (yyvsp[-4].pVarDeclList) ) {
            varDeclToTypeDecl(scanner, expr->funcType, (yyvsp[-4].pVarDeclList));
            deleteVariableDeclarationList((yyvsp[-4].pVarDeclList));
        }
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 526: /* expr_field_no_bracket: expr_no_bracket '.' "name"  */
                                                         {
        (yyval.pExpression) = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-2].pExpression), *(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 527: /* expr_field_no_bracket: expr_no_bracket '.' '.' "name"  */
                                                             {
        (yyval.pExpression) = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-3].pExpression), *(yyvsp[0].s), true);
        delete (yyvsp[0].s);
    }
    break;

  case 528: /* expr_field_no_bracket: expr_no_bracket "!." "name"  */
                                                            {
        (yyval.pExpression) = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-2].pExpression), *(yyvsp[0].s), true);
        delete (yyvsp[0].s);
    }
    break;

  case 529: /* expr_field_no_bracket: expr_no_bracket '.' "name" '(' ')'  */
                                                                 {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-4]),(yylsp[-2])), tokAt(scanner,(yylsp[-2])), (yyvsp[-4].pExpression), *(yyvsp[-2].s));
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
        delete (yyvsp[-2].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 530: /* expr_field_no_bracket: expr_no_bracket '.' "name" '(' expr_list ')'  */
                                                                                      {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-5]),(yylsp[-3])), tokAt(scanner,(yylsp[-3])), (yyvsp[-5].pExpression), *(yyvsp[-3].s));
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-5]),(yyloc));
        auto callArgs = sequenceToList((yyvsp[-1].pExpression));
        pInvoke->arguments.insert ( pInvoke->arguments.end(), callArgs.begin(), callArgs.end() );
        delete (yyvsp[-3].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 531: /* expr_field_no_bracket: expr_no_bracket "!." "name" '(' ')'  */
                                                                    {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-4]),(yylsp[-2])), tokAt(scanner,(yylsp[-2])), (yyvsp[-4].pExpression), *(yyvsp[-2].s), true);
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
        delete (yyvsp[-2].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 532: /* expr_field_no_bracket: expr_no_bracket "!." "name" '(' expr_list ')'  */
                                                                                         {
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-5]),(yylsp[-3])), tokAt(scanner,(yylsp[-3])), (yyvsp[-5].pExpression), *(yyvsp[-3].s), true);
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-5]),(yyloc));
        auto callArgs = sequenceToList((yyvsp[-1].pExpression));
        pInvoke->arguments.insert ( pInvoke->arguments.end(), callArgs.begin(), callArgs.end() );
        delete (yyvsp[-3].s);
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 533: /* expr_field_no_bracket: expr_no_bracket '.' "name" '(' '[' make_struct_fields ']' ')'  */
                                                                                                  {
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-2].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-7].pExpression));
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 534: /* expr_field_no_bracket: expr_no_bracket '.' "name" '(' expr_list ',' make_struct_fields ')'  */
                                                                                                                   {
        // bracket-less mixed named method call: a.m(pos..., name = value)
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-5].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-1].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-7].pExpression));
        auto callArgs = sequenceToList((yyvsp[-3].pExpression));
        nc->nonNamedArguments.insert ( nc->nonNamedArguments.end(), callArgs.begin(), callArgs.end() );
        delete (yyvsp[-5].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 535: /* expr_field_no_bracket: expr_no_bracket '.' "name" '(' make_struct_fields ')'  */
                                                                                          {
        // bracket-less all-named method call, no positional: a.m(name = value)
        auto nc = new ExprNamedCall(tokAt(scanner,(yyloc)),*(yyvsp[-3].s));
        nc->methodCall = true;
        nc->arguments = (yyvsp[-1].pMakeStruct);
        nc->nonNamedArguments.push_back((yyvsp[-5].pExpression));
        delete (yyvsp[-3].s);
        (yyval.pExpression) = nc;
    }
    break;

  case 536: /* expr_field_no_bracket: expr_no_bracket '.' basic_type_declaration '(' ')'  */
                                                                                   {
        auto method_name = das_to_string((yyvsp[-2].type));
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-4]),(yylsp[-2])), tokAt(scanner,(yylsp[-2])), (yyvsp[-4].pExpression), method_name);
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 537: /* expr_field_no_bracket: expr_no_bracket '.' basic_type_declaration '(' expr_list ')'  */
                                                                                                        {
        auto method_name = das_to_string((yyvsp[-3].type));
        auto pInvoke = makeInvokeMethod(tokAt(scanner,(yyloc)), tokRangeAt(scanner,(yylsp[-5]),(yylsp[-3])), tokAt(scanner,(yylsp[-3])), (yyvsp[-5].pExpression), method_name);
        pInvoke->atEnclosure = tokRangeAt(scanner,(yylsp[-5]),(yyloc));
        auto callArgs = sequenceToList((yyvsp[-1].pExpression));
        pInvoke->arguments.insert ( pInvoke->arguments.end(), callArgs.begin(), callArgs.end() );
        (yyval.pExpression) = pInvoke;
    }
    break;

  case 538: /* $@40: %empty  */
                                          { yyextra->das_suppress_errors=true; }
    break;

  case 539: /* $@41: %empty  */
                                                                                       { yyextra->das_suppress_errors=false; }
    break;

  case 540: /* expr_field_no_bracket: expr_no_bracket '.' $@40 error $@41  */
                                                                                                                               {
        (yyval.pExpression) = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-3])), (yyvsp[-4].pExpression), "");
        yyerrok;
    }
    break;

  case 541: /* expr_call: name_in_namespace '(' ')'  */
                                               {
            (yyval.pExpression) = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),*(yyvsp[-2].s));
            delete (yyvsp[-2].s);
    }
    break;

  case 542: /* expr_call: name_in_namespace '(' "uninitialized" ')'  */
                                                          {
            auto dd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            dd->makeType = yyextra->g_Program->makeTypeDeclaration(tokAt(scanner,(yylsp[-3])),*(yyvsp[-3].s));
            dd->useInitializer = false;
            dd->alwaysUseInitializer = true;
            delete (yyvsp[-3].s);
            (yyval.pExpression) = dd;
    }
    break;

  case 543: /* expr_call: name_in_namespace '(' make_struct_single ')'  */
                                                               {
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->at = tokRangeAt(scanner,(yylsp[-3]),(yyloc));
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = yyextra->g_Program->makeTypeDeclaration(tokAt(scanner,(yylsp[-3])),*(yyvsp[-3].s));
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = true;
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
            delete (yyvsp[-3].s);
            (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 544: /* expr_call: name_in_namespace '(' "uninitialized" make_struct_single ')'  */
                                                                                 {
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->at = tokRangeAt(scanner,(yylsp[-4]),(yyloc));
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = yyextra->g_Program->makeTypeDeclaration(tokAt(scanner,(yylsp[-4])),*(yyvsp[-4].s));
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = false;
            ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
            delete (yyvsp[-4].s);
            (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 545: /* expr_call: name_in_namespace '(' expr_list ')'  */
                                                                    {
            (yyval.pExpression) = parseFunctionArguments(yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),*(yyvsp[-3].s)),(yyvsp[-1].pExpression));
            delete (yyvsp[-3].s);
    }
    break;

  case 546: /* expr_call: basic_type_declaration '(' ')'  */
                                                    {
        (yyval.pExpression) = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),das_to_string((yyvsp[-2].type)));
    }
    break;

  case 547: /* expr_call: basic_type_declaration '(' expr_list ')'  */
                                                                         {
        (yyval.pExpression) = parseFunctionArguments(yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[0])),das_to_string((yyvsp[-3].type))),(yyvsp[-1].pExpression));
    }
    break;

  case 548: /* expr: expr_no_bracket  */
                                       { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 549: /* expr: make_table_decl  */
                                     { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 550: /* expr: array_comprehension  */
                                     { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 551: /* expr_no_bracket: "null"  */
                                              { (yyval.pExpression) = new ExprConstPtr(tokAt(scanner,(yylsp[0])),nullptr); }
    break;

  case 552: /* expr_no_bracket: name_in_namespace  */
                                              { (yyval.pExpression) = new ExprVar(tokAt(scanner,(yylsp[0])),*(yyvsp[0].s)); delete (yyvsp[0].s); }
    break;

  case 553: /* expr_no_bracket: expr_numeric_const  */
                                              { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 554: /* expr_no_bracket: expr_reader  */
                                              { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 555: /* expr_no_bracket: string_builder  */
                                              { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 556: /* expr_no_bracket: make_decl_no_bracket  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 557: /* expr_no_bracket: "true"  */
                                              { (yyval.pExpression) = new ExprConstBool(tokAt(scanner,(yylsp[0])),true); }
    break;

  case 558: /* expr_no_bracket: "false"  */
                                              { (yyval.pExpression) = new ExprConstBool(tokAt(scanner,(yylsp[0])),false); }
    break;

  case 559: /* expr_no_bracket: expr_field_no_bracket  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 560: /* expr_no_bracket: expr_mtag_no_bracket  */
                                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 561: /* expr_no_bracket: '!' expr_no_bracket  */
                                                         { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"!",(yyvsp[0].pExpression)); }
    break;

  case 562: /* expr_no_bracket: '~' expr_no_bracket  */
                                                         { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"~",(yyvsp[0].pExpression)); }
    break;

  case 563: /* expr_no_bracket: '+' expr_no_bracket  */
                                                             { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"+",(yyvsp[0].pExpression)); }
    break;

  case 564: /* expr_no_bracket: '-' expr_no_bracket  */
                                                             { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"-",(yyvsp[0].pExpression)); }
    break;

  case 565: /* expr_no_bracket: expr_no_bracket "<<" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<<", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 566: /* expr_no_bracket: expr_no_bracket ">>" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">>", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 567: /* expr_no_bracket: expr_no_bracket "<<<" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<<<", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 568: /* expr_no_bracket: expr_no_bracket ">>>" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">>>", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 569: /* expr_no_bracket: expr_no_bracket '+' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"+", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 570: /* expr_no_bracket: expr_no_bracket '-' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"-", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 571: /* expr_no_bracket: expr_no_bracket '*' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"*", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 572: /* expr_no_bracket: expr_no_bracket '/' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"/", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 573: /* expr_no_bracket: expr_no_bracket '%' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"%", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 574: /* expr_no_bracket: expr_no_bracket '<' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 575: /* expr_no_bracket: expr_no_bracket '>' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 576: /* expr_no_bracket: expr_no_bracket "==" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"==", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 577: /* expr_no_bracket: expr_no_bracket "!=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"!=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 578: /* expr_no_bracket: expr_no_bracket "<=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"<=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 579: /* expr_no_bracket: expr_no_bracket ">=" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),">=", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 580: /* expr_no_bracket: expr_no_bracket '&' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"&", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 581: /* expr_no_bracket: expr_no_bracket '|' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"|", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 582: /* expr_no_bracket: expr_no_bracket '^' expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"^", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 583: /* expr_no_bracket: expr_no_bracket "&&" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"&&", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 584: /* expr_no_bracket: expr_no_bracket "||" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"||", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 585: /* expr_no_bracket: expr_no_bracket "^^" expr_no_bracket  */
                                                                   { (yyval.pExpression) = new ExprOp2(tokAt(scanner,(yyloc)),"^^", (yyvsp[-2].pExpression), (yyvsp[0].pExpression)); }
    break;

  case 586: /* expr_no_bracket: expr_no_bracket ".." expr_no_bracket  */
                                                                   {
        auto itv = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"interval");
        itv->arguments.push_back((yyvsp[-2].pExpression));
        itv->arguments.push_back((yyvsp[0].pExpression));
        (yyval.pExpression) = itv;
    }
    break;

  case 587: /* expr_no_bracket: "++" expr_no_bracket  */
                                                            { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"++", (yyvsp[0].pExpression)); }
    break;

  case 588: /* expr_no_bracket: "--" expr_no_bracket  */
                                                            { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"--", (yyvsp[0].pExpression)); }
    break;

  case 589: /* expr_no_bracket: expr_no_bracket "++"  */
                                                            { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"+++", (yyvsp[-1].pExpression)); }
    break;

  case 590: /* expr_no_bracket: expr_no_bracket "--"  */
                                                            { (yyval.pExpression) = new ExprOp1(tokAt(scanner,(yyloc)),"---", (yyvsp[-1].pExpression)); }
    break;

  case 591: /* expr_no_bracket: '(' expr_list optional_comma ')'  */
                                                         {
            if ( (yyvsp[-2].pExpression)->rtti_isSequence() ) {
                auto mkt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
                mkt->values = sequenceToList((yyvsp[-2].pExpression));
                mkt->shorthandRecordNames = ast_tupleCollectShorthandNames(mkt->values);
                (yyval.pExpression) = mkt;
            } else if ( (yyvsp[-1].b) ) {
                auto mkt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
                mkt->values.push_back((yyvsp[-2].pExpression));
                mkt->shorthandRecordNames = ast_tupleCollectShorthandNames(mkt->values);
                (yyval.pExpression) = mkt;
            } else {
                (yyval.pExpression) = (yyvsp[-2].pExpression);
            }
        }
    break;

  case 592: /* expr_no_bracket: '(' make_struct_single ')'  */
                                      {
        auto mkt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
        for ( auto & arg : *(((ExprMakeStruct *)(yyvsp[-1].pExpression))->structs.back()) ) {
            mkt->values.push_back(arg->value);
            mkt->recordNames.push_back(arg->name);
        }
        // gc_node — don't delete Expression
        (yyval.pExpression) = mkt;
    }
    break;

  case 593: /* expr_no_bracket: expr_no_bracket '[' expr ']'  */
                                                            { (yyval.pExpression) = new ExprAt(tokAt(scanner,(yyloc)), (yyvsp[-3].pExpression), (yyvsp[-1].pExpression)); }
    break;

  case 594: /* expr_no_bracket: expr_no_bracket '.' '[' expr ']'  */
                                                                { (yyval.pExpression) = new ExprAt(tokAt(scanner,(yyloc)), (yyvsp[-4].pExpression), (yyvsp[-1].pExpression), true); }
    break;

  case 595: /* expr_no_bracket: expr_no_bracket "![" expr ']'  */
                                                               { (yyval.pExpression) = new ExprAt(tokAt(scanner,(yyloc)), (yyvsp[-3].pExpression), (yyvsp[-1].pExpression), true); }
    break;

  case 596: /* expr_no_bracket: expr_no_bracket "?[" expr ']'  */
                                                            { (yyval.pExpression) = new ExprSafeAt(tokAt(scanner,(yyloc)), (yyvsp[-3].pExpression), (yyvsp[-1].pExpression)); }
    break;

  case 597: /* expr_no_bracket: expr_no_bracket '.' "?[" expr ']'  */
                                                                { (yyval.pExpression) = new ExprSafeAt(tokAt(scanner,(yyloc)), (yyvsp[-4].pExpression), (yyvsp[-1].pExpression), true); }
    break;

  case 598: /* expr_no_bracket: expr_no_bracket "!?[" expr ']'  */
                                                               { (yyval.pExpression) = new ExprSafeAt(tokAt(scanner,(yyloc)), (yyvsp[-3].pExpression), (yyvsp[-1].pExpression), true); }
    break;

  case 599: /* expr_no_bracket: expr_no_bracket "?." "name"  */
                                                            { (yyval.pExpression) = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-2].pExpression), *(yyvsp[0].s)); delete (yyvsp[0].s); }
    break;

  case 600: /* expr_no_bracket: expr_no_bracket '.' "?." "name"  */
                                                                { (yyval.pExpression) = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-3].pExpression), *(yyvsp[0].s), true); delete (yyvsp[0].s); }
    break;

  case 601: /* expr_no_bracket: expr_no_bracket "!?." "name"  */
                                                               { (yyval.pExpression) = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[0])), (yyvsp[-2].pExpression), *(yyvsp[0].s), true); delete (yyvsp[0].s); }
    break;

  case 602: /* expr_no_bracket: func_addr_expr  */
                                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 603: /* expr_no_bracket: expr_call  */
                        { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 604: /* expr_no_bracket: '*' expr_no_bracket  */
                                                              { (yyval.pExpression) = new ExprPtr2Ref(tokAt(scanner,(yyloc)),(yyvsp[0].pExpression)); }
    break;

  case 605: /* expr_no_bracket: "deref" '(' expr ')'  */
                                                   { (yyval.pExpression) = new ExprPtr2Ref(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression)); }
    break;

  case 606: /* expr_no_bracket: "addr" '(' expr ')'  */
                                                   { (yyval.pExpression) = new ExprRef2Ptr(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression)); }
    break;

  case 607: /* $@42: %empty  */
                          { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 608: /* $@43: %empty  */
                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 609: /* expr_no_bracket: "addr" '<' $@42 type_declaration_no_options '>' $@43 '(' expr ')'  */
                                                                                                                                                                                            {
        auto pRef2Ptr = new ExprRef2Ptr(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression));
        pRef2Ptr->generated = true;
        auto pCast = new ExprCast(tokAt(scanner,(yyloc)),pRef2Ptr,(yyvsp[-5].pTypeDecl));
        pCast->reinterpret = true;
        pCast->fromAddrSugar = true;
        (yyval.pExpression) = pCast;
    }
    break;

  case 610: /* expr_no_bracket: expr_generator  */
                                                   { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 611: /* expr_no_bracket: expr_no_bracket "??" expr_no_bracket  */
                                                                         { (yyval.pExpression) = new ExprNullCoalescing(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression)); }
    break;

  case 612: /* expr_no_bracket: expr_no_bracket "!??" expr_no_bracket  */
                                                                            {
        auto nc = new ExprNullCoalescing(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression));
        nc->no_promotion = true;
        (yyval.pExpression) = nc;
    }
    break;

  case 613: /* expr_no_bracket: expr_no_bracket '?' expr_no_bracket ':' expr_no_bracket  */
                                                                                           {
            (yyval.pExpression) = new ExprOp3(tokAt(scanner,(yyloc)),"?",(yyvsp[-4].pExpression),(yyvsp[-2].pExpression),(yyvsp[0].pExpression));
        }
    break;

  case 614: /* $@44: %empty  */
                                                          { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 615: /* $@45: %empty  */
                                                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 616: /* expr_no_bracket: expr_no_bracket "is" "type" '<' $@44 type_declaration_no_options '>' $@45  */
                                                                                                                                                                                                      {
        (yyval.pExpression) = new ExprIs(tokAt(scanner,(yyloc)),(yyvsp[-7].pExpression),(yyvsp[-2].pTypeDecl));
    }
    break;

  case 617: /* expr_no_bracket: expr_no_bracket "is" basic_type_declaration  */
                                                                          {
        auto vdecl = new TypeDecl((yyvsp[0].type), tokAt(scanner,(yyloc)));
        vdecl->at = tokAt(scanner,(yylsp[0]));
        (yyval.pExpression) = new ExprIs(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),vdecl);
    }
    break;

  case 618: /* expr_no_bracket: expr_no_bracket "is" "name"  */
                                                         {
        (yyval.pExpression) = new ExprIsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),*(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 619: /* $@46: %empty  */
                                                         { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 620: /* $@47: %empty  */
                                                                                                                                                                    { yyextra->das_arrow_depth --; }
    break;

  case 621: /* expr_no_bracket: expr_no_bracket "!is" "type" '<' $@46 type_declaration_no_options '>' $@47  */
                                                                                                                                                                                                     {
        auto isx = new ExprIs(tokAt(scanner,(yyloc)),(yyvsp[-7].pExpression),(yyvsp[-2].pTypeDecl));
        isx->no_promotion = true;
        (yyval.pExpression) = isx;
    }
    break;

  case 622: /* expr_no_bracket: expr_no_bracket "!is" basic_type_declaration  */
                                                                         {
        auto vdecl = new TypeDecl((yyvsp[0].type), tokAt(scanner,(yyloc)));
        vdecl->at = tokAt(scanner,(yylsp[0]));
        auto isx = new ExprIs(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),vdecl);
        isx->no_promotion = true;
        (yyval.pExpression) = isx;
    }
    break;

  case 623: /* expr_no_bracket: expr_no_bracket "!is" "name"  */
                                                        {
        auto isv = new ExprIsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),*(yyvsp[0].s));
        isv->no_promotion = true;
        (yyval.pExpression) = isv;
        delete (yyvsp[0].s);
    }
    break;

  case 624: /* expr_no_bracket: expr_no_bracket "as" "name"  */
                                                         {
        (yyval.pExpression) = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),*(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 625: /* $@48: %empty  */
                                                          { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 626: /* $@49: %empty  */
                                                                                                                                                          { yyextra->das_arrow_depth --; }
    break;

  case 627: /* expr_no_bracket: expr_no_bracket "as" "type" '<' $@48 type_declaration '>' $@49  */
                                                                                                                                                                                           {
        auto vname = (yyvsp[-2].pTypeDecl)->describe();
        (yyval.pExpression) = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-7].pExpression),vname);
        delete (yyvsp[-2].pTypeDecl);
    }
    break;

  case 628: /* expr_no_bracket: expr_no_bracket "as" basic_type_declaration  */
                                                                          {
        (yyval.pExpression) = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),das_to_string((yyvsp[0].type)));
    }
    break;

  case 629: /* expr_no_bracket: expr_no_bracket "!as" "name"  */
                                                        {
        auto asv = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),*(yyvsp[0].s));
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
        delete (yyvsp[0].s);
    }
    break;

  case 630: /* $@50: %empty  */
                                                         { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 631: /* $@51: %empty  */
                                                                                                                                                         { yyextra->das_arrow_depth --; }
    break;

  case 632: /* expr_no_bracket: expr_no_bracket "!as" "type" '<' $@50 type_declaration '>' $@51  */
                                                                                                                                                                                          {
        auto vname = (yyvsp[-2].pTypeDecl)->describe();
        auto asv = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-7].pExpression),vname);
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
        delete (yyvsp[-2].pTypeDecl);
    }
    break;

  case 633: /* expr_no_bracket: expr_no_bracket "!as" basic_type_declaration  */
                                                                         {
        auto asv = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),das_to_string((yyvsp[0].type)));
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
    }
    break;

  case 634: /* expr_no_bracket: expr_no_bracket '?' "as" "name"  */
                                                             {
        (yyval.pExpression) = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-3].pExpression),*(yyvsp[0].s));
        delete (yyvsp[0].s);
    }
    break;

  case 635: /* $@52: %empty  */
                                                              { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 636: /* $@53: %empty  */
                                                                                                                                                              { yyextra->das_arrow_depth --; }
    break;

  case 637: /* expr_no_bracket: expr_no_bracket '?' "as" "type" '<' $@52 type_declaration '>' $@53  */
                                                                                                                                                                                               {
        auto vname = (yyvsp[-2].pTypeDecl)->describe();
        (yyval.pExpression) = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-8].pExpression),vname);
        delete (yyvsp[-2].pTypeDecl);
    }
    break;

  case 638: /* expr_no_bracket: expr_no_bracket '?' "as" basic_type_declaration  */
                                                                              {
        (yyval.pExpression) = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-3].pExpression),das_to_string((yyvsp[0].type)));
    }
    break;

  case 639: /* expr_no_bracket: expr_no_bracket "!?as" "name"  */
                                                         {
        auto asv = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),*(yyvsp[0].s));
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
        delete (yyvsp[0].s);
    }
    break;

  case 640: /* $@54: %empty  */
                                                          { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 641: /* $@55: %empty  */
                                                                                                                                                          { yyextra->das_arrow_depth --; }
    break;

  case 642: /* expr_no_bracket: expr_no_bracket "!?as" "type" '<' $@54 type_declaration '>' $@55  */
                                                                                                                                                                                           {
        auto vname = (yyvsp[-2].pTypeDecl)->describe();
        auto asv = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-7].pExpression),vname);
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
        delete (yyvsp[-2].pTypeDecl);
    }
    break;

  case 643: /* expr_no_bracket: expr_no_bracket "!?as" basic_type_declaration  */
                                                                          {
        auto asv = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),das_to_string((yyvsp[0].type)));
        asv->no_promotion = true;
        (yyval.pExpression) = asv;
    }
    break;

  case 644: /* expr_no_bracket: expr_type_info  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 645: /* expr_no_bracket: expr_type_decl  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 646: /* expr_no_bracket: expr_cast  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 647: /* expr_no_bracket: expr_new  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 648: /* expr_no_bracket: expr_method_call_no_bracket  */
                                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 649: /* expr_no_bracket: expr_named_call  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 650: /* expr_no_bracket: expr_full_block  */
                                                { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 651: /* expr_no_bracket: expr_no_bracket "<|" expr_no_bracket  */
                                                                      { (yyval.pExpression) = ast_lpipe(scanner,(yyvsp[-2].pExpression),(yyvsp[0].pExpression),tokAt(scanner,(yylsp[-1])),true); }
    break;

  case 652: /* expr_no_bracket: expr_no_bracket "|>" expr_no_bracket  */
                                                                      { (yyval.pExpression) = ast_rpipe(scanner,(yyvsp[-2].pExpression),(yyvsp[0].pExpression),tokAt(scanner,(yylsp[-1]))); }
    break;

  case 653: /* expr_no_bracket: expr_no_bracket "|>" basic_type_declaration  */
                                                                     {
        auto fncall = yyextra->g_Program->makeCall(tokAt(scanner,(yylsp[0])),tokAt(scanner,(yylsp[0])),das_to_string((yyvsp[0].type)));
        (yyval.pExpression) = ast_rpipe(scanner,(yyvsp[-2].pExpression),fncall,tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 654: /* expr_no_bracket: expr_call_pipe_no_bracket  */
                                        { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 655: /* expr_no_bracket: "unsafe" '(' expr ')'  */
                                         {
            (yyvsp[-1].pExpression)->alwaysSafe = true;
            (yyvsp[-1].pExpression)->userSaidItsSafe = true;
            (yyval.pExpression) = (yyvsp[-1].pExpression);
        }
    break;

  case 656: /* expr_no_bracket: expr_no_bracket "=>" expr_no_bracket  */
                                                               {
        ExprMakeTuple * mt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
        mt->values.push_back((yyvsp[-2].pExpression));
        mt->values.push_back((yyvsp[0].pExpression));
        (yyval.pExpression) = mt;
    }
    break;

  case 657: /* expr_no_bracket: expr_no_bracket "=>" make_table_decl  */
                                                               {
        ExprMakeTuple * mt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
        mt->values.push_back((yyvsp[-2].pExpression));
        mt->values.push_back((yyvsp[0].pExpression));
        (yyval.pExpression) = mt;
    }
    break;

  case 658: /* expr_no_bracket: expr_no_bracket "=>" array_comprehension  */
                                                                   {
        ExprMakeTuple * mt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
        mt->values.push_back((yyvsp[-2].pExpression));
        mt->values.push_back((yyvsp[0].pExpression));
        (yyval.pExpression) = mt;
    }
    break;

  case 659: /* expr_generator: "generator" '<' type_declaration_no_options '>' optional_capture_list '(' ')'  */
                                                                                                              {
        (yyval.pExpression) = ast_makeGenerator(scanner,(yyvsp[-4].pTypeDecl),(yyvsp[-2].pCaptList),nullptr,tokAt(scanner,(yylsp[-6])),tokAt(scanner,(yylsp[-2])));
    }
    break;

  case 660: /* expr_generator: "generator" '<' type_declaration_no_options '>' optional_capture_list '(' expr ')'  */
                                                                                                                            {
        (yyval.pExpression) = ast_makeGenerator(scanner,(yyvsp[-5].pTypeDecl),(yyvsp[-3].pCaptList),(yyvsp[-1].pExpression),tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[-3])));
    }
    break;

  case 661: /* expr_generator: "generator" '<' type_declaration_no_options '>' optional_capture_list optional_emit_semis expression_block  */
                                                                                                                                                  {
        auto closure = new ExprMakeBlock(tokAt(scanner,(yylsp[0])),(yyvsp[0].pExpression));
        ((ExprBlock *)(yyvsp[0].pExpression))->returnType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pExpression) = ast_makeGenerator(scanner,(yyvsp[-4].pTypeDecl),(yyvsp[-2].pCaptList),closure,tokAt(scanner,(yyloc)),tokAt(scanner,(yylsp[-2])));
    }
    break;

  case 662: /* expr_mtag_no_bracket: "$$" '(' expr ')'  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),"e"); }
    break;

  case 663: /* expr_mtag_no_bracket: "$i" '(' expr ')'  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),"i"); }
    break;

  case 664: /* expr_mtag_no_bracket: "$v" '(' expr ')'  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),"v"); }
    break;

  case 665: /* expr_mtag_no_bracket: "$b" '(' expr ')'  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),"b"); }
    break;

  case 666: /* expr_mtag_no_bracket: "$a" '(' expr ')'  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),"a"); }
    break;

  case 667: /* expr_mtag_no_bracket: "..."  */
                                                     { (yyval.pExpression) = new ExprTag(tokAt(scanner,(yylsp[0])),nullptr,"..."); }
    break;

  case 668: /* expr_mtag_no_bracket: "$c" '(' expr ')' '(' ')'  */
                                                                  {
            auto ccall = yyextra->g_Program->makeCall(tokRangeAt(scanner,(yylsp[-1]),(yylsp[0])),tokAt(scanner,(yylsp[0])),"``MACRO``TAG``CALL``");
            (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-3].pExpression),ccall,"c");
        }
    break;

  case 669: /* expr_mtag_no_bracket: "$c" '(' expr ')' '(' expr_list ')'  */
                                                                                      {
            auto ccall = parseFunctionArguments(yyextra->g_Program->makeCall(tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),tokAt(scanner,(yylsp[0])),"``MACRO``TAG``CALL``"),(yyvsp[-1].pExpression));
            (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-4].pExpression),ccall,"c");
        }
    break;

  case 670: /* expr_mtag_no_bracket: expr_no_bracket '.' "$f" '(' expr ')'  */
                                                                           {
        auto cfield = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-5].pExpression), "``MACRO``TAG``FIELD``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 671: /* expr_mtag_no_bracket: expr_no_bracket "?." "$f" '(' expr ')'  */
                                                                            {
        auto cfield = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-5].pExpression), "``MACRO``TAG``FIELD``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 672: /* expr_mtag_no_bracket: expr_no_bracket '.' '.' "$f" '(' expr ')'  */
                                                                               {
        auto cfield = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-6].pExpression), "``MACRO``TAG``FIELD``", true);
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 673: /* expr_mtag_no_bracket: expr_no_bracket "!." "$f" '(' expr ')'  */
                                                                              {
        auto cfield = new ExprField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-5].pExpression), "``MACRO``TAG``FIELD``", true);
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 674: /* expr_mtag_no_bracket: expr_no_bracket '.' "?." "$f" '(' expr ')'  */
                                                                                {
        auto cfield = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-6].pExpression), "``MACRO``TAG``FIELD``", true);
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 675: /* expr_mtag_no_bracket: expr_no_bracket "!?." "$f" '(' expr ')'  */
                                                                               {
        auto cfield = new ExprSafeField(tokAt(scanner,(yyloc)), tokAt(scanner,(yylsp[-1])), (yyvsp[-5].pExpression), "``MACRO``TAG``FIELD``", true);
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 676: /* expr_mtag_no_bracket: expr_no_bracket "as" "$f" '(' expr ')'  */
                                                                              {
        auto cfield = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),"``MACRO``TAG``FIELD``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 677: /* expr_mtag_no_bracket: expr_no_bracket "!as" "$f" '(' expr ')'  */
                                                                             {
        auto cfield = new ExprAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),"``MACRO``TAG``FIELD``");
        cfield->no_promotion = true;
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 678: /* expr_mtag_no_bracket: expr_no_bracket '?' "as" "$f" '(' expr ')'  */
                                                                                  {
        auto cfield = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-6].pExpression),"``MACRO``TAG``FIELD``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 679: /* expr_mtag_no_bracket: expr_no_bracket "!?as" "$f" '(' expr ')'  */
                                                                              {
        auto cfield = new ExprSafeAsVariant(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),"``MACRO``TAG``FIELD``");
        cfield->no_promotion = true;
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 680: /* expr_mtag_no_bracket: expr_no_bracket "is" "$f" '(' expr ')'  */
                                                                              {
        auto cfield = new ExprIsVariant(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),"``MACRO``TAG``FIELD``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 681: /* expr_mtag_no_bracket: expr_no_bracket "!is" "$f" '(' expr ')'  */
                                                                             {
        auto cfield = new ExprIsVariant(tokAt(scanner,(yyloc)),(yyvsp[-5].pExpression),"``MACRO``TAG``FIELD``");
        cfield->no_promotion = true;
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),cfield,"f");
    }
    break;

  case 682: /* expr_mtag_no_bracket: "@@" "$c" '(' expr ')'  */
                                                           {
        auto ccall = new ExprAddr(tokAt(scanner,(yylsp[-4])),"``MACRO``TAG``ADDR``");
        (yyval.pExpression) = new ExprTag(tokAt(scanner,(yyloc)),(yyvsp[-1].pExpression),ccall,"c");
    }
    break;

  case 683: /* optional_field_annotation: %empty  */
                                      { (yyval.aaList) = nullptr; }
    break;

  case 684: /* optional_field_annotation: metadata_argument_list  */
                                      { (yyval.aaList) = (yyvsp[0].aaList); }
    break;

  case 685: /* optional_override: %empty  */
                      { (yyval.i) = OVERRIDE_NONE; }
    break;

  case 686: /* optional_override: "override"  */
                      { (yyval.i) = OVERRIDE_OVERRIDE; }
    break;

  case 687: /* optional_override: "sealed"  */
                      { (yyval.i) = OVERRIDE_SEALED; }
    break;

  case 688: /* optional_constant: %empty  */
                        { (yyval.b) = false; }
    break;

  case 689: /* optional_constant: "const"  */
                        { (yyval.b) = true; }
    break;

  case 690: /* optional_public_or_private_member_variable: %empty  */
                        { (yyval.b) = false; }
    break;

  case 691: /* optional_public_or_private_member_variable: "public"  */
                        { (yyval.b) = false; }
    break;

  case 692: /* optional_public_or_private_member_variable: "private"  */
                        { (yyval.b) = true; }
    break;

  case 693: /* optional_static_member_variable: %empty  */
                        { (yyval.b) = false; }
    break;

  case 694: /* optional_static_member_variable: "static"  */
                        { (yyval.b) = true; }
    break;

  case 695: /* structure_variable_declaration: optional_field_annotation optional_static_member_variable optional_override optional_public_or_private_member_variable variable_declaration  */
                                                                                                                                                                                      {
        (yyvsp[0].pVarDecl)->override = (yyvsp[-2].i) == OVERRIDE_OVERRIDE;
        (yyvsp[0].pVarDecl)->sealed = (yyvsp[-2].i) == OVERRIDE_SEALED;
        (yyvsp[0].pVarDecl)->annotation = (yyvsp[-4].aaList);
        (yyvsp[0].pVarDecl)->isPrivate = (yyvsp[-1].b);
        (yyvsp[0].pVarDecl)->isStatic = (yyvsp[-3].b);
        (yyval.pVarDecl) = (yyvsp[0].pVarDecl);
    }
    break;

  case 696: /* struct_variable_declaration_list: %empty  */
        {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 697: /* struct_variable_declaration_list: struct_variable_declaration_list "new line, semicolon"  */
                                                                 { (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList); }
    break;

  case 698: /* struct_variable_declaration_list: struct_variable_declaration_list "typedef" "name" '=' type_declaration SEMICOLON  */
                                                                                                                {
        (yyval.pVarDeclList) = (yyvsp[-5].pVarDeclList);
        ast_structureAlias(scanner,(yyvsp[-3].s),(yyvsp[-1].pTypeDecl),tokAt(scanner,(yylsp[-4])));
    }
    break;

  case 699: /* $@56: %empty  */
                                               {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeStructureFields(tak);
        }
    }
    break;

  case 700: /* struct_variable_declaration_list: struct_variable_declaration_list $@56 structure_variable_declaration SEMICOLON  */
                                                     {
        (yyval.pVarDeclList) = (yyvsp[-3].pVarDeclList);
        if ( (yyvsp[-1].pVarDecl) ) (yyvsp[-3].pVarDeclList)->push_back((yyvsp[-1].pVarDecl));
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[-3]));
            for ( auto & crd : yyextra->g_CommentReaders ) {
                for ( const auto & nl : *((yyvsp[-1].pVarDecl)->pNameList) ) {
                    crd->afterStructureField(nl.name.c_str(), nl.at);
                }
            }
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterStructureFields(tak);
        }
    }
    break;

  case 701: /* $@57: %empty  */
                                                                                                                             {
                if ( !yyextra->g_CommentReaders.empty() ) {
                    auto tak = tokAt(scanner,(yylsp[-2]));
                    for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeFunction(tak);
                }
            }
    break;

  case 702: /* struct_variable_declaration_list: struct_variable_declaration_list optional_annotation_list_with_emit_semis def_or_function optional_public_or_private_member_variable "abstract" optional_constant $@57 function_declaration_header SEMICOLON  */
                                                          {
                if ( !yyextra->g_CommentReaders.empty() ) {
                    auto tak = tokAt(scanner,(yylsp[-1]));
                    for ( auto & crd : yyextra->g_CommentReaders ) crd->afterFunction((yyvsp[-1].pFuncDecl),tak);
                }
                (yyvsp[-1].pFuncDecl)->isTemplate = yyextra->g_thisStructure ? yyextra->g_thisStructure->isTemplate : false;
                (yyval.pVarDeclList) = ast_structVarDefAbstract(scanner,(yyvsp[-8].pVarDeclList),(yyvsp[-7].faList),(yyvsp[-5].b),(yyvsp[-3].b), (yyvsp[-1].pFuncDecl));
            }
    break;

  case 703: /* $@58: %empty  */
                                                                                                                                                                                 {
                if ( !yyextra->g_CommentReaders.empty() ) {
                    auto tak = tokAt(scanner,(yylsp[0]));
                    for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeFunction(tak);
                }
            }
    break;

  case 704: /* struct_variable_declaration_list: struct_variable_declaration_list optional_annotation_list_with_emit_semis def_or_function optional_public_or_private_member_variable optional_static_member_variable optional_override optional_constant $@58 function_declaration_header optional_emit_semis block_or_simple_block  */
                                                                                                 {
                if ( !yyextra->g_CommentReaders.empty() ) {
                    auto tak = tokAt(scanner,(yylsp[0]));
                    for ( auto & crd : yyextra->g_CommentReaders ) crd->afterFunction((yyvsp[-2].pFuncDecl),tak);
                }
                (yyvsp[-2].pFuncDecl)->isTemplate = yyextra->g_thisStructure ? yyextra->g_thisStructure->isTemplate : false;
                (yyval.pVarDeclList) = ast_structVarDef(scanner,(yyvsp[-10].pVarDeclList),(yyvsp[-9].faList),(yyvsp[-6].b),(yyvsp[-7].b),(yyvsp[-5].i),(yyvsp[-4].b),(yyvsp[-2].pFuncDecl),(yyvsp[0].pExpression),tokRangeAt(scanner,(yylsp[-8]),(yylsp[0])),tokAt(scanner,(yylsp[-9])));
            }
    break;

  case 705: /* function_argument_declaration_no_type: optional_field_annotation kwd_let_var_or_nothing variable_declaration_no_type  */
                                                                                                          {
            (yyval.pVarDecl) = (yyvsp[0].pVarDecl);
            if ( (yyvsp[-1].b) ) {
                (yyvsp[0].pVarDecl)->pTypeDecl->constant = true;
            } else {
                (yyvsp[0].pVarDecl)->pTypeDecl->removeConstant = true;
            }
            (yyvsp[0].pVarDecl)->annotation = (yyvsp[-2].aaList);
        }
    break;

  case 706: /* function_argument_declaration_type: optional_field_annotation kwd_let_var_or_nothing variable_declaration_type  */
                                                                                                       {
            (yyval.pVarDecl) = (yyvsp[0].pVarDecl);
            if ( (yyvsp[-1].b) ) {
                (yyvsp[0].pVarDecl)->pTypeDecl->constant = true;
            } else {
                (yyvsp[0].pVarDecl)->pTypeDecl->removeConstant = true;
            }
            (yyvsp[0].pVarDecl)->annotation = (yyvsp[-2].aaList);
        }
    break;

  case 707: /* function_argument_declaration_type: "$a" '(' expr ')'  */
                                     {
            auto na = new vector<VariableNameAndPosition>();
            na->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1]))));
            auto decl = new VariableDeclaration(na, new TypeDecl(Type::none, tokAt(scanner,(yyloc))), (yyvsp[-1].pExpression));
            decl->pTypeDecl->isTag = true;
            (yyval.pVarDecl) = decl;
        }
    break;

  case 708: /* function_argument_list: function_argument_declaration_no_type  */
                                                                                      { (yyval.pVarDeclList) = new vector<VariableDeclaration*>(); (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 709: /* function_argument_list: function_argument_declaration_type  */
                                                                                      { (yyval.pVarDeclList) = new vector<VariableDeclaration*>(); (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 710: /* function_argument_list: function_argument_declaration_no_type ';' function_argument_list  */
                                                                                      { (yyval.pVarDeclList) = (yyvsp[0].pVarDeclList); (yyvsp[0].pVarDeclList)->insert((yyvsp[0].pVarDeclList)->begin(),(yyvsp[-2].pVarDecl)); }
    break;

  case 711: /* function_argument_list: function_argument_declaration_type ';' function_argument_list  */
                                                                                      { (yyval.pVarDeclList) = (yyvsp[0].pVarDeclList); (yyvsp[0].pVarDeclList)->insert((yyvsp[0].pVarDeclList)->begin(),(yyvsp[-2].pVarDecl)); }
    break;

  case 712: /* function_argument_list: function_argument_declaration_type ',' function_argument_list  */
                                                                                      { (yyval.pVarDeclList) = (yyvsp[0].pVarDeclList); (yyvsp[0].pVarDeclList)->insert((yyvsp[0].pVarDeclList)->begin(),(yyvsp[-2].pVarDecl)); }
    break;

  case 713: /* tuple_type: type_declaration  */
                                    {
        (yyval.pVarDecl) = new VariableDeclaration(nullptr,(yyvsp[0].pTypeDecl),nullptr);
    }
    break;

  case 714: /* tuple_type: "name" ':' type_declaration  */
                                                   {
        auto na = new vector<VariableNameAndPosition>();
        na->push_back(VariableNameAndPosition(*(yyvsp[-2].s),"",tokAt(scanner,(yylsp[-2]))));
        (yyval.pVarDecl) = new VariableDeclaration(na,(yyvsp[0].pTypeDecl),nullptr);
        delete (yyvsp[-2].s);
    }
    break;

  case 715: /* tuple_type_list: tuple_type  */
                                                       { (yyval.pVarDeclList) = new vector<VariableDeclaration*>(); (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 716: /* tuple_type_list: tuple_type_list c_or_s tuple_type  */
                                                       { (yyval.pVarDeclList) = (yyvsp[-2].pVarDeclList); (yyvsp[-2].pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 717: /* tuple_alias_type_list: %empty  */
      {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 718: /* tuple_alias_type_list: tuple_type  */
                       {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
        (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl));
    }
    break;

  case 719: /* tuple_alias_type_list: tuple_alias_type_list semis tuple_type  */
                                                         {
        (yyval.pVarDeclList) = (yyvsp[-2].pVarDeclList); (yyvsp[-2].pVarDeclList)->push_back((yyvsp[0].pVarDecl));
        if ( !yyextra->g_CommentReaders.empty() ) {
            for ( auto & crd : yyextra->g_CommentReaders ) {
                for ( const auto & nl : *((yyvsp[0].pVarDecl)->pNameList) ) {
                    crd->afterTupleEntry(nl.name.c_str(), nl.at);
                }
            }
        }
    }
    break;

  case 720: /* variant_type: "name" ':' type_declaration  */
                                                   {
        auto na = new vector<VariableNameAndPosition>();
        na->push_back(VariableNameAndPosition(*(yyvsp[-2].s),"",tokAt(scanner,(yylsp[-2]))));
        (yyval.pVarDecl) = new VariableDeclaration(na,(yyvsp[0].pTypeDecl),nullptr);
        delete (yyvsp[-2].s);
    }
    break;

  case 721: /* variant_type: "name"  */
                   {
        auto na = new vector<VariableNameAndPosition>();
        na->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pVarDecl) = new VariableDeclaration(na,new TypeDecl(Type::tVoid,tokAt(scanner,(yylsp[0]))),nullptr);
        delete (yyvsp[0].s);
    }
    break;

  case 722: /* variant_type_list: variant_type  */
                                                         { (yyval.pVarDeclList) = new vector<VariableDeclaration*>(); (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 723: /* variant_type_list: variant_type_list c_or_s variant_type  */
                                                            { (yyval.pVarDeclList) = (yyvsp[-2].pVarDeclList); (yyvsp[-2].pVarDeclList)->push_back((yyvsp[0].pVarDecl)); }
    break;

  case 724: /* variant_alias_type_list: %empty  */
        {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 725: /* variant_alias_type_list: variant_type  */
                         {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
        (yyval.pVarDeclList)->push_back((yyvsp[0].pVarDecl));
    }
    break;

  case 726: /* variant_alias_type_list: variant_alias_type_list semis variant_type  */
                                                               {
        (yyval.pVarDeclList) = (yyvsp[-2].pVarDeclList); (yyvsp[-2].pVarDeclList)->push_back((yyvsp[0].pVarDecl));
        if ( !yyextra->g_CommentReaders.empty() ) {
            for ( auto & crd : yyextra->g_CommentReaders ) {
                for ( const auto & nl : *((yyvsp[0].pVarDecl)->pNameList) ) {
                    crd->afterVariantEntry(nl.name.c_str(), nl.at);
                }
            }
        }
    }
    break;

  case 727: /* copy_or_move: '='  */
                    { (yyval.b) = false; }
    break;

  case 728: /* copy_or_move: "<-"  */
                    { (yyval.b) = true; }
    break;

  case 729: /* variable_declaration_no_type: variable_name_with_pos_list  */
                                          {
        auto autoT = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[0])));
        autoT->ref = false;
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[0].pNameWithPosList),autoT,nullptr);
    }
    break;

  case 730: /* variable_declaration_no_type: variable_name_with_pos_list '&'  */
                                              {
        auto autoT = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-1])));
        autoT->ref = true;
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-1].pNameWithPosList),autoT,nullptr);
    }
    break;

  case 731: /* variable_declaration_no_type: variable_name_with_pos_list copy_or_move expr  */
                                                                       {
        auto typeDecl = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-2])));
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-2].pNameWithPosList),typeDecl,(yyvsp[0].pExpression));
        (yyval.pVarDecl)->init_via_move = (yyvsp[-1].b);
    }
    break;

  case 732: /* variable_declaration_type: variable_name_with_pos_list ':' type_declaration  */
                                                                          {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-2].pNameWithPosList),(yyvsp[0].pTypeDecl),nullptr);
    }
    break;

  case 733: /* variable_declaration_type: variable_name_with_pos_list ':' type_declaration copy_or_move expr  */
                                                                                                      {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-4].pNameWithPosList),(yyvsp[-2].pTypeDecl),(yyvsp[0].pExpression));
        (yyval.pVarDecl)->init_via_move = (yyvsp[-1].b);
    }
    break;

  case 734: /* variable_declaration: variable_declaration_type  */
                                        {
        (yyval.pVarDecl) = (yyvsp[0].pVarDecl);
    }
    break;

  case 735: /* variable_declaration: variable_declaration_no_type  */
                                           {
        (yyval.pVarDecl) = (yyvsp[0].pVarDecl);
    }
    break;

  case 736: /* copy_or_move_or_clone: '='  */
                    { (yyval.i) = CorM_COPY; }
    break;

  case 737: /* copy_or_move_or_clone: "<-"  */
                    { (yyval.i) = CorM_MOVE; }
    break;

  case 738: /* copy_or_move_or_clone: ":="  */
                    { (yyval.i) = CorM_CLONE; }
    break;

  case 739: /* optional_ref: %empty  */
            { (yyval.b) = false; }
    break;

  case 740: /* optional_ref: '&'  */
            { (yyval.b) = true; }
    break;

  case 741: /* let_variable_name_with_pos_list: "name"  */
                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[0].s);
    }
    break;

  case 742: /* let_variable_name_with_pos_list: "$i" '(' expr ')'  */
                                     {
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = pSL;
    }
    break;

  case 743: /* let_variable_name_with_pos_list: "name" "aka" "name"  */
                                         {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 744: /* let_variable_name_with_pos_list: let_variable_name_with_pos_list ',' "name"  */
                                                             {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = (yyvsp[-2].pNameWithPosList);
        delete (yyvsp[0].s);
    }
    break;

  case 745: /* let_variable_name_with_pos_list: let_variable_name_with_pos_list ',' "$i" '(' expr ')'  */
                                                                               {
        (yyvsp[-5].pNameWithPosList)->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = (yyvsp[-5].pNameWithPosList);
    }
    break;

  case 746: /* let_variable_name_with_pos_list: let_variable_name_with_pos_list ',' "name" "aka" "name"  */
                                                                                   {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-4].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = (yyvsp[-4].pNameWithPosList);
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 747: /* global_let_variable_name_with_pos_list: "name"  */
                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[0].s);
    }
    break;

  case 748: /* global_let_variable_name_with_pos_list: global_let_variable_name_with_pos_list ',' "name"  */
                                                                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = (yyvsp[-2].pNameWithPosList);
        delete (yyvsp[0].s);
    }
    break;

  case 749: /* variable_declaration_list: %empty  */
        {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 750: /* variable_declaration_list: variable_declaration_list SEMICOLON  */
                                                  {
        (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList);
    }
    break;

  case 751: /* variable_declaration_list: variable_declaration_list let_variable_declaration  */
                                                                       {
        (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList);
        (yyvsp[-1].pVarDeclList)->push_back((yyvsp[0].pVarDecl));
    }
    break;

  case 752: /* let_variable_declaration: let_variable_name_with_pos_list ':' type_declaration_no_options SEMICOLON  */
                                                                                                  {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-3].pNameWithPosList),(yyvsp[-1].pTypeDecl),nullptr);
        (yyval.pVarDecl)->atEnd = tokAt(scanner,(yylsp[-1]));
    }
    break;

  case 753: /* let_variable_declaration: let_variable_name_with_pos_list ':' type_declaration_no_options copy_or_move_or_clone expr SEMICOLON  */
                                                                                                                                        {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-5].pNameWithPosList),(yyvsp[-3].pTypeDecl),(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
        (yyval.pVarDecl)->atEnd = tokAt(scanner,(yylsp[-1]));
    }
    break;

  case 754: /* let_variable_declaration: let_variable_name_with_pos_list optional_ref copy_or_move_or_clone expr SEMICOLON  */
                                                                                                                {
        auto typeDecl = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-4])));
        typeDecl->ref = (yyvsp[-3].b);
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-4].pNameWithPosList),typeDecl,(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
        (yyval.pVarDecl)->atEnd = tokAt(scanner,(yylsp[-1]));
    }
    break;

  case 755: /* global_let_variable_declaration: global_let_variable_name_with_pos_list ':' type_declaration_no_options SEMICOLON  */
                                                                                                         {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-3].pNameWithPosList),(yyvsp[-1].pTypeDecl),nullptr);
    }
    break;

  case 756: /* global_let_variable_declaration: global_let_variable_name_with_pos_list ':' type_declaration_no_options copy_or_move_or_clone expr SEMICOLON  */
                                                                                                                                               {
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-5].pNameWithPosList),(yyvsp[-3].pTypeDecl),(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
    }
    break;

  case 757: /* global_let_variable_declaration: global_let_variable_name_with_pos_list optional_ref copy_or_move_or_clone expr SEMICOLON  */
                                                                                                                       {
        auto typeDecl = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-4])));
        typeDecl->ref = (yyvsp[-3].b);
        (yyval.pVarDecl) = new VariableDeclaration((yyvsp[-4].pNameWithPosList),typeDecl,(yyvsp[-1].pExpression));
        (yyval.pVarDecl)->init_via_move  = ((yyvsp[-2].i) & CorM_MOVE) !=0;
        (yyval.pVarDecl)->init_via_clone = ((yyvsp[-2].i) & CorM_CLONE) !=0;
    }
    break;

  case 758: /* optional_shared: %empty  */
                     { (yyval.b) = false; }
    break;

  case 759: /* optional_shared: "shared"  */
                     { (yyval.b) = true; }
    break;

  case 760: /* optional_public_or_private_variable: %empty  */
                     { (yyval.b) = yyextra->g_Program->thisModule->isPublic; }
    break;

  case 761: /* optional_public_or_private_variable: "private"  */
                     { (yyval.b) = false; }
    break;

  case 762: /* optional_public_or_private_variable: "public"  */
                     { (yyval.b) = true; }
    break;

  case 763: /* global_variable_declaration_list: %empty  */
        {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 764: /* global_variable_declaration_list: global_variable_declaration_list SEMICOLON  */
                                                         {
        (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList);
    }
    break;

  case 765: /* $@59: %empty  */
                                               {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeGlobalVariables(tak);
        }
    }
    break;

  case 766: /* global_variable_declaration_list: global_variable_declaration_list $@59 optional_field_annotation let_variable_declaration  */
                                                                      {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders )
                for ( auto & nl : *((yyvsp[0].pVarDecl)->pNameList) )
                    crd->afterGlobalVariable(nl.name.c_str(),tak);
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterGlobalVariables(tak);
        }
        (yyval.pVarDeclList) = (yyvsp[-3].pVarDeclList);
        (yyvsp[0].pVarDecl)->annotation = (yyvsp[-1].aaList);
        (yyvsp[-3].pVarDeclList)->push_back((yyvsp[0].pVarDecl));
    }
    break;

  case 767: /* global_let: kwd_let optional_shared optional_public_or_private_variable '{' global_variable_declaration_list '}'  */
                                                                                                                                       {
        ast_globalLetList(scanner,(yyvsp[-5].b),(yyvsp[-4].b),(yyvsp[-3].b),(yyvsp[-1].pVarDeclList));
    }
    break;

  case 768: /* $@60: %empty  */
                                                                                        {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeGlobalVariables(tak);
        }
    }
    break;

  case 769: /* global_let: kwd_let optional_shared optional_public_or_private_variable $@60 optional_field_annotation global_let_variable_declaration  */
                                                                           {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders )
                for ( auto & nl : *((yyvsp[0].pVarDecl)->pNameList) )
                    crd->afterGlobalVariable(nl.name.c_str(),tak);
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterGlobalVariables(tak);
        }
        ast_globalLet(scanner,(yyvsp[-5].b),(yyvsp[-4].b),(yyvsp[-3].b),(yyvsp[-1].aaList),(yyvsp[0].pVarDecl));
    }
    break;

  case 770: /* enum_expression: "name"  */
                   {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyval.pEnumPair) = new EnumPair((yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        delete (yyvsp[0].s);
    }
    break;

  case 771: /* enum_expression: "name" '=' expr  */
                                   {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        (yyval.pEnumPair) = new EnumPair((yyvsp[-2].s),(yyvsp[0].pExpression),tokAt(scanner,(yylsp[-2])));
        delete (yyvsp[-2].s);
    }
    break;

  case 774: /* enum_list: %empty  */
        {
        (yyval.pEnumList) = new Enumeration();
    }
    break;

  case 775: /* enum_list: enum_expression  */
                            {
        (yyval.pEnumList) = new Enumeration();
        if ( !(yyval.pEnumList)->add((yyvsp[0].pEnumPair)->name,(yyvsp[0].pEnumPair)->expr,(yyvsp[0].pEnumPair)->at) ) {
            das2_yyerror(scanner,"enumeration already declared " + (yyvsp[0].pEnumPair)->name, (yyvsp[0].pEnumPair)->at,
                CompilationError::already_declared_enumerator);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            for ( auto & crd : yyextra->g_CommentReaders ) {
                crd->afterEnumerationEntry((yyvsp[0].pEnumPair)->name.c_str(), (yyvsp[0].pEnumPair)->at);
            }
        }
        delete (yyvsp[0].pEnumPair);
    }
    break;

  case 776: /* enum_list: enum_list commas enum_expression  */
                                                 {
        if ( !(yyvsp[-2].pEnumList)->add((yyvsp[0].pEnumPair)->name,(yyvsp[0].pEnumPair)->expr,(yyvsp[0].pEnumPair)->at) ) {
            das2_yyerror(scanner,"enumeration already declared " + (yyvsp[0].pEnumPair)->name, (yyvsp[0].pEnumPair)->at,
                CompilationError::already_declared_enumerator);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            for ( auto & crd : yyextra->g_CommentReaders ) {
                crd->afterEnumerationEntry((yyvsp[0].pEnumPair)->name.c_str(), (yyvsp[0].pEnumPair)->at);
            }
        }
        delete (yyvsp[0].pEnumPair);
        (yyval.pEnumList) = (yyvsp[-2].pEnumList);
    }
    break;

  case 777: /* optional_public_or_private_alias: %empty  */
                     { (yyval.b) = yyextra->g_Program->thisModule->isPublic; }
    break;

  case 778: /* optional_public_or_private_alias: "private"  */
                     { (yyval.b) = false; }
    break;

  case 779: /* optional_public_or_private_alias: "public"  */
                     { (yyval.b) = true; }
    break;

  case 780: /* $@61: %empty  */
                                                         {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeAlias(pubename);
        }
    }
    break;

  case 781: /* single_alias: optional_public_or_private_alias "name" $@61 '=' type_declaration  */
                                  {
        das_checkName(scanner,*(yyvsp[-3].s),tokAt(scanner,(yylsp[-3])));
        (yyvsp[0].pTypeDecl)->isPrivateAlias = !(yyvsp[-4].b);
        if ( (yyvsp[0].pTypeDecl)->baseType == Type::alias ) {
            das2_yyerror(scanner,"alias cannot be defined in terms of another alias "+*(yyvsp[-3].s),tokAt(scanner,(yylsp[-3])),
                CompilationError::invalid_type_alias);
        }
        (yyvsp[0].pTypeDecl)->alias = *(yyvsp[-3].s);
        if ( !yyextra->g_Program->addAlias((yyvsp[0].pTypeDecl)) ) {
            das2_yyerror(scanner,"type alias is already defined "+*(yyvsp[-3].s),tokAt(scanner,(yylsp[-3])),
                CompilationError::already_declared_type_alias);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterAlias((yyvsp[-3].s)->c_str(),pubename);
        }
        delete (yyvsp[-3].s);
    }
    break;

  case 784: /* $@62: %empty  */
                                                                   {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeAlias(pubename);
        }
    }
    break;

  case 785: /* distinct_alias: optional_public_or_private_alias "name" "name" $@62 '=' type_declaration  */
                                  {
        if ( *(yyvsp[-4].s) != "distinct" ) {
            das2_yyerror(scanner,"expected 'distinct', got '"+*(yyvsp[-4].s)+"'",tokAt(scanner,(yylsp[-4])),
                CompilationError::invalid_distinct_type);
        } else {
            ast_distinctDeclaration(scanner,(yyvsp[-3].s),tokAt(scanner,(yylsp[-3])),!(yyvsp[-5].b),(yyvsp[0].pTypeDecl));
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterAlias((yyvsp[-3].s)->c_str(),pubename);
        }
        delete (yyvsp[-4].s);
        delete (yyvsp[-3].s);
    }
    break;

  case 786: /* optional_public_or_private_enum: %empty  */
                     { (yyval.b) = yyextra->g_Program->thisModule->isPublic; }
    break;

  case 787: /* optional_public_or_private_enum: "private"  */
                     { (yyval.b) = false; }
    break;

  case 788: /* optional_public_or_private_enum: "public"  */
                     { (yyval.b) = true; }
    break;

  case 789: /* enum_name: "name"  */
                   {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeEnumeration(pubename);
        }
        (yyval.pEnum) = ast_addEmptyEnum(scanner, (yyvsp[0].s), tokAt(scanner,(yylsp[0])));
    }
    break;

  case 790: /* optional_enum_basic_type_declaration: %empty  */
        {
        (yyval.type) = Type::tInt;
    }
    break;

  case 791: /* optional_enum_basic_type_declaration: ':' enum_basic_type_declaration  */
                                              {
        (yyval.type) = (yyvsp[0].type);
    }
    break;

  case 798: /* $@63: %empty  */
                                                                     {
        yyextra->push_nesteds(DAS_EMIT_COMMA);
    }
    break;

  case 799: /* $@64: %empty  */
                                                                                                                                {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[-3]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeEnumerationEntries(tak);
        }
    }
    break;

  case 800: /* $@65: %empty  */
                                    {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[-1]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterEnumerationEntries(tak);
        }
        yyextra->pop_nesteds();
    }
    break;

  case 801: /* enum_declaration: optional_annotation_list_with_emit_semis "enum" $@63 optional_public_or_private_enum enum_name optional_enum_basic_type_declaration optional_emit_commas '{' $@64 enum_list optional_commas $@65 '}'  */
          {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto pubename = tokAt(scanner,(yylsp[-3]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterEnumeration((yyvsp[-8].pEnum)->name.c_str(),pubename);
        }
        ast_enumDeclaration(scanner,(yyvsp[-12].faList),tokAt(scanner,(yylsp[-12])),(yyvsp[-9].b),(yyvsp[-8].pEnum),(yyvsp[-3].pEnumList),(yyvsp[-7].type));
    }
    break;

  case 802: /* optional_structure_parent: %empty  */
                                        { (yyval.s) = nullptr; }
    break;

  case 803: /* optional_structure_parent: ':' name_in_namespace  */
                                        { (yyval.s) = (yyvsp[0].s); }
    break;

  case 804: /* optional_sealed: %empty  */
                        { (yyval.b) = false; }
    break;

  case 805: /* optional_sealed: "sealed"  */
                        { (yyval.b) = true; }
    break;

  case 806: /* structure_name: optional_sealed "name" optional_structure_parent  */
                                                                           {
        (yyval.pStructure) = ast_structureName(scanner,(yyvsp[-2].b),(yyvsp[-1].s),tokAt(scanner,(yylsp[-1])),(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
    }
    break;

  case 807: /* class_or_struct: "class"  */
                    { (yyval.i) = CorS_Class; }
    break;

  case 808: /* class_or_struct: "struct"  */
                    { (yyval.i) = CorS_Struct; }
    break;

  case 809: /* class_or_struct: "class" "template"  */
                                  { (yyval.i) = CorS_ClassTemplate; }
    break;

  case 810: /* class_or_struct: "struct" "template"  */
                                  { (yyval.i) = CorS_StructTemplate; }
    break;

  case 811: /* optional_public_or_private_structure: %empty  */
                     { (yyval.b) = yyextra->g_Program->thisModule->isPublic; }
    break;

  case 812: /* optional_public_or_private_structure: "private"  */
                     { (yyval.b) = false; }
    break;

  case 813: /* optional_public_or_private_structure: "public"  */
                     { (yyval.b) = true; }
    break;

  case 814: /* optional_struct_variable_declaration_list: ';'  */
            {
        (yyval.pVarDeclList) = new vector<VariableDeclaration*>();
    }
    break;

  case 815: /* optional_struct_variable_declaration_list: '{' struct_variable_declaration_list '}'  */
                                                       {
        (yyval.pVarDeclList) = (yyvsp[-1].pVarDeclList);
    }
    break;

  case 816: /* $@66: %empty  */
                                                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 817: /* $@67: %empty  */
                                                                         {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto tak = tokAt(scanner,(yylsp[-1]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeStructure(tak);
        }
    }
    break;

  case 818: /* $@68: %empty  */
                                             {
        if ( (yyvsp[-1].pStructure) ) {
            (yyvsp[-1].pStructure)->isClass = (yyvsp[-4].i)==CorS_Class || (yyvsp[-4].i)==CorS_ClassTemplate;
            (yyvsp[-1].pStructure)->isTemplate = (yyvsp[-4].i)==CorS_ClassTemplate || (yyvsp[-4].i)==CorS_StructTemplate;
            (yyvsp[-1].pStructure)->privateStructure = !(yyvsp[-3].b);
        }
    }
    break;

  case 819: /* structure_declaration: optional_annotation_list_with_emit_semis $@66 class_or_struct optional_public_or_private_structure $@67 structure_name optional_emit_semis $@68 optional_struct_variable_declaration_list  */
                                                      {
        yyextra->pop_nesteds();
        if ( (yyvsp[-3].pStructure) ) {
            ast_structureDeclaration ( scanner, (yyvsp[-8].faList), tokAt(scanner,(yylsp[-6])), (yyvsp[-3].pStructure), tokAt(scanner,(yylsp[-3])), (yyvsp[0].pVarDeclList) );
            if ( !yyextra->g_CommentReaders.empty() ) {
                auto tak = tokAt(scanner,(yylsp[-6]));
                for ( auto & crd : yyextra->g_CommentReaders ) crd->afterStructure((yyvsp[-3].pStructure),tak);
            }
        } else {
            deleteVariableDeclarationList((yyvsp[0].pVarDeclList));
        }
    }
    break;

  case 820: /* variable_name_with_pos_list: "name"  */
                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[0].s);
    }
    break;

  case 821: /* variable_name_with_pos_list: "$i" '(' expr ')'  */
                                     {
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = pSL;
    }
    break;

  case 822: /* variable_name_with_pos_list: "name" "aka" "name"  */
                                         {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<VariableNameAndPosition>();
        pSL->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = pSL;
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 823: /* variable_name_with_pos_list: variable_name_with_pos_list ',' "name"  */
                                                         {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[0].s),"",tokAt(scanner,(yylsp[0]))));
        (yyval.pNameWithPosList) = (yyvsp[-2].pNameWithPosList);
        delete (yyvsp[0].s);
    }
    break;

  case 824: /* variable_name_with_pos_list: variable_name_with_pos_list ',' "$i" '(' expr ')'  */
                                                                           {
        (yyvsp[-5].pNameWithPosList)->push_back(VariableNameAndPosition("``MACRO``TAG``","",tokAt(scanner,(yylsp[-1])),(yyvsp[-1].pExpression)));
        (yyval.pNameWithPosList) = (yyvsp[-5].pNameWithPosList);
    }
    break;

  case 825: /* variable_name_with_pos_list: variable_name_with_pos_list ',' "name" "aka" "name"  */
                                                                               {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-4].pNameWithPosList)->push_back(VariableNameAndPosition(*(yyvsp[-2].s),*(yyvsp[0].s),tokAt(scanner,(yylsp[-2]))));
        (yyval.pNameWithPosList) = (yyvsp[-4].pNameWithPosList);
        delete (yyvsp[-2].s);
        delete (yyvsp[0].s);
    }
    break;

  case 826: /* basic_type_declaration: "bool"  */
                        { (yyval.type) = Type::tBool; }
    break;

  case 827: /* basic_type_declaration: "string"  */
                        { (yyval.type) = Type::tString; }
    break;

  case 828: /* basic_type_declaration: "int"  */
                        { (yyval.type) = Type::tInt; }
    break;

  case 829: /* basic_type_declaration: "int8"  */
                        { (yyval.type) = Type::tInt8; }
    break;

  case 830: /* basic_type_declaration: "int16"  */
                        { (yyval.type) = Type::tInt16; }
    break;

  case 831: /* basic_type_declaration: "int64"  */
                        { (yyval.type) = Type::tInt64; }
    break;

  case 832: /* basic_type_declaration: "int2"  */
                        { (yyval.type) = Type::tInt2; }
    break;

  case 833: /* basic_type_declaration: "int3"  */
                        { (yyval.type) = Type::tInt3; }
    break;

  case 834: /* basic_type_declaration: "int4"  */
                        { (yyval.type) = Type::tInt4; }
    break;

  case 835: /* basic_type_declaration: "uint"  */
                        { (yyval.type) = Type::tUInt; }
    break;

  case 836: /* basic_type_declaration: "uint8"  */
                        { (yyval.type) = Type::tUInt8; }
    break;

  case 837: /* basic_type_declaration: "uint16"  */
                        { (yyval.type) = Type::tUInt16; }
    break;

  case 838: /* basic_type_declaration: "uint64"  */
                        { (yyval.type) = Type::tUInt64; }
    break;

  case 839: /* basic_type_declaration: "uint2"  */
                        { (yyval.type) = Type::tUInt2; }
    break;

  case 840: /* basic_type_declaration: "uint3"  */
                        { (yyval.type) = Type::tUInt3; }
    break;

  case 841: /* basic_type_declaration: "uint4"  */
                        { (yyval.type) = Type::tUInt4; }
    break;

  case 842: /* basic_type_declaration: "float"  */
                        { (yyval.type) = Type::tFloat; }
    break;

  case 843: /* basic_type_declaration: "float2"  */
                        { (yyval.type) = Type::tFloat2; }
    break;

  case 844: /* basic_type_declaration: "float3"  */
                        { (yyval.type) = Type::tFloat3; }
    break;

  case 845: /* basic_type_declaration: "float4"  */
                        { (yyval.type) = Type::tFloat4; }
    break;

  case 846: /* basic_type_declaration: "float16"  */
                        { (yyval.type) = Type::tFloat16; }
    break;

  case 847: /* basic_type_declaration: "half2"  */
                        { (yyval.type) = Type::tHalf2; }
    break;

  case 848: /* basic_type_declaration: "half3"  */
                        { (yyval.type) = Type::tHalf3; }
    break;

  case 849: /* basic_type_declaration: "half4"  */
                        { (yyval.type) = Type::tHalf4; }
    break;

  case 850: /* basic_type_declaration: "half8"  */
                        { (yyval.type) = Type::tHalf8; }
    break;

  case 851: /* basic_type_declaration: "short2"  */
                        { (yyval.type) = Type::tShort2; }
    break;

  case 852: /* basic_type_declaration: "short3"  */
                        { (yyval.type) = Type::tShort3; }
    break;

  case 853: /* basic_type_declaration: "short4"  */
                        { (yyval.type) = Type::tShort4; }
    break;

  case 854: /* basic_type_declaration: "short8"  */
                        { (yyval.type) = Type::tShort8; }
    break;

  case 855: /* basic_type_declaration: "ushort2"  */
                        { (yyval.type) = Type::tUShort2; }
    break;

  case 856: /* basic_type_declaration: "ushort3"  */
                        { (yyval.type) = Type::tUShort3; }
    break;

  case 857: /* basic_type_declaration: "ushort4"  */
                        { (yyval.type) = Type::tUShort4; }
    break;

  case 858: /* basic_type_declaration: "ushort8"  */
                        { (yyval.type) = Type::tUShort8; }
    break;

  case 859: /* basic_type_declaration: "byte2"  */
                        { (yyval.type) = Type::tByte2; }
    break;

  case 860: /* basic_type_declaration: "byte3"  */
                        { (yyval.type) = Type::tByte3; }
    break;

  case 861: /* basic_type_declaration: "byte4"  */
                        { (yyval.type) = Type::tByte4; }
    break;

  case 862: /* basic_type_declaration: "byte8"  */
                        { (yyval.type) = Type::tByte8; }
    break;

  case 863: /* basic_type_declaration: "byte16"  */
                        { (yyval.type) = Type::tByte16; }
    break;

  case 864: /* basic_type_declaration: "ubyte2"  */
                        { (yyval.type) = Type::tUByte2; }
    break;

  case 865: /* basic_type_declaration: "ubyte3"  */
                        { (yyval.type) = Type::tUByte3; }
    break;

  case 866: /* basic_type_declaration: "ubyte4"  */
                        { (yyval.type) = Type::tUByte4; }
    break;

  case 867: /* basic_type_declaration: "ubyte8"  */
                        { (yyval.type) = Type::tUByte8; }
    break;

  case 868: /* basic_type_declaration: "ubyte16"  */
                        { (yyval.type) = Type::tUByte16; }
    break;

  case 869: /* basic_type_declaration: "void"  */
                        { (yyval.type) = Type::tVoid; }
    break;

  case 870: /* basic_type_declaration: "range"  */
                        { (yyval.type) = Type::tRange; }
    break;

  case 871: /* basic_type_declaration: "urange"  */
                        { (yyval.type) = Type::tURange; }
    break;

  case 872: /* basic_type_declaration: "range64"  */
                        { (yyval.type) = Type::tRange64; }
    break;

  case 873: /* basic_type_declaration: "urange64"  */
                        { (yyval.type) = Type::tURange64; }
    break;

  case 874: /* basic_type_declaration: "double"  */
                        { (yyval.type) = Type::tDouble; }
    break;

  case 875: /* basic_type_declaration: "bitfield"  */
                        { (yyval.type) = Type::tBitfield; }
    break;

  case 876: /* enum_basic_type_declaration: "int"  */
                        { (yyval.type) = Type::tInt; }
    break;

  case 877: /* enum_basic_type_declaration: "int8"  */
                        { (yyval.type) = Type::tInt8; }
    break;

  case 878: /* enum_basic_type_declaration: "int16"  */
                        { (yyval.type) = Type::tInt16; }
    break;

  case 879: /* enum_basic_type_declaration: "uint"  */
                        { (yyval.type) = Type::tUInt; }
    break;

  case 880: /* enum_basic_type_declaration: "uint8"  */
                        { (yyval.type) = Type::tUInt8; }
    break;

  case 881: /* enum_basic_type_declaration: "uint16"  */
                        { (yyval.type) = Type::tUInt16; }
    break;

  case 882: /* enum_basic_type_declaration: "int64"  */
                        { (yyval.type) = Type::tInt64; }
    break;

  case 883: /* enum_basic_type_declaration: "uint64"  */
                        { (yyval.type) = Type::tUInt64; }
    break;

  case 884: /* structure_type_declaration: name_in_namespace  */
                                 {
        (yyval.pTypeDecl) = yyextra->g_Program->makeTypeDeclaration(tokAt(scanner,(yylsp[0])),*(yyvsp[0].s));
        if ( !(yyval.pTypeDecl) ) {
            (yyval.pTypeDecl) = new TypeDecl(Type::tVoid, tokAt(scanner,(yyloc)));
            (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
        }
        delete (yyvsp[0].s);
    }
    break;

  case 885: /* auto_type_declaration: "auto"  */
                       {
        (yyval.pTypeDecl) = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
    }
    break;

  case 886: /* auto_type_declaration: "auto" '(' "name" ')'  */
                                            {
        das_checkName(scanner,*(yyvsp[-1].s),tokAt(scanner,(yylsp[-1])));
        (yyval.pTypeDecl) = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-3]));
        (yyval.pTypeDecl)->alias = *(yyvsp[-1].s);
        delete (yyvsp[-1].s);
    }
    break;

  case 887: /* auto_type_declaration: "$t" '(' expr ')'  */
                                          {
        (yyval.pTypeDecl) = new TypeDecl(Type::alias, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->alias = "``MACRO``TAG``";
        (yyval.pTypeDecl)->isTag = true;
        (yyval.pTypeDecl)->firstType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->firstType->at = tokAt(scanner, (yylsp[-1]));
        (yyval.pTypeDecl)->firstType->typeMacroExpr.push_back((yyvsp[-1].pExpression));
    }
    break;

  case 888: /* bitfield_bits: "name"  */
                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        auto pSL = new vector<string>();
        pSL->push_back(*(yyvsp[0].s));
        (yyval.pNameList) = pSL;
        delete (yyvsp[0].s);
    }
    break;

  case 889: /* bitfield_bits: bitfield_bits ';' "name"  */
                                           {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameList)->push_back(*(yyvsp[0].s));
        (yyval.pNameList) = (yyvsp[-2].pNameList);
        delete (yyvsp[0].s);
    }
    break;

  case 890: /* bitfield_bits: bitfield_bits ',' "name"  */
                                           {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameList)->push_back(*(yyvsp[0].s));
        (yyval.pNameList) = (yyvsp[-2].pNameList);
        delete (yyvsp[0].s);
    }
    break;

  case 891: /* bitfield_alias_bits: %empty  */
        {
        auto pSL = new vector<tuple<string,Expression *>>();
        (yyval.pNameExprList) = pSL;

    }
    break;

  case 892: /* bitfield_alias_bits: "name"  */
                   {
        (yyval.pNameExprList) = new vector<tuple<string,Expression *>>();
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyval.pNameExprList)->emplace_back(*(yyvsp[0].s),nullptr);
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfieldEntry((yyvsp[0].s)->c_str(),atvname);
        }
        delete (yyvsp[0].s);
    }
    break;

  case 893: /* bitfield_alias_bits: "name" '=' expr  */
                                   {
        (yyval.pNameExprList) = new vector<tuple<string,Expression *>>();
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        (yyval.pNameExprList)->emplace_back(*(yyvsp[-2].s),(yyvsp[0].pExpression));
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-2]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfieldEntry((yyvsp[-2].s)->c_str(),atvname);
        }
        delete (yyvsp[-2].s);
    }
    break;

  case 894: /* bitfield_alias_bits: bitfield_alias_bits commas "name"  */
                                                    {
        das_checkName(scanner,*(yyvsp[0].s),tokAt(scanner,(yylsp[0])));
        (yyvsp[-2].pNameExprList)->emplace_back(*(yyvsp[0].s),nullptr);
        (yyval.pNameExprList) = (yyvsp[-2].pNameExprList);
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[0]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfieldEntry((yyvsp[0].s)->c_str(),atvname);
        }
        delete (yyvsp[0].s);
    }
    break;

  case 895: /* bitfield_alias_bits: bitfield_alias_bits commas "name" '=' expr  */
                                                                    {
        das_checkName(scanner,*(yyvsp[-2].s),tokAt(scanner,(yylsp[-2])));
        (yyvsp[-4].pNameExprList)->emplace_back(*(yyvsp[-2].s),(yyvsp[0].pExpression));
        (yyval.pNameExprList) = (yyvsp[-4].pNameExprList);
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-2]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfieldEntry((yyvsp[-2].s)->c_str(),atvname);
        }
        delete (yyvsp[-2].s);
    }
    break;

  case 896: /* bitfield_basic_type_declaration: %empty  */
                             { (yyval.type) = Type::tBitfield; }
    break;

  case 897: /* bitfield_basic_type_declaration: ':' "uint8"  */
                             { (yyval.type) = Type::tBitfield8; }
    break;

  case 898: /* bitfield_basic_type_declaration: ':' "uint16"  */
                             { (yyval.type) = Type::tBitfield16; }
    break;

  case 899: /* bitfield_basic_type_declaration: ':' "uint"  */
                             { (yyval.type) = Type::tBitfield; }
    break;

  case 900: /* bitfield_basic_type_declaration: ':' "uint64"  */
                             { (yyval.type) = Type::tBitfield64; }
    break;

  case 901: /* bitfield_type_declaration: "bitfield" bitfield_basic_type_declaration '<' '>'  */
                                                                          {
            (yyval.pTypeDecl) = new TypeDecl((yyvsp[-2].type), tokAt(scanner,(yyloc)));
            (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-2]));
    }
    break;

  case 902: /* $@69: %empty  */
                                                                     { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 903: /* $@70: %empty  */
                                                                                                                                                                { yyextra->das_arrow_depth --; }
    break;

  case 904: /* bitfield_type_declaration: "bitfield" bitfield_basic_type_declaration '<' $@69 bitfield_bits '>' $@70  */
                                                                                                                                                                                                 {
            (yyval.pTypeDecl) = new TypeDecl((yyvsp[-5].type), tokAt(scanner,(yyloc)));
            (yyval.pTypeDecl)->argNames = *(yyvsp[-2].pNameList);
            auto maxBits = (yyval.pTypeDecl)->maxBitfieldBits();
            if ( (yyval.pTypeDecl)->argNames.size()>maxBits ) {
                das_yyerror(scanner,"only " + to_string(maxBits) + " different bits are allowed in a bitfield",tokAt(scanner,(yylsp[-5])),
                    CompilationError::exceeds_bitfield);
            }
            (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
            delete (yyvsp[-2].pNameList);
    }
    break;

  case 907: /* table_type_pair: type_declaration  */
                                      {
        (yyval.aTypePair).firstType = (yyvsp[0].pTypeDecl);
        (yyval.aTypePair).secondType = new TypeDecl(Type::tVoid, tokAt(scanner,(yyloc)));
        (yyval.aTypePair).secondType->at = (yyval.aTypePair).firstType->at;
    }
    break;

  case 908: /* table_type_pair: type_declaration c_or_s type_declaration  */
                                                                             {
        (yyval.aTypePair).firstType = (yyvsp[-2].pTypeDecl);
        (yyval.aTypePair).secondType = (yyvsp[0].pTypeDecl);
    }
    break;

  case 909: /* dim_list: '[' expr ']'  */
                             {
        (yyval.pTypeDecl) = appendDimExpr(nullptr, (yyvsp[-1].pExpression), tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 910: /* dim_list: '[' ']'  */
                {
        (yyval.pTypeDecl) = appendDimExpr(nullptr, nullptr, tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 911: /* dim_list: dim_list '[' expr ']'  */
                                            {
        (yyval.pTypeDecl) = appendDimExpr((yyvsp[-3].pTypeDecl), (yyvsp[-1].pExpression), tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 912: /* dim_list: dim_list '[' ']'  */
                              {
        (yyval.pTypeDecl) = appendDimExpr((yyvsp[-2].pTypeDecl), nullptr, tokAt(scanner,(yylsp[-1])));
    }
    break;

  case 913: /* type_declaration_no_options: type_declaration_no_options_no_dim  */
                                                     {
        (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl);
    }
    break;

  case 914: /* type_declaration_no_options: type_declaration_no_options_no_dim dim_list  */
                                                                       {
        if ( (yyvsp[-1].pTypeDecl)->baseType==Type::typeDecl ) {
            das2_yyerror(scanner,"type declaration can`t be used as array base type",tokAt(scanner,(yylsp[-1])),
                CompilationError::invalid_array_type);
        } else if ( (yyvsp[-1].pTypeDecl)->baseType==Type::typeMacro ) {
            das2_yyerror(scanner,"macro can`t be used as array base type",tokAt(scanner,(yylsp[-1])),
                CompilationError::invalid_array_type);
        }
        (yyval.pTypeDecl) = attachDimChain((yyvsp[0].pTypeDecl), (yyvsp[-1].pTypeDecl));
    }
    break;

  case 915: /* optional_expr_list_in_braces: %empty  */
            { (yyval.pExpression) = nullptr; }
    break;

  case 916: /* optional_expr_list_in_braces: '(' expr_list optional_comma ')'  */
                                                { (yyval.pExpression) = (yyvsp[-2].pExpression); }
    break;

  case 917: /* type_declaration_no_options_no_dim: basic_type_declaration  */
                                                            { (yyval.pTypeDecl) = new TypeDecl((yyvsp[0].type), tokAt(scanner,(yyloc))); (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0])); }
    break;

  case 918: /* type_declaration_no_options_no_dim: auto_type_declaration  */
                                                            { (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl); }
    break;

  case 919: /* type_declaration_no_options_no_dim: bitfield_type_declaration  */
                                                            { (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl); }
    break;

  case 920: /* type_declaration_no_options_no_dim: structure_type_declaration  */
                                                            { (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl); }
    break;

  case 921: /* $@71: %empty  */
                     { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 922: /* $@72: %empty  */
                                                                                                                         { yyextra->das_arrow_depth --; }
    break;

  case 923: /* type_declaration_no_options_no_dim: "type" '<' $@71 type_declaration '>' $@72  */
                                                                                                                                                          {
        (yyvsp[-2].pTypeDecl)->autoToAlias = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 924: /* type_declaration_no_options_no_dim: "typedecl" '(' expr ')'  */
                                               {
        (yyval.pTypeDecl) = new TypeDecl(Type::typeDecl, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-3]),(yylsp[-1]));
        (yyval.pTypeDecl)->typeMacroExpr.push_back((yyvsp[-1].pExpression));
    }
    break;

  case 925: /* type_declaration_no_options_no_dim: name_in_namespace '(' optional_expr_list ')'  */
                                                                      {
        (yyval.pTypeDecl) = new TypeDecl(Type::typeMacro, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-3]), (yylsp[-1]));
        (yyval.pTypeDecl)->typeMacroExpr = sequenceToList((yyvsp[-1].pExpression));
        (yyval.pTypeDecl)->typeMacroExpr.insert((yyval.pTypeDecl)->typeMacroExpr.begin(), new ExprConstString(tokAt(scanner,(yylsp[-3])), *(yyvsp[-3].s)));
        delete (yyvsp[-3].s);
    }
    break;

  case 926: /* type_declaration_no_options_no_dim: '$' name_in_namespace optional_expr_list_in_braces  */
                                                                            {
        (yyval.pTypeDecl) = new TypeDecl(Type::typeMacro, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-1]), (yylsp[0]));
        (yyval.pTypeDecl)->typeMacroExpr = sequenceToList((yyvsp[0].pExpression));
        (yyval.pTypeDecl)->typeMacroExpr.insert((yyval.pTypeDecl)->typeMacroExpr.begin(), new ExprConstString(tokAt(scanner,(yylsp[-1])), *(yyvsp[-1].s)));
        delete (yyvsp[-1].s);
    }
    break;

  case 927: /* $@73: %empty  */
                                    { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 928: /* $@74: %empty  */
                                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 929: /* type_declaration_no_options_no_dim: name_in_namespace '<' $@73 type_declaration_no_options_list '>' $@74 optional_expr_list_in_braces  */
                                                                                                                                                                                                                              {
        (yyval.pTypeDecl) = new TypeDecl(Type::typeMacro, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-6]), (yylsp[0]));
        (yyval.pTypeDecl)->typeMacroExpr = typesAndSequenceToList((yyvsp[-3].pTypeDeclList),(yyvsp[0].pExpression));
        (yyval.pTypeDecl)->typeMacroExpr.insert((yyval.pTypeDecl)->typeMacroExpr.begin(), new ExprConstString(tokAt(scanner,(yylsp[-6])), *(yyvsp[-6].s)));
        delete (yyvsp[-6].s);
    }
    break;

  case 930: /* $@75: %empty  */
                                        { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 931: /* $@76: %empty  */
                                                                                                                                                         { yyextra->das_arrow_depth --; }
    break;

  case 932: /* type_declaration_no_options_no_dim: '$' name_in_namespace '<' $@75 type_declaration_no_options_list '>' $@76 optional_expr_list_in_braces  */
                                                                                                                                                                                                                                  {
        (yyval.pTypeDecl) = new TypeDecl(Type::typeMacro, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-6]), (yylsp[0]));
        (yyval.pTypeDecl)->typeMacroExpr = typesAndSequenceToList((yyvsp[-3].pTypeDeclList),(yyvsp[0].pExpression));
        (yyval.pTypeDecl)->typeMacroExpr.insert((yyval.pTypeDecl)->typeMacroExpr.begin(), new ExprConstString(tokAt(scanner,(yylsp[-6])), *(yyvsp[-6].s)));
        delete (yyvsp[-6].s);
    }
    break;

  case 933: /* type_declaration_no_options_no_dim: type_declaration_no_options '-' '[' ']'  */
                                                          {
        (yyvsp[-3].pTypeDecl)->removeDim = true;
        (yyval.pTypeDecl) = (yyvsp[-3].pTypeDecl);
    }
    break;

  case 934: /* type_declaration_no_options_no_dim: type_declaration_no_options "explicit"  */
                                                           {
        (yyvsp[-1].pTypeDecl)->isExplicit = true;
        (yyval.pTypeDecl) = (yyvsp[-1].pTypeDecl);
    }
    break;

  case 935: /* type_declaration_no_options_no_dim: type_declaration_no_options "const"  */
                                                        {
        (yyvsp[-1].pTypeDecl)->constant = true;
        (yyvsp[-1].pTypeDecl)->removeConstant = false;
        (yyval.pTypeDecl) = (yyvsp[-1].pTypeDecl);
    }
    break;

  case 936: /* type_declaration_no_options_no_dim: type_declaration_no_options '-' "const"  */
                                                            {
        (yyvsp[-2].pTypeDecl)->constant = false;
        (yyvsp[-2].pTypeDecl)->removeConstant = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 937: /* type_declaration_no_options_no_dim: type_declaration_no_options '&'  */
                                                  {
        (yyvsp[-1].pTypeDecl)->ref = true;
        (yyvsp[-1].pTypeDecl)->removeRef = false;
        (yyval.pTypeDecl) = (yyvsp[-1].pTypeDecl);
    }
    break;

  case 938: /* type_declaration_no_options_no_dim: type_declaration_no_options '-' '&'  */
                                                      {
        (yyvsp[-2].pTypeDecl)->ref = false;
        (yyvsp[-2].pTypeDecl)->removeRef = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 939: /* type_declaration_no_options_no_dim: type_declaration_no_options '#'  */
                                                  {
        (yyval.pTypeDecl) = (yyvsp[-1].pTypeDecl);
        (yyval.pTypeDecl)->temporary = true;
    }
    break;

  case 940: /* type_declaration_no_options_no_dim: type_declaration_no_options "implicit"  */
                                                           {
        (yyval.pTypeDecl) = (yyvsp[-1].pTypeDecl);
        (yyval.pTypeDecl)->implicit = true;
    }
    break;

  case 941: /* type_declaration_no_options_no_dim: type_declaration_no_options '-' '#'  */
                                                      {
        (yyvsp[-2].pTypeDecl)->temporary = false;
        (yyvsp[-2].pTypeDecl)->removeTemporary = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 942: /* type_declaration_no_options_no_dim: type_declaration_no_options "==" "const"  */
                                                               {
        (yyvsp[-2].pTypeDecl)->explicitConst = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 943: /* type_declaration_no_options_no_dim: type_declaration_no_options "==" '&'  */
                                                         {
        (yyvsp[-2].pTypeDecl)->explicitRef = true;
        (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 944: /* type_declaration_no_options_no_dim: type_declaration_no_options '?'  */
                                                  {
        if ( !das_check_pointer_nesting(scanner,(yyvsp[-1].pTypeDecl),1,tokAt(scanner,(yyloc))) ) YYABORT;
        (yyval.pTypeDecl) = new TypeDecl(Type::tPointer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-1]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-1].pTypeDecl);
    }
    break;

  case 945: /* $@77: %empty  */
                               { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 946: /* $@78: %empty  */
                                                                                                                                   { yyextra->das_arrow_depth --; }
    break;

  case 947: /* type_declaration_no_options_no_dim: "smart_ptr" '<' $@77 type_declaration '>' $@78  */
                                                                                                                                                                    {
        (yyval.pTypeDecl) = new TypeDecl(Type::tPointer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->smartPtr = true;
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 948: /* type_declaration_no_options_no_dim: type_declaration_no_options "??"  */
                                                 {
        if ( !das_check_pointer_nesting(scanner,(yyvsp[-1].pTypeDecl),2,tokAt(scanner,(yyloc))) ) YYABORT;
        (yyval.pTypeDecl) = new TypeDecl(Type::tPointer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-1]));
        (yyval.pTypeDecl)->firstType = new TypeDecl(Type::tPointer, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->firstType->at = tokAt(scanner,(yylsp[-1]));
        (yyval.pTypeDecl)->firstType->firstType = (yyvsp[-1].pTypeDecl);
    }
    break;

  case 949: /* $@79: %empty  */
                           { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 950: /* $@80: %empty  */
                                                                                                                               { yyextra->das_arrow_depth --; }
    break;

  case 951: /* type_declaration_no_options_no_dim: "array" '<' $@79 type_declaration '>' $@80  */
                                                                                                                                                                {
        (yyval.pTypeDecl) = new TypeDecl(Type::tArray, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 952: /* $@81: %empty  */
                           { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 953: /* $@82: %empty  */
                                                                                                                         { yyextra->das_arrow_depth --; }
    break;

  case 954: /* type_declaration_no_options_no_dim: "table" '<' $@81 table_type_pair '>' $@82  */
                                                                                                                                                          {
        (yyval.pTypeDecl) = new TypeDecl(Type::tTable, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].aTypePair).firstType;
        (yyval.pTypeDecl)->secondType = (yyvsp[-2].aTypePair).secondType;
    }
    break;

  case 955: /* $@83: %empty  */
                               { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 956: /* $@84: %empty  */
                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 957: /* type_declaration_no_options_no_dim: "iterator" '<' $@83 type_declaration '>' $@84  */
                                                                                                                                                                      {
        (yyval.pTypeDecl) = new TypeDecl(Type::tIterator, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 958: /* type_declaration_no_options_no_dim: "block"  */
                        {
        (yyval.pTypeDecl) = new TypeDecl(Type::tBlock, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
        (yyval.pTypeDecl)->firstType = new TypeDecl(Type::tVoid, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->firstType->at = (yyval.pTypeDecl)->at;
    }
    break;

  case 959: /* $@85: %empty  */
                             { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 960: /* $@86: %empty  */
                                                                                                                                  { yyextra->das_arrow_depth --; }
    break;

  case 961: /* type_declaration_no_options_no_dim: "block" '<' $@85 type_declaration '>' $@86  */
                                                                                                                                                                   {
        (yyval.pTypeDecl) = new TypeDecl(Type::tBlock, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 962: /* $@87: %empty  */
                             { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 963: /* $@88: %empty  */
                                                                                                                                                                           { yyextra->das_arrow_depth --; }
    break;

  case 964: /* type_declaration_no_options_no_dim: "block" '<' $@87 optional_function_argument_list optional_function_type '>' $@88  */
                                                                                                                                                                                                            {
        (yyval.pTypeDecl) = new TypeDecl(Type::tBlock, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-6]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
        if ( (yyvsp[-3].pVarDeclList) ) {
            varDeclToTypeDecl(scanner, (yyval.pTypeDecl), (yyvsp[-3].pVarDeclList));
            deleteVariableDeclarationList((yyvsp[-3].pVarDeclList));
        }
    }
    break;

  case 965: /* type_declaration_no_options_no_dim: "function"  */
                           {
        (yyval.pTypeDecl) = new TypeDecl(Type::tFunction, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
        (yyval.pTypeDecl)->firstType = new TypeDecl(Type::tVoid, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->firstType->at = (yyval.pTypeDecl)->at;
    }
    break;

  case 966: /* $@89: %empty  */
                               { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 967: /* $@90: %empty  */
                                                                                                                                    { yyextra->das_arrow_depth --; }
    break;

  case 968: /* type_declaration_no_options_no_dim: "function" '<' $@89 type_declaration '>' $@90  */
                                                                                                                                                                     {
        (yyval.pTypeDecl) = new TypeDecl(Type::tFunction, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 969: /* $@91: %empty  */
                               { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 970: /* $@92: %empty  */
                                                                                                                                                                             { yyextra->das_arrow_depth --; }
    break;

  case 971: /* type_declaration_no_options_no_dim: "function" '<' $@91 optional_function_argument_list optional_function_type '>' $@92  */
                                                                                                                                                                                                              {
        (yyval.pTypeDecl) = new TypeDecl(Type::tFunction, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-6]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
        if ( (yyvsp[-3].pVarDeclList) ) {
            varDeclToTypeDecl(scanner, (yyval.pTypeDecl), (yyvsp[-3].pVarDeclList));
            deleteVariableDeclarationList((yyvsp[-3].pVarDeclList));
        }
    }
    break;

  case 972: /* type_declaration_no_options_no_dim: "lambda"  */
                         {
        (yyval.pTypeDecl) = new TypeDecl(Type::tLambda, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[0]));
        (yyval.pTypeDecl)->firstType = new TypeDecl(Type::tVoid, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->firstType->at = (yyval.pTypeDecl)->at;
    }
    break;

  case 973: /* $@93: %empty  */
                             { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 974: /* $@94: %empty  */
                                                                                                                                  { yyextra->das_arrow_depth --; }
    break;

  case 975: /* type_declaration_no_options_no_dim: "lambda" '<' $@93 type_declaration '>' $@94  */
                                                                                                                                                                   {
        (yyval.pTypeDecl) = new TypeDecl(Type::tLambda, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
    }
    break;

  case 976: /* $@95: %empty  */
                             { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 977: /* $@96: %empty  */
                                                                                                                                                                           { yyextra->das_arrow_depth --; }
    break;

  case 978: /* type_declaration_no_options_no_dim: "lambda" '<' $@95 optional_function_argument_list optional_function_type '>' $@96  */
                                                                                                                                                                                                            {
        (yyval.pTypeDecl) = new TypeDecl(Type::tLambda, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-6]));
        (yyval.pTypeDecl)->firstType = (yyvsp[-2].pTypeDecl);
        if ( (yyvsp[-3].pVarDeclList) ) {
            varDeclToTypeDecl(scanner, (yyval.pTypeDecl), (yyvsp[-3].pVarDeclList));
            deleteVariableDeclarationList((yyvsp[-3].pVarDeclList));
        }
    }
    break;

  case 979: /* $@97: %empty  */
                            { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 980: /* $@98: %empty  */
                                                                                                                           { yyextra->das_arrow_depth --; }
    break;

  case 981: /* type_declaration_no_options_no_dim: "tuple" '<' $@97 tuple_type_list '>' $@98  */
                                                                                                                                                            {
        (yyval.pTypeDecl) = new TypeDecl(Type::tTuple, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        varDeclToTypeDecl(scanner, (yyval.pTypeDecl), (yyvsp[-2].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-2].pVarDeclList));
    }
    break;

  case 982: /* $@99: %empty  */
                              { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 983: /* $@100: %empty  */
                                                                                                                               { yyextra->das_arrow_depth --; }
    break;

  case 984: /* type_declaration_no_options_no_dim: "variant" '<' $@99 variant_type_list '>' $@100  */
                                                                                                                                                                {
        (yyval.pTypeDecl) = new TypeDecl(Type::tVariant, tokAt(scanner,(yyloc)));
        (yyval.pTypeDecl)->at = tokAt(scanner,(yylsp[-5]));
        varDeclToTypeDecl(scanner, (yyval.pTypeDecl), (yyvsp[-2].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-2].pVarDeclList));
    }
    break;

  case 985: /* type_declaration: type_declaration_no_options  */
                                        {
        (yyval.pTypeDecl) = (yyvsp[0].pTypeDecl);
    }
    break;

  case 986: /* type_declaration: type_declaration '|' type_declaration_no_options  */
                                                                     {
        if ( (yyvsp[-2].pTypeDecl)->baseType==Type::option ) {
            (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
            (yyval.pTypeDecl)->argTypes.push_back((yyvsp[0].pTypeDecl));
        } else {
            (yyval.pTypeDecl) = new TypeDecl(Type::option, tokAt(scanner,(yyloc)));
            (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-2]),(yylsp[0]));
            (yyval.pTypeDecl)->argTypes.push_back((yyvsp[-2].pTypeDecl));
            (yyval.pTypeDecl)->argTypes.push_back((yyvsp[0].pTypeDecl));
        }
    }
    break;

  case 987: /* type_declaration: type_declaration '|' '#'  */
                                             {
        if ( (yyvsp[-2].pTypeDecl)->baseType==Type::option ) {
            (yyval.pTypeDecl) = (yyvsp[-2].pTypeDecl);
            (yyval.pTypeDecl)->argTypes.push_back(new TypeDecl(*(yyvsp[-2].pTypeDecl)->argTypes.back()));
            (yyvsp[-2].pTypeDecl)->argTypes.back()->temporary ^= true;
        } else {
            (yyval.pTypeDecl) = new TypeDecl(Type::option, tokAt(scanner,(yyloc)));
            (yyval.pTypeDecl)->at = tokRangeAt(scanner,(yylsp[-2]),(yylsp[0]));
            (yyval.pTypeDecl)->argTypes.push_back((yyvsp[-2].pTypeDecl));
            (yyval.pTypeDecl)->argTypes.push_back(new TypeDecl(*(yyvsp[-2].pTypeDecl)));
            (yyval.pTypeDecl)->argTypes.back()->temporary ^= true;
        }
    }
    break;

  case 988: /* $@101: %empty  */
                   {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 989: /* $@102: %empty  */
                                                                             {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-1]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeTuple(atvname);
        }
    }
    break;

  case 990: /* $@103: %empty  */
          {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-3]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeTupleEntries(atvname);
        }
    }
    break;

  case 991: /* $@104: %empty  */
                                                 {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-6]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterTupleEntries(atvname);
        }
        yyextra->pop_nesteds();
    }
    break;

  case 992: /* tuple_alias_declaration: "tuple" $@101 optional_public_or_private_alias "name" optional_emit_semis $@102 '{' $@103 tuple_alias_type_list optional_semis $@104 '}'  */
          {
        auto vtype = new TypeDecl(Type::tTuple, tokAt(scanner,(yyloc)));
        vtype->alias = *(yyvsp[-8].s);
        vtype->at = tokAt(scanner,(yylsp[-8]));
        vtype->isPrivateAlias = !(yyvsp[-9].b);
        varDeclToTypeDecl(scanner, vtype, (yyvsp[-3].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-3].pVarDeclList));
        if ( !yyextra->g_Program->addAlias(vtype) ) {
            das2_yyerror(scanner,"type alias is already defined "+*(yyvsp[-8].s),tokAt(scanner,(yylsp[-8])),
                CompilationError::already_declared_type_alias);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-8]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterTuple((yyvsp[-8].s)->c_str(),atvname);
        }
        delete (yyvsp[-8].s);
    }
    break;

  case 993: /* $@105: %empty  */
                     {
        yyextra->push_nesteds(DAS_EMIT_SEMICOLON);
    }
    break;

  case 994: /* $@106: %empty  */
                                                                             {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-1]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeVariant(atvname);
        }
    }
    break;

  case 995: /* $@107: %empty  */
          {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-3]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeVariantEntries(atvname);
        }

    }
    break;

  case 996: /* $@108: %empty  */
                                                   {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-6]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterVariantEntries(atvname);
        }
        yyextra->pop_nesteds();
    }
    break;

  case 997: /* variant_alias_declaration: "variant" $@105 optional_public_or_private_alias "name" optional_emit_semis $@106 '{' $@107 variant_alias_type_list optional_semis $@108 '}'  */
          {
        auto vtype = new TypeDecl(Type::tVariant, tokAt(scanner,(yyloc)));
        vtype->alias = *(yyvsp[-8].s);
        vtype->at = tokAt(scanner,(yylsp[-8]));
        vtype->isPrivateAlias = !(yyvsp[-9].b);
        varDeclToTypeDecl(scanner, vtype, (yyvsp[-3].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-3].pVarDeclList));
        if ( !yyextra->g_Program->addAlias(vtype) ) {
            das2_yyerror(scanner,"type alias is already defined "+*(yyvsp[-8].s),tokAt(scanner,(yylsp[-8])),
                CompilationError::already_declared_type_alias);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-8]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterVariant((yyvsp[-8].s)->c_str(),atvname);
        }
        delete (yyvsp[-8].s);
    }
    break;

  case 998: /* $@109: %empty  */
                      {
        yyextra->push_nesteds(DAS_EMIT_COMMA);
    }
    break;

  case 999: /* $@110: %empty  */
                                                                                                                         {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-2]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeBitfield(atvname);
        }
    }
    break;

  case 1000: /* $@111: %empty  */
          {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-4]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->beforeBitfieldEntries(atvname);
        }
    }
    break;

  case 1001: /* $@112: %empty  */
                                                {
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-7]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfieldEntries(atvname);
        }
        yyextra->pop_nesteds();
    }
    break;

  case 1002: /* bitfield_alias_declaration: "bitfield" $@109 optional_public_or_private_alias "name" bitfield_basic_type_declaration optional_emit_commas $@110 '{' $@111 bitfield_alias_bits optional_commas $@112 '}'  */
          {
        auto btype = new TypeDecl((yyvsp[-8].type), tokAt(scanner,(yyloc)));
        btype->alias = *(yyvsp[-9].s);
        btype->at = tokAt(scanner,(yylsp[-9]));
        btype->isPrivateAlias = !(yyvsp[-10].b);
        for ( auto & p : *(yyvsp[-3].pNameExprList) ) {
            if ( !get<1>(p) ) {
                btype->argNames.push_back(get<0>(p));
            }
        }
        auto maxBits = btype->maxBitfieldBits();
        if ( btype->argNames.size()>maxBits ) {
            das_yyerror(scanner,"only " + to_string(maxBits) + " different bits are allowed in a bitfield",tokAt(scanner,(yylsp[-9])),
                CompilationError::exceeds_bitfield);
        }
        for ( auto & p : *(yyvsp[-3].pNameExprList) ) {
            if ( get<1>(p) ) {
                ast_globalBitfieldConst ( scanner, btype, (yyvsp[-10].b), get<0>(p), get<1>(p) );
            }
        }
        if ( !yyextra->g_Program->addAlias(btype) ) {
            das2_yyerror(scanner,"type alias is already defined "+*(yyvsp[-9].s),tokAt(scanner,(yylsp[-9])),
                CompilationError::already_declared_type_alias);
        }
        if ( !yyextra->g_CommentReaders.empty() ) {
            auto atvname = tokAt(scanner,(yylsp[-9]));
            for ( auto & crd : yyextra->g_CommentReaders ) crd->afterBitfield((yyvsp[-9].s)->c_str(),atvname);
        }
        delete (yyvsp[-9].s);
        delete (yyvsp[-3].pNameExprList);
    }
    break;

  case 1003: /* make_decl: make_struct_decl  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1004: /* make_decl: make_dim_decl  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1005: /* make_decl: make_table_decl  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1006: /* make_decl: make_table_call  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1007: /* make_decl: array_comprehension  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1008: /* make_decl: table_comprehension  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1009: /* make_decl: make_tuple_call  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1010: /* make_decl_no_bracket: make_struct_decl  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1011: /* make_decl_no_bracket: make_dim_decl  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1012: /* make_decl_no_bracket: make_tuple_call  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1013: /* make_decl_no_bracket: table_comprehension  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1014: /* make_decl_no_bracket: make_table_call  */
                                 { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1015: /* make_struct_fields: "name" copy_or_move expr  */
                                               {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-2])),*(yyvsp[-2].s),(yyvsp[0].pExpression),(yyvsp[-1].b),false);
        delete (yyvsp[-2].s);
        auto msd = new MakeStruct();
        msd->push_back(mfd);
        (yyval.pMakeStruct) = msd;
    }
    break;

  case 1016: /* make_struct_fields: "name" ":=" expr  */
                                      {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-2])),*(yyvsp[-2].s),(yyvsp[0].pExpression),false,true);
        delete (yyvsp[-2].s);
        auto msd = new MakeStruct();
        msd->push_back(mfd);
        (yyval.pMakeStruct) = msd;
    }
    break;

  case 1017: /* make_struct_fields: make_struct_fields ',' "name" copy_or_move expr  */
                                                                           {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-2])),*(yyvsp[-2].s),(yyvsp[0].pExpression),(yyvsp[-1].b),false);
        delete (yyvsp[-2].s);
        ((MakeStruct *)(yyvsp[-4].pMakeStruct))->push_back(mfd);
        (yyval.pMakeStruct) = (yyvsp[-4].pMakeStruct);
    }
    break;

  case 1018: /* make_struct_fields: make_struct_fields ',' "name" ":=" expr  */
                                                                  {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-2])),*(yyvsp[-2].s),(yyvsp[0].pExpression),false,true);
        delete (yyvsp[-2].s);
        ((MakeStruct *)(yyvsp[-4].pMakeStruct))->push_back(mfd);
        (yyval.pMakeStruct) = (yyvsp[-4].pMakeStruct);
    }
    break;

  case 1019: /* make_struct_fields: "$f" '(' expr ')' copy_or_move expr  */
                                                                   {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-3])),"``MACRO``TAG``FIELD``",(yyvsp[0].pExpression),(yyvsp[-1].b),false);
        mfd->tag = (yyvsp[-3].pExpression);
        auto msd = new MakeStruct();
        msd->push_back(mfd);
        (yyval.pMakeStruct) = msd;
    }
    break;

  case 1020: /* make_struct_fields: "$f" '(' expr ')' ":=" expr  */
                                                          {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-3])),"``MACRO``TAG``FIELD``",(yyvsp[0].pExpression),false,true);
        mfd->tag = (yyvsp[-3].pExpression);
        auto msd = new MakeStruct();
        msd->push_back(mfd);
        (yyval.pMakeStruct) = msd;
    }
    break;

  case 1021: /* make_struct_fields: make_struct_fields ',' "$f" '(' expr ')' copy_or_move expr  */
                                                                                               {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-3])),"``MACRO``TAG``FIELD``",(yyvsp[0].pExpression),(yyvsp[-1].b),false);
        mfd->tag = (yyvsp[-3].pExpression);
        ((MakeStruct *)(yyvsp[-7].pMakeStruct))->push_back(mfd);
        (yyval.pMakeStruct) = (yyvsp[-7].pMakeStruct);
    }
    break;

  case 1022: /* make_struct_fields: make_struct_fields ',' "$f" '(' expr ')' ":=" expr  */
                                                                                      {
        auto mfd = new MakeFieldDecl(tokAt(scanner,(yylsp[-3])),"``MACRO``TAG``FIELD``",(yyvsp[0].pExpression),false,true);
        mfd->tag = (yyvsp[-3].pExpression);
        ((MakeStruct *)(yyvsp[-7].pMakeStruct))->push_back(mfd);
        (yyval.pMakeStruct) = (yyvsp[-7].pMakeStruct);
    }
    break;

  case 1023: /* make_variant_dim: %empty  */
       {
        (yyval.pExpression) = ast_makeStructToMakeVariant(nullptr, LineInfo());
    }
    break;

  case 1024: /* make_variant_dim: make_struct_fields  */
                              {
        (yyval.pExpression) = ast_makeStructToMakeVariant((yyvsp[0].pMakeStruct), tokAt(scanner,(yylsp[0])));
    }
    break;

  case 1025: /* make_struct_single: make_struct_fields optional_comma  */
                                               {
        auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
        msd->structs.push_back(MakeStructPtr((yyvsp[-1].pMakeStruct)));
        (yyval.pExpression) = msd;
    }
    break;

  case 1026: /* make_struct_dim_list: '(' make_struct_fields ')'  */
                                        {
        auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
        msd->structs.push_back(MakeStructPtr((yyvsp[-1].pMakeStruct)));
        (yyval.pExpression) = msd;
    }
    break;

  case 1027: /* make_struct_dim_list: make_struct_dim_list ',' '(' make_struct_fields ')'  */
                                                                     {
        ((ExprMakeStruct *) (yyvsp[-4].pExpression))->structs.push_back(MakeStructPtr((yyvsp[-1].pMakeStruct)));
        (yyval.pExpression) = (yyvsp[-4].pExpression);
    }
    break;

  case 1028: /* make_struct_dim_decl: make_struct_fields  */
                                {
        auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
        msd->structs.push_back(MakeStructPtr((yyvsp[0].pMakeStruct)));
        (yyval.pExpression) = msd;
    }
    break;

  case 1029: /* make_struct_dim_decl: make_struct_dim_list optional_comma  */
                                                 {
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1030: /* optional_make_struct_dim_decl: make_struct_dim_decl  */
                                  { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1031: /* optional_make_struct_dim_decl: %empty  */
        {   (yyval.pExpression) = new ExprMakeStruct(); }
    break;

  case 1032: /* use_initializer: %empty  */
                            { (yyval.b) = true; }
    break;

  case 1033: /* use_initializer: "uninitialized"  */
                            { (yyval.b) = false; }
    break;

  case 1034: /* $@113: %empty  */
                             { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1035: /* $@114: %empty  */
                                                                                                                                       { yyextra->das_arrow_depth --; }
    break;

  case 1036: /* make_struct_decl: "struct" '<' $@113 type_declaration_no_options '>' $@114 '(' use_initializer optional_make_struct_dim_decl ')'  */
                                                                                                                                                                                                                                          {
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-6].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceStruct = true;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1037: /* $@115: %empty  */
                            { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1038: /* $@116: %empty  */
                                                                                                                                      { yyextra->das_arrow_depth --; }
    break;

  case 1039: /* make_struct_decl: "class" '<' $@115 type_declaration_no_options '>' $@116 '(' use_initializer optional_make_struct_dim_decl ')'  */
                                                                                                                                                                                                                                         {
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-6].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceClass = true;
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1040: /* $@117: %empty  */
                               { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1041: /* $@118: %empty  */
                                                                                                                                { yyextra->das_arrow_depth --; }
    break;

  case 1042: /* make_struct_decl: "variant" '<' $@117 variant_type_list '>' $@118 '(' use_initializer make_variant_dim ')'  */
                                                                                                                                                                                                                      {
        auto mkt = new TypeDecl(Type::tVariant, tokAt(scanner,(yylsp[-9])));
        varDeclToTypeDecl(scanner, mkt, (yyvsp[-6].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-6].pVarDeclList));
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = mkt;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceVariant = true;
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1043: /* $@119: %empty  */
                                        { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1044: /* $@120: %empty  */
                                                                                                                                                  { yyextra->das_arrow_depth --; }
    break;

  case 1045: /* make_struct_decl: "variant" "type" '<' $@119 type_declaration_no_options '>' $@120 '(' use_initializer make_variant_dim ')'  */
                                                                                                                                                                                                                                        {
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-6].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceVariant = true;
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1046: /* $@121: %empty  */
                              { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1047: /* $@122: %empty  */
                                                                                                                                        { yyextra->das_arrow_depth --; }
    break;

  case 1048: /* make_struct_decl: "default" '<' $@121 type_declaration_no_options '>' $@122 use_initializer  */
                                                                                                                                                                                               {
        auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
        msd->makeType = (yyvsp[-3].pTypeDecl);
        msd->useInitializer = (yyvsp[0].b);
        msd->alwaysUseInitializer = true;
        (yyval.pExpression) = msd;
    }
    break;

  case 1049: /* make_tuple_call: "tuple" '(' expr_list optional_comma ')'  */
                                                                    {
        auto mkt = new ExprMakeTuple(tokAt(scanner,(yyloc)));
        mkt->values = sequenceToList((yyvsp[-2].pExpression));
        mkt->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        (yyval.pExpression) = mkt;
    }
    break;

  case 1050: /* $@123: %empty  */
                             { yyextra->das_force_oxford_comma=true; if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1051: /* $@124: %empty  */
                                                                                                                                                                  { yyextra->das_arrow_depth --; }
    break;

  case 1052: /* make_tuple_call: "tuple" '<' $@123 tuple_type_list '>' $@124 '(' use_initializer optional_make_struct_dim_decl ')'  */
                                                                                                                                                                                                                                                                     {
        auto mkt = new TypeDecl(Type::tTuple, tokAt(scanner,(yylsp[-9])));
        varDeclToTypeDecl(scanner, mkt, (yyvsp[-6].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-6].pVarDeclList));
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = mkt;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceTuple = true;
        (yyval.pExpression) = (yyvsp[-1].pExpression);
    }
    break;

  case 1053: /* make_dim_decl: '[' optional_expr_list ']'  */
                                                  {
        if ( (yyvsp[-1].pExpression) ) {
            auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
            mka->values = sequenceToList((yyvsp[-1].pExpression));
            mka->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
            mka->gen2 = true;
            auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
            tam->arguments.push_back(mka);
            (yyval.pExpression) = tam;
        } else {
            auto mks = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            mks->makeType = new TypeDecl(Type::tArray, mks->at);
            mks->makeType->firstType = new TypeDecl(Type::autoinfer, mks->at);
            mks->useInitializer = true;
            mks->alwaysUseInitializer = true;
            (yyval.pExpression) = mks;
        }
    }
    break;

  case 1054: /* $@125: %empty  */
                                       { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1055: /* $@126: %empty  */
                                                                                                                                                 { yyextra->das_arrow_depth --; }
    break;

  case 1056: /* make_dim_decl: "array" "struct" '<' $@125 type_declaration_no_options '>' $@126 '(' use_initializer optional_make_struct_dim_decl ')'  */
                                                                                                                                                                                                                                                    {
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = (yyvsp[-6].pTypeDecl);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceStruct = true;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
        tam->arguments.push_back((yyvsp[-1].pExpression));
        (yyval.pExpression) = tam;
    }
    break;

  case 1057: /* $@127: %empty  */
                                       { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1058: /* $@128: %empty  */
                                                                                                                                      { yyextra->das_arrow_depth --; }
    break;

  case 1059: /* make_dim_decl: "array" "tuple" '<' $@127 tuple_type_list '>' $@128 '(' use_initializer optional_make_struct_dim_decl ')'  */
                                                                                                                                                                                                                                         {
        auto mkt = new TypeDecl(Type::tTuple, tokAt(scanner,(yylsp[-10])));
        varDeclToTypeDecl(scanner, mkt, (yyvsp[-6].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-6].pVarDeclList));
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = mkt;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = (yyvsp[-2].b);
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceTuple = true;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
        tam->arguments.push_back((yyvsp[-1].pExpression));
        (yyval.pExpression) = tam;
    }
    break;

  case 1060: /* $@129: %empty  */
                                         { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1061: /* $@130: %empty  */
                                                                                                                                          { yyextra->das_arrow_depth --; }
    break;

  case 1062: /* make_dim_decl: "array" "variant" '<' $@129 variant_type_list '>' $@130 '(' make_variant_dim ')'  */
                                                                                                                                                                                                          {
        auto mkt = new TypeDecl(Type::tVariant, tokAt(scanner,(yylsp[-9])));
        varDeclToTypeDecl(scanner, mkt, (yyvsp[-5].pVarDeclList), true);
        deleteVariableDeclarationList((yyvsp[-5].pVarDeclList));
        (yyvsp[-1].pExpression)->at = tokAt(scanner,(yyloc));
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->makeType = mkt;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->useInitializer = true;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->forceVariant = true;
        ((ExprMakeStruct *)(yyvsp[-1].pExpression))->alwaysUseInitializer = true;
        auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
        tam->arguments.push_back((yyvsp[-1].pExpression));
        (yyval.pExpression) = tam;
    }
    break;

  case 1063: /* make_dim_decl: "array" '(' expr_list optional_comma ')'  */
                                                                   {
        auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
        mka->values = sequenceToList((yyvsp[-2].pExpression));
        mka->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        mka->gen2 = true;
        auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
        tam->arguments.push_back(mka);
        (yyval.pExpression) = tam;
    }
    break;

  case 1064: /* $@131: %empty  */
                           { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1065: /* $@132: %empty  */
                                                                                                                                     { yyextra->das_arrow_depth --; }
    break;

  case 1066: /* make_dim_decl: "array" '<' $@131 type_declaration_no_options '>' $@132 '(' optional_expr_list ')'  */
                                                                                                                                                                                                            {
        if ( (yyvsp[-1].pExpression) ) {
            auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
            mka->values = sequenceToList((yyvsp[-1].pExpression));
            mka->makeType = (yyvsp[-5].pTypeDecl);
            mka->gen2 = true;
            auto tam = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_array_move");
            tam->arguments.push_back(mka);
            (yyval.pExpression) = tam;
        } else {
            auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            msd->makeType = new TypeDecl(Type::tArray, msd->at);
            msd->makeType->firstType = (yyvsp[-5].pTypeDecl);
            msd->useInitializer = true;
            msd->alwaysUseInitializer = true;
            (yyval.pExpression) = msd;
        }
    }
    break;

  case 1067: /* make_dim_decl: "fixed_array" '(' expr_list optional_comma ')'  */
                                                                         {
        auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
        mka->values = sequenceToList((yyvsp[-2].pExpression));
        mka->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        mka->gen2 = true;
        (yyval.pExpression) = mka;
    }
    break;

  case 1068: /* $@133: %empty  */
                                 { if ( !das_type_arrow_enter(scanner,tokAt(scanner,(yyloc))) ) YYABORT; }
    break;

  case 1069: /* $@134: %empty  */
                                                                                                                                           { yyextra->das_arrow_depth --; }
    break;

  case 1070: /* make_dim_decl: "fixed_array" '<' $@133 type_declaration_no_options '>' $@134 '(' expr_list optional_comma ')'  */
                                                                                                                                                                                                                        {
        auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
        mka->values = sequenceToList((yyvsp[-2].pExpression));
        mka->makeType = (yyvsp[-6].pTypeDecl);
        mka->gen2 = true;
        (yyval.pExpression) = mka;
    }
    break;

  case 1071: /* expr_map_tuple_list: expr  */
                      {
        (yyval.pExpression) = (yyvsp[0].pExpression);
    }
    break;

  case 1072: /* expr_map_tuple_list: expr_map_tuple_list ',' expr  */
                                                      {
            (yyval.pExpression) = new ExprSequence(tokAt(scanner,(yyloc)),(yyvsp[-2].pExpression),(yyvsp[0].pExpression));
    }
    break;

  case 1073: /* push_table_nesting: %empty  */
                    {
        yyextra->das_nested_parentheses ++;
    }
    break;

  case 1074: /* make_table_decl: '{' push_table_nesting optional_emit_semis optional_expr_map_tuple_list '}'  */
                                                                                                     {
        yyextra->das_nested_parentheses --;
        if ( (yyvsp[-1].pExpression) ) {
            auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
            mka->values = sequenceToList((yyvsp[-1].pExpression));
            mka->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
            auto ttm = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_table_move");
            ttm->arguments.push_back(mka);
            (yyval.pExpression) = ttm;
        } else {
            auto mks = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            mks->makeType = new TypeDecl(Type::tTable, tokAt(scanner,(yyloc)));
            mks->makeType->firstType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[-4])));
            mks->makeType->secondType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yylsp[0])));
            mks->useInitializer = true;
            mks->alwaysUseInitializer = true;
            (yyval.pExpression) = mks;
        }
    }
    break;

  case 1075: /* make_table_call: "table" '(' expr_map_tuple_list optional_comma ')'  */
                                                                             {
        auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
        mka->values = sequenceToList((yyvsp[-2].pExpression));
        mka->makeType = new TypeDecl(Type::autoinfer, tokAt(scanner,(yyloc)));
        auto ttm = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_table_move");
        ttm->arguments.push_back(mka);
        (yyval.pExpression) = ttm;
    }
    break;

  case 1076: /* make_table_call: "table" '<' type_declaration_no_options '>' '(' optional_expr_map_tuple_list ')'  */
                                                                                                                 {
        if ( (yyvsp[-1].pExpression) ) {
            auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
            mka->values = sequenceToList((yyvsp[-1].pExpression));
            mka->makeType = (yyvsp[-4].pTypeDecl);
            auto ttm = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_table_move");
            ttm->arguments.push_back(mka);
            (yyval.pExpression) = ttm;
        } else {
            auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            msd->makeType = new TypeDecl(Type::tTable, msd->at);
            msd->makeType->firstType = (yyvsp[-4].pTypeDecl);
            msd->makeType->secondType = new TypeDecl(Type::tVoid, tokAt(scanner,(yylsp[-6])));
            msd->useInitializer = true;
            msd->alwaysUseInitializer = true;
            (yyval.pExpression) = msd;
        }
    }
    break;

  case 1077: /* make_table_call: "table" '<' type_declaration_no_options c_or_s type_declaration_no_options '>' '(' optional_expr_map_tuple_list ')'  */
                                                                                                                                                             {
        if ( (yyvsp[-1].pExpression) ) {
            auto mka = new ExprMakeArray(tokAt(scanner,(yyloc)));
            mka->values = sequenceToList((yyvsp[-1].pExpression));
            mka->makeType = new TypeDecl(Type::tTuple, tokAt(scanner,(yyloc)));
            mka->makeType->argTypes.push_back((yyvsp[-6].pTypeDecl));
            mka->makeType->argTypes.push_back((yyvsp[-4].pTypeDecl));
            auto ttm = yyextra->g_Program->makeCall(tokAt(scanner,(yyloc)),"to_table_move");
            ttm->arguments.push_back(mka);
            (yyval.pExpression) = ttm;
        } else {
            auto msd = new ExprMakeStruct(tokAt(scanner,(yyloc)));
            msd->makeType = new TypeDecl(Type::tTable, msd->at);
            msd->makeType->firstType = (yyvsp[-6].pTypeDecl);
            msd->makeType->secondType = (yyvsp[-4].pTypeDecl);
            msd->useInitializer = true;
            msd->alwaysUseInitializer = true;
            (yyval.pExpression) = msd;
        }
    }
    break;

  case 1078: /* array_comprehension_where: %empty  */
                                    { (yyval.pExpression) = nullptr; }
    break;

  case 1079: /* array_comprehension_where: ';' "where" expr  */
                                    { (yyval.pExpression) = (yyvsp[0].pExpression); }
    break;

  case 1080: /* optional_comma: %empty  */
                { (yyval.b) = false; }
    break;

  case 1081: /* optional_comma: ','  */
                { (yyval.b) = true; }
    break;

  case 1082: /* table_comprehension: '[' "for" '(' for_variable_name_with_pos_list "in" expr_list ')' ';' expr array_comprehension_where ']'  */
                                                                                                                                                                   {
        (yyval.pExpression) = ast_arrayComprehension(scanner,tokAt(scanner,(yyloc)),tokRangeAt(scanner,(yylsp[-9]),(yylsp[-4])),(yyvsp[-7].pNameWithPosList),(yyvsp[-5].pExpression),(yyvsp[-2].pExpression),(yyvsp[-1].pExpression),tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),false,false);
    }
    break;

  case 1083: /* table_comprehension: '[' "iterator" "for" '(' for_variable_name_with_pos_list "in" expr_list ')' ';' expr array_comprehension_where ']'  */
                                                                                                                                                                                {
        (yyval.pExpression) = ast_arrayComprehension(scanner,tokAt(scanner,(yyloc)),tokRangeAt(scanner,(yylsp[-9]),(yylsp[-4])),(yyvsp[-7].pNameWithPosList),(yyvsp[-5].pExpression),(yyvsp[-2].pExpression),(yyvsp[-1].pExpression),tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),true,false);
    }
    break;

  case 1084: /* array_comprehension: '{' push_table_nesting optional_emit_semis "for" '(' for_variable_name_with_pos_list "in" expr_list ')' ';' expr array_comprehension_where '}'  */
                                                                                                                                                                                                          {
        yyextra->das_nested_parentheses --;
        (yyval.pExpression) = ast_arrayComprehension(scanner,tokAt(scanner,(yyloc)),tokRangeAt(scanner,(yylsp[-9]),(yylsp[-4])),(yyvsp[-7].pNameWithPosList),(yyvsp[-5].pExpression),(yyvsp[-2].pExpression),(yyvsp[-1].pExpression),tokRangeAt(scanner,(yylsp[-2]),(yylsp[0])),false,true);
    }
    break;



      default: break;
    }
  /* User semantic actions sometimes alter yychar, and that requires
     that yytoken be updated with the new translation.  We take the
     approach of translating immediately before every use of yytoken.
     One alternative is translating here after every semantic action,
     but that translation would be missed if the semantic action invokes
     YYABORT, YYACCEPT, or YYERROR immediately after altering yychar or
     if it invokes YYBACKUP.  In the case of YYABORT or YYACCEPT, an
     incorrect destructor might then be invoked immediately.  In the
     case of YYERROR or YYBACKUP, subsequent parser actions might lead
     to an incorrect destructor call or verbose syntax error message
     before the lookahead is translated.  */
  YY_SYMBOL_PRINT ("-> $$ =", YY_CAST (yysymbol_kind_t, yyr1[yyn]), &yyval, &yyloc);

  YYPOPSTACK (yylen);
  yylen = 0;

  *++yyvsp = yyval;
  *++yylsp = yyloc;

  /* Now 'shift' the result of the reduction.  Determine what state
     that goes to, based on the state we popped back to and the rule
     number reduced by.  */
  {
    const int yylhs = yyr1[yyn] - YYNTOKENS;
    const int yyi = yypgoto[yylhs] + *yyssp;
    yystate = (0 <= yyi && yyi <= YYLAST && yycheck[yyi] == *yyssp
               ? yytable[yyi]
               : yydefgoto[yylhs]);
  }

  goto yynewstate;


/*--------------------------------------.
| yyerrlab -- here on detecting error.  |
`--------------------------------------*/
yyerrlab:
  /* Make sure we have latest lookahead translation.  See comments at
     user semantic actions for why this is necessary.  */
  yytoken = yychar == DAS2_YYEMPTY ? YYSYMBOL_YYEMPTY : YYTRANSLATE (yychar);
  /* If not already recovering from an error, report this error.  */
  if (!yyerrstatus)
    {
      ++yynerrs;
      {
        yypcontext_t yyctx
          = {yyssp, yytoken, &yylloc};
        char const *yymsgp = YY_("syntax error");
        int yysyntax_error_status;
        yysyntax_error_status = yysyntax_error (&yymsg_alloc, &yymsg, &yyctx);
        if (yysyntax_error_status == 0)
          yymsgp = yymsg;
        else if (yysyntax_error_status == -1)
          {
            if (yymsg != yymsgbuf)
              YYSTACK_FREE (yymsg);
            yymsg = YY_CAST (char *,
                             YYSTACK_ALLOC (YY_CAST (YYSIZE_T, yymsg_alloc)));
            if (yymsg)
              {
                yysyntax_error_status
                  = yysyntax_error (&yymsg_alloc, &yymsg, &yyctx);
                yymsgp = yymsg;
              }
            else
              {
                yymsg = yymsgbuf;
                yymsg_alloc = sizeof yymsgbuf;
                yysyntax_error_status = YYENOMEM;
              }
          }
        yyerror (&yylloc, scanner, yymsgp);
        if (yysyntax_error_status == YYENOMEM)
          YYNOMEM;
      }
    }

  yyerror_range[1] = yylloc;
  if (yyerrstatus == 3)
    {
      /* If just tried and failed to reuse lookahead token after an
         error, discard it.  */

      if (yychar <= DAS2_YYEOF)
        {
          /* Return failure if at end of input.  */
          if (yychar == DAS2_YYEOF)
            YYABORT;
        }
      else
        {
          yydestruct ("Error: discarding",
                      yytoken, &yylval, &yylloc, scanner);
          yychar = DAS2_YYEMPTY;
        }
    }

  /* Else will try to reuse lookahead token after shifting the error
     token.  */
  goto yyerrlab1;


/*---------------------------------------------------.
| yyerrorlab -- error raised explicitly by YYERROR.  |
`---------------------------------------------------*/
yyerrorlab:
  /* Pacify compilers when the user code never invokes YYERROR and the
     label yyerrorlab therefore never appears in user code.  */
  if (0)
    YYERROR;
  ++yynerrs;

  /* Do not reclaim the symbols of the rule whose action triggered
     this YYERROR.  */
  YYPOPSTACK (yylen);
  yylen = 0;
  YY_STACK_PRINT (yyss, yyssp);
  yystate = *yyssp;
  goto yyerrlab1;


/*-------------------------------------------------------------.
| yyerrlab1 -- common code for both syntax error and YYERROR.  |
`-------------------------------------------------------------*/
yyerrlab1:
  yyerrstatus = 3;      /* Each real token shifted decrements this.  */

  /* Pop stack until we find a state that shifts the error token.  */
  for (;;)
    {
      yyn = yypact[yystate];
      if (!yypact_value_is_default (yyn))
        {
          yyn += YYSYMBOL_YYerror;
          if (0 <= yyn && yyn <= YYLAST && yycheck[yyn] == YYSYMBOL_YYerror)
            {
              yyn = yytable[yyn];
              if (0 < yyn)
                break;
            }
        }

      /* Pop the current state because it cannot handle the error token.  */
      if (yyssp == yyss)
        YYABORT;

      yyerror_range[1] = *yylsp;
      yydestruct ("Error: popping",
                  YY_ACCESSING_SYMBOL (yystate), yyvsp, yylsp, scanner);
      YYPOPSTACK (1);
      yystate = *yyssp;
      YY_STACK_PRINT (yyss, yyssp);
    }

  YY_IGNORE_MAYBE_UNINITIALIZED_BEGIN
  *++yyvsp = yylval;
  YY_IGNORE_MAYBE_UNINITIALIZED_END

  yyerror_range[2] = yylloc;
  ++yylsp;
  YYLLOC_DEFAULT (*yylsp, yyerror_range, 2);

  /* Shift the error token.  */
  YY_SYMBOL_PRINT ("Shifting", YY_ACCESSING_SYMBOL (yyn), yyvsp, yylsp);

  yystate = yyn;
  goto yynewstate;


/*-------------------------------------.
| yyacceptlab -- YYACCEPT comes here.  |
`-------------------------------------*/
yyacceptlab:
  yyresult = 0;
  goto yyreturnlab;


/*-----------------------------------.
| yyabortlab -- YYABORT comes here.  |
`-----------------------------------*/
yyabortlab:
  yyresult = 1;
  goto yyreturnlab;


/*-----------------------------------------------------------.
| yyexhaustedlab -- YYNOMEM (memory exhaustion) comes here.  |
`-----------------------------------------------------------*/
yyexhaustedlab:
  yyerror (&yylloc, scanner, YY_("memory exhausted"));
  yyresult = 2;
  goto yyreturnlab;


/*----------------------------------------------------------.
| yyreturnlab -- parsing is finished, clean up and return.  |
`----------------------------------------------------------*/
yyreturnlab:
  if (yychar != DAS2_YYEMPTY)
    {
      /* Make sure we have latest lookahead translation.  See comments at
         user semantic actions for why this is necessary.  */
      yytoken = YYTRANSLATE (yychar);
      yydestruct ("Cleanup: discarding lookahead",
                  yytoken, &yylval, &yylloc, scanner);
    }
  /* Do not reclaim the symbols of the rule whose action triggered
     this YYABORT or YYACCEPT.  */
  YYPOPSTACK (yylen);
  YY_STACK_PRINT (yyss, yyssp);
  while (yyssp != yyss)
    {
      yydestruct ("Cleanup: popping",
                  YY_ACCESSING_SYMBOL (+*yyssp), yyvsp, yylsp, scanner);
      YYPOPSTACK (1);
    }
#ifndef yyoverflow
  if (yyss != yyssa)
    YYSTACK_FREE (yyss);
#endif
  if (yymsg != yymsgbuf)
    YYSTACK_FREE (yymsg);
  return yyresult;
}



void das2_yyfatalerror ( DAS2_YYLTYPE * lloc, yyscan_t scanner, const string & error, CompilationError cerr ) {
    yyextra->g_Program->error(error,"","",LineInfo(yyextra->g_FileAccessStack.back(),
        lloc->first_column,lloc->first_line,lloc->last_column,lloc->last_line),cerr);
}

// a keyword where the grammar wanted a name is the usual shape behind "unexpected <word>, expecting ... name":
// the word is bison's token text, so the note names it as the reserved word it is
static string das2_reservedWordNote ( const string & error ) {
    const char * prefix = "unexpected ";
    auto at = error.find(prefix);
    if ( at==string::npos ) return "";
    auto expecting = error.find("expecting", at);
    if ( expecting==string::npos ) return "";
    if ( error.find(" name", expecting)==string::npos ) return "";   // the expectation list wanted a name
    auto from = at + strlen(prefix);
    auto to = error.find(',', from);
    string tok = error.substr(from, to==string::npos ? string::npos : to-from);
    if ( tok.empty() || tok=="name" ) return "";   // "unexpected name" is an identifier out of place, not a keyword
    for ( char c : tok ) {   // "end of file", "$end", "'('", "integer constant" are not words; int2, float4, uint16 are
        if ( !((c>='a' && c<='z') || (c>='0' && c<='9') || c=='_') ) return "";
    }
    return " - '" + tok + "' is a reserved word and cannot be used as a name";
}

void das2_yyerror ( DAS2_YYLTYPE * lloc, yyscan_t scanner, const string & error ) {
    if ( !yyextra->das_suppress_errors ) {
        yyextra->g_Program->error(error + das2_reservedWordNote(error),"","",LineInfo(yyextra->g_FileAccessStack.back(),
            lloc->first_column,lloc->first_line,lloc->last_column,lloc->last_line),
                CompilationError::invalid_expression);
    }
}

LineInfo tokAt ( yyscan_t scanner, const struct DAS2_YYLTYPE & li ) {
    return LineInfo(yyextra->g_FileAccessStack.back(),
        li.first_column,li.first_line,
        li.last_column,li.last_line);
}

LineInfo tokRangeAt ( yyscan_t scanner, const struct DAS2_YYLTYPE & li, const struct DAS2_YYLTYPE & lie ) {
    return LineInfo(yyextra->g_FileAccessStack.back(),
        li.first_column,li.first_line,
        lie.last_column,lie.last_line);
}



