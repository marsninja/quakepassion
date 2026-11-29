# numbers

Numbers as the games read them from text. A map's entity fields are
strings, and the originals turn them into numbers with C's atof and atoi
(ED_ParseField, G_SpawnFloat): the number the text starts with, and zero
when it starts with none. Mappers leaned on that: shipped maps carry
`"delay" ""`, `"delay" ".1.25"` and `"light" "175\"`.

## atof

atof: the decimal number `text` starts with, after any blanks; 0.0 when it
starts with none.

An exponent counts only when digits follow it.

## atoi

atoi: the whole number `text` starts with, after any blanks; 0 when it
starts with none. A fraction is dropped, as atoi stops at the point.
