# arena_match_tests

## test quick frags, gauntlet frags and flawless wins earn the original awards

Three frags and no deaths: the match is won Perfect, but not Excellent.

## test the postgame awards accuracy, counts, career frags and perfect

Frags are awarded as the career total passes each hundred.

## test the postgame shows the podium, presents each award, then the buttons

Keys are ignored for the first moment and a half.

At least five seconds on the awards, then the buttons.

A key skips the podium, then the awards.

## test the time limit ends the match for the leader, and a tied score plays on in sudden death

Five minutes and one minute left, each called once.

At the limit with everyone on 0: ScoreIsTied, so the match goes on,
with the sudden death call two seconds in.

The first frag breaks the tie and the time limit is hit.

No limit: the clock never ends a match (timelimit 0, the ladder's).

The frag limit waits for a lead too, and names who hit it.
