# studio_entities_tests

A floor, a button that opens a door, and monsters for some skills only.

## test the preview hides what a skill leaves out and shows it again for the next

What is hidden is not left selected, and is out of what is built while editing.

## test part of a field's value is replaced across the selection or every entity

Everywhere: every origin at height 24 goes to 48.

A value that would leave an entity nowhere is refused; a class is not renamed this way.

## test what is pasted keeps its own names apart from the document's

The copy of the door takes a new name, and the copy of the button fires that.

A button pasted alone still fires the door it did: the name is not its own.

And a door pasted alone keeps its name: what opened the first opens both.
