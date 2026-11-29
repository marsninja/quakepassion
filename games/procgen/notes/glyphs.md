# glyphs

A stroke font: every printable ASCII character as strokes on a grid four
units wide and six tall (the baseline at six, descenders below it), which
the 2D art draws at any size. Lower case is drawn as small capitals, as the
games' own console fonts mostly were.

A glyph is written as text: strokes split by ';', each a run of points
`x,y` split by spaces.

## glyph_strokes

A glyph's strokes in grid units; empty for a space or a character the
font has not got. Lower case is the capital, drawn as a small capital.

A small capital: two thirds the height, sitting on the line.

## draw_glyph

Draw `character` into `into` with its grid's top left at (x, y), each grid
unit `unit` texels, strokes `width` texels wide.

## draw_text

Draw a line of text into `into`, its first character's grid at (x, y);
each character takes six units of width. Returns where the line ends.

## text_width

The width a line of text takes at `unit` texels a grid unit.

## text_mask

A line of text centred in a field of its own size.
