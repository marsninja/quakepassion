# framelog

QP_FRAME_LOG=<file.csv>: one row per frame of play, what each frame spent and
where, written when the game exits. QP_FRAME_SECONDS=<n> exits after that long,
for runs nobody is at the keyboard for. scripts/frame_report.py reads the file.

## FrameLog.note

Note a frame that ended at `now`, in order FRAME_COLUMNS; answers whether
the run has gone on long enough.
