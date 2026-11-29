# campaign_flow_smoke

Campaign level flow on the original maps, headless: the exits that used to be
dropped load and fire (Q1 e1m7; Q2 jail1, base2, boss1), Q2 elevators answer
their buttons (lab, mine2) and Q1 closet monsters teleport in when their
chain fires (e1m3 fiends, then the shambler their counter calls).

## run

Advance signals, movers and teleporters as the game loop does.

## with entry

Q1 e1m7: the exit fires its relay t18 and asks for start.

Q2 jail1: its only exit is reached through trigger_multiple -> t60.

Q2 base2: the end of unit 1 waits for its relay's one second delay.

Q2 boss1: the TRIGGERED trigger_once is armed by t118, then touched; its
relay leaves after a second and the teleport effect plays.

Q2 lab and mine2: buttons call their elevators to the pathtarget corner.

Q1 e1m3: killing the fiend that targets t174 opens the teleporter its
closet fiend waits in; both closet fiends feed counter t175, whose
shambler then teleports in too. The closets exist on hard skill.
