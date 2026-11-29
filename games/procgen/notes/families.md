# families

Families: how a name finds its recipe. A recipe family is a `Family` node
under a `Families` node, listing the words in a name that call for it. A
`ChooseFamily` walker visits every family and scores each by the words it
finds in the name (a longer word says more than a short one), and the name
is made by the best.

## ChooseFamily

The family whose words best fit a name.

## families_of

Families from a table of (key, words).

## choose_family

The best family for a (lowercase) name; "" when no word fits.
