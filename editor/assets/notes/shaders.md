# shaders

Quake III shader scripts as text the studio reads, checks and changes.

A script is a row of shaders: a name, then braces holding the shader's own
lines (what it is made of, how it is culled, deformed and sorted) and, in
braces of their own, its stages: each a picture and how it is blended,
coloured and moved. Here a shader is kept as its lines, a line a directive,
so that what is not understood is still kept and written back; the checks
know the words the game knows and say, by line, what it would trip on.

## ShaderStage

One stage of a shader: its directives, a line each.

## ShaderStage.line

The line of the script it opened at (0 when it was made here).

## ShaderText

One shader: its name, its own directives and its stages.

## ShaderFault

Something wrong with a script: where, and what.

## SHADER_WORDS

What a shader's own lines may begin with (and anything beginning qer_ or
q3map_, which are for map tools).

## STAGE_WORDS

What a stage's lines may begin with.

## CHOICES

The words each of these directives may be followed by.

## bare

A line without what follows // on it, and without the space round it.

## read_shaders

Read a script. Answers its shaders and what is wrong with how it is put
together: braces that do not match, and names that are missing.

A brace is a word of its own wherever it stands on the line.

## write_shaders

Write shaders as a script: a tab for each brace they are inside.

## directive

What follows a directive on the first line that begins with it ("" when
no line does).

## with_directive

Lines with a directive set: the first line that begins with it changed,
or one added; with no value, every such line taken out. `also` is a second
word that must match too, for directives a shader has several of
(`tcmod scroll`, `surfaceparm nolightmap`).

## line_fault

What the game would trip on in a line: "" when nothing.

## shader_faults

What is wrong inside a shader: lines the game does not know, in the
wrong place or with words it does not take, and stages with no picture.
