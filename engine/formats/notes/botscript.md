# botscript

botlib's script reader and precompiler (l_script.c, l_precomp.c), which
every bot file goes through: item and weapon weights, item and weapon
configs, chats and random strings. Scripts are C-like: `//` and `/* */`
comments, strings (adjacent ones joined), numbers, names and punctuation,
with `#include`, `#define` (with parameters), `#undef`, `#ifdef`, `#ifndef`,
`#if`, `#elif`, `#else` and `#endif`, and botlib's `$evalint(...)` and
`$evalfloat(...)`, which evaluate an expression to a number.

## TT_STRING

l_script.h token types.

## SCRIPT_PUNCTUATIONS

l_script.c default_punctuations, longest first.

## ScriptToken

One token. A number keeps both of l_script.c's values: `number` and the
truncated `whole` (a float's intvalue is `(unsigned long) floatvalue`), and
whether it was written as an integer. `line` is its source line and
`first` whether it starts that line (where a `#` begins a directive);
`spaced` whether white space comes before it (a `#define` name followed
directly by `(` takes parameters); `fresh` is false for tokens a macro
produced, which are never directives.

## script_escape

PS_ReadEscapeCharacter's escapes.

## lex_script

The tokens of one script (PS_ReadToken).

PS_ReadEscapeCharacter's hexadecimal escape (\x19).

Adjacent strings are one (across white space and lines).

Type suffixes (1.0f, 10L, 3u).

## script_includes

The files a script includes, so a loader can fetch them before the
precompiler runs (every `#include "name"`; botlib resolves them from the
botfiles folder).

## ScriptDefine

A `#define`: its body and, for a function-like one, its parameters.

## EvalValue

One value of PC_EvaluateTokens: both the integer and the float, and the
parentheses depth it sits at.

## operator_priority

l_precomp.c PC_OperatorPriority.

## c_divide

C integer division and remainder (truncating toward zero).

## evaluate_tokens

l_precomp.c PC_EvaluateTokens, ported as it is: values and operators in
order, each operator reduced once no deeper-nested or higher-priority one
follows, integers and floats computed side by side. `defines` answers
`defined(NAME)`.

The question mark drops its condition, every other operator
its second value.

## BotScript

The precompiler over a set of script files (source_t): `files` maps
each botfiles path (botlib prefixes the botfiles folder) to its text.

## BotScript.tokens

All tokens of `path` with directives run and macros expanded.

## BotScript.next_raw

The next token as written (PC_ReadSourceToken): pushed-back tokens
first, then the innermost open script.

## BotScript.directive_line

The rest of a directive's line from the current script (a trailing
backslash continues it on the next line).

## BotScript.directive

A `#` directive (PC_ReadDirective).

## BotScript.define

`#define NAME body` or `#define NAME(a, b) body`; a parameter list
only when the parenthesis touches the name (on the same line).

## BotScript.expand_all

Tokens with every macro in them expanded (for #if).

## BotScript.read_arguments

A macro's arguments, split at top-level commas (PC_ReadDefineParms).

## BotScript.expand

A macro use: its body with the arguments in, pushed back to be read
(and expanded) again (PC_ExpandDefineIntoSource).

## BotScript.dollar

`$evalint(...)` or `$evalfloat(...)`: the expanded tokens up to the
closing parenthesis, evaluated to a number token (with a minus sign in
front when negative; PC_DollarDirective_evalint/_evalfloat).

## BotScript.read

The next token for the parser (PC_ReadToken): directives run, skipped
blocks passed over, `$eval` directives evaluated and macros expanded.
`directives` is off while reading tokens that are not a file's own.

## precompile

The fully precompiled tokens of `path` among `files`.
