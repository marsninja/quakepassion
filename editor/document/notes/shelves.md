# shelves

A shelf of the library as rows: files kept in folders, each folder a
heading that opens and shuts; and the names such files go by.

## ShelfRow

One row of a shelf: a folder's heading, or a file.

## shelf_name

A name with folders, made safe to keep a file under: no way up out of
the shelf, no empty parts, no backslashes. Empty when nothing is left.

## shelf_moved

A name moved into a folder of the shelf ("" for the shelf itself): its
last part, under that folder.

## shelf_count

How many of the names lie under a folder, at any depth.

## shelf_under

The rows under one folder of a shelf, added to `rows`: its folders, each
with what is in it when open, and then its files.

## shelf_rows

The rows of a shelf whose files have these names (a path from the
shelf's own folder, without an ending): each folder a heading keyed
`heading` + its path, shut unless `opened` says otherwise, with what is in
it under it when open; each file keyed `lead` + its name. Folders come
before files, both in order.

## folders_and_files

The folders and the files directly under a folder of the names.
