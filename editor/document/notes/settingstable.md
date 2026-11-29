# settingstable

The studio's settings as a table: each has a name as a console variable,
a subject it is listed under, what it is called, the command that sets it
and the values it takes. The settings box and the console variables are
both read out of it, and both set a setting by the command the studio's
settings file already keeps it as.

## Setting.order

The command that sets it, with % where its value goes.

## Setting.choices

The values it takes; none for a number or for words.

## SUBJECTS

The subjects the settings are listed under: a key and what it is called.

## SETTING_TABLE

`name|subject|label|order|choices|help`, a setting a line: choices are
words with commas between, `#` for a number and nothing for any words.

## read_setting

A setting from a line of the table, or none when the line is not one.

## settings_table

Every setting of the table, in its order.

## is_number

Whether words are a number.

## setting_takes

Whether a setting takes a value.

## setting_value

What a setting is, read out of the commands that would set the studio
as it stands (the lines of its settings file): the value of the last line
that is this setting's command with a value it takes. "" when none is.

## setting_order

The command that gives a setting a value, or "" when it does not take it.

## colour_parts

A colour from six digits (red, green, blue, two each, as ff7a18): its
three parts, or none when the words are not that.

## colour_words

Three parts of a colour as six digits.
