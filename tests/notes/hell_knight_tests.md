# hell_knight_tests

## test hell knight fires six distinct directions after windup

Attack the moment it may, to time the sequence itself.

## test hell knight saves the volley cursor and vertical scatter stream

Attack the moment it may, to time the sequence itself.

## test hell knight sword hits can be escaped and pain cancels pending spikes

Attack the moment it may, to time the sequence itself.

## test hell knights share one turn of slice, smash and wide swing

hknight_melee's global hknight_type: 1 slice, 2 smash, 3 watk, again.

Out of melee range (CheckAttack's RANGE_MELEE is 120) it casts, and the
run-cycle charge is never an attack decision.

## test hell knight charges from its run cycle only level with the target

No spell first: in range CheckAttack casts one time in five.

CheckForCharge's SUB_AttackFinished(2) holds off the next attack.

char_a1-5 close in by 93 units in half a second.

Twenty-one units higher, the run cycle starts no charge.

## test on Nightmare a hell knight's charge leaves no wait to attack again

Q1 subs.qc SUB_AttackFinished sets no attack_finished on skill 3.

Only the charge itself holds the next attack, not CheckForCharge's 2 s.

## test a knight swings close by and slashes past from further out

knight_runatk: 20-unit strides aimed 30 left of the target bring it up
beside the player, whose box stops it, slashing (ai_melee_side).
