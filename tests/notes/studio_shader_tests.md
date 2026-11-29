# studio_shader_tests

## test a script is read into shaders, their own lines and their stages

A comment after a line is not part of it.

Braces on the lines of what they hold are read as well.

## test a directive is set, changed among several of its kind, and taken out

One of several: the one whose next word matches.

The lines given are left as they were.

## test what is wrong with how a script is put together is said by line

b and c are read as lines of a, which was never closed before them; then the braces run out.

## test what the game would trip on inside a shader is found

The third stage is sound, and a line for map tools is none of the game's business.
