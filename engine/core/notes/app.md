# app

The game loop: input → fixed-timestep ticks → render. Each tick spawns
the pass walkers over the world graph; each frame floods visibility and
draws only what the flood found.

Method bodies live in impl/app.impl.jac.

Implementations for the App object: the game loop and its fly/render/smoke
steps. Declarations live in app.jac.

The host's side of the console: configuration (Host_Init and quake.rc), the
command buffer's dispatch (Cbuf_Execute), the frame's key events (Key_Event)
and the commands the host runs. Declarations live in app.jac.

## HOST_COMMANDS

The commands the host runs (Host_InitCommands, CL_InitLocal, Q2/Q3
ClientCommand's cheats): name, usage, description.

## HostCvars

The cvars the game loop owns: the skill of the next level, the engine's
god mode, fly (noclip) speed and diagnostic overlay.

## HostCvars.intro_played

Q3 common.c and cl_cin.c: the introduction plays on the first start
only, and a film run from the console goes on to `nextmap` when it
ends. ui_gameinfo.c keeps the tier films already shown in
g_spVideos.

## HostCvars.timelimit

g_main.c g_timelimit. Each single-player arena sets it from its
arenas.txt entry as it starts (G_InitBots).

## RenderTimes

The last frame's render cost by stage, in milliseconds.

## App.autoplay

The player bot playing the player's body (`autoplay`), if on.

## App.fixed_dt

A fixed frame time in seconds (0: the real one), so benchmark runs
at different frame rates reach the same moment in the same frame.

## App.drawless

Nothing drawn and no sound (QP_FAST): the game runs as fast as it
steps, for checking levels with the player bot.

## App.tick_blend

The last physics tick run and how far the frame is through the
next: frames draw bodies between their last two ticks.

## App.selected_item

Q2 pers.selected_item as its itemlist entry ("" for none): what
invuse uses and the inventory marks. A new game selects the Blaster
(InitClientPersistant).

## App.postgame

Q3's postgame menu over the podium, its clock, the career award totals
and each character's head placement for the scoreboard.

## App.view

Player feedback: view blends and kicks, printed lines, the last pickup
shown on the status bar, hits already heard, Q3's ammo warning.

## App.sounds_settled

The simulation time whose sounds settle_sounds last judged.

## App.shell

The console and its shell, the keys and their bindings, the input
layer's buttons, and the game whose bindings are loaded.

## App.stuffed

The command line's +commands, run once the configuration has.

## App.staged_entities

The studio, when main.jac attaches one, and the frame's keys for it.
Entity lumps staged for the next load of a level ("game/map" keys):
the studio's unsaved edits, played without touching the saved ones.

## App.quiet_load

Load without the loading plaque (the studio rebuilding its scene).

## App.passion_run

The Passion run being played: its levels, the next being made.

## App.stats_screen

Level flow: the end-of-level stats screen (Q1 execute_changelevel and
IntermissionThink, Q2 end of unit), the text shown after it, the level's
monster total, the Q2 help computer toggle and the level-entry autosave
that a death restarts from (Q1 restart with the entry parms, Q2 autosave).

## App.cinematic

Films and end pictures (Q2 and Q3 cl_cin.c), and where the game goes
when one finishes. Q2 (sv_init.c SV_Map's nextserver): a map with its
spawnpoint and unit flag, a .pcx picture, nothing (the game is over),
or back to the level already loaded (`cinematic_resume`, newgame's
ntro.cin). Q3 (RoQShutdown): the `nextmap` cvar's command, then the
level again or, after a postgame film, the menu. `opening` is a map
request whose film plays before the first level, or Q3's idlogo.RoQ.

## App.loading

A loading plaque is being drawn (scr_drawloading), and whether over
black (Q2 scr_draw_loading 2, after a film).

## App.begin_stats

Show the end-of-level stats at the intermission camera, then go on to
the pending map (or the pending episode text) once a key is pressed.

Q1 execute_changelevel: CD track 3 over the intermission.

Q1 cl.completed_time is the server clock; Q2's is the level's time.

Q1 execute_changelevel: at least two seconds before a key may leave.
Q2 ClientThink: five, then any button.

## App.finish_stats

Leave the stats screen: the episode text next, else the pending map.

ExitIntermission: an episode's closing text plays CD track 2.

## App.help_layout

p_hud.c HelpComputer as a layout program over the view.

## App.restart_level

Restart the level from its entry autosave after the player died.

The level comes back at the skill it was entered on, as a loaded
game does: the cvar may have moved since (a config read after the
level opened, the start map's skill halls).

## App.in_touch

Whether the player is in the level to touch its triggers, items,
exits, teleporters, hazards and door fields (in_touch).

## App.third_person

cg_view.c renderingThirdPerson: Q3 shows its dead player from outside.

## App.record_entry

Take the level-entry autosave and count the level's monsters.

## App.begin_cinematic

SV_Map's film or picture step: play `film` (or show `destination`
when it is a .pcx), then go on to `destination`.

SCR_PlayCinematic stops the music; a film brings its own sound.

SV_Map's ss_pic: the picture is the end of the chain.

A missing film finishes at once (SCR_PlayCinematic).

## App.finish_cinematic

SCR_FinishCinematic and SV_Nextserver, RoQShutdown: leave the film or
picture for what follows it.

RoQShutdown: `nextmap` holds the command that follows a film (the
introduction after the id logo, the level menu after a tier film).

Q3's postgame disconnected for its film: only the menu is left
(SCR_DrawScreenField forces it up when disconnected), unless
`nextmap` has already opened it.

SV_Nextserver with no next server: killserver, back to the menu.
The game is over; the level stays frozen behind the menu.

Q2 SCR_BeginLoadingPlaque after a film: the plaque over black.

## App.draw_loading

The running game's own loading screen, drawn once before a level
load stalls the frame: Q1 SCR_BeginLoadingPlaque's gfx/loading.lmp over
the view and status bar, Q2's pics/loading.pcx over the last frame (over
black after a film), Q3's CG_DrawInformation with the arena's
levelshot.

Only the running game's art is at hand: a load that also changes the
game leaves the screen as it was.

CG_Init's first CG_LoadingString.

## App.postgame_cinematic

UI_SPPostgameMenu_MenuDraw's third phase: the film for a tier or the
ladder just completed, the first time. True when one started.

QP_SMOKE runs capture the game itself, as with the opening films.

UI_ShowTierVideo marks the film as shown before it plays.

"disconnect; cinematic tier2.RoQ": the match is over, and nothing but
`nextmap` and the menu follows the film.

## App.open_level_menu

Open the menu on the level's game (Q3 `levelselect`, the main menu a
disconnect leaves), with `select` highlighted when it is listed.

## App.cinematic_step

A frame while a film or picture is up: its clock, skipping, drawing.

## App.game_asset

Read one of the current game's files (paks first, then loose files).

## App.start_level_music

CG_StartMusic: the level's intro and loop music tracks.

## App.passion_forge

A Passion level's forge: the one made ahead when it is this level,
else made now, its progress on the loading screen.

## App.keep_passion_entry

Keep the player as they came into a Passion level, to begin it again
so after a death.

## App.restart_passion

Begin the Passion level being played again, the player as they came
into it. False when there is nothing kept to begin it from.

The player comes back as they came in: carried into the level again,
with a copy of what they held (the one kept stays for the next death).

## App.passion_cleared

A Passion level's way out was reached: note it, and go on to the
next level once it is made.

## App.passion_onward

While a cleared Passion level waits on the next: make more of it, and
go on when it is made and wanted.

## App.configure

Host_Init / quake.rc: declare every cvar and command, then run the
game's default.cfg, QuakePassion's bindings and the user's configuration.
Called by run(); harnesses that drive step() call it themselves.

The settings file holds every archived cvar, so a game's default.cfg
never overrides them; a missing or older one is completed now.

## App.configure_game

The game's configuration: its default.cfg (from its archives), the
bindings QuakePassion adds, the user's settings and that game's saved
bindings. Runs again when a level of another game loads.

Everything is declared first; that ends by configuring the level's game.

## App.execute_commands

Cbuf_Execute: run the buffered commands, each through the subsystem
that owns it. False once `quit` ran.

## App.host_command

Run one command the host owns (map, quit, god, give, exec, ...).

The player bot (issue #88): it plays through the same commands a
keyboard and mouse give, until asked again.

QP_AUTOPLAY_BEEN="base1 base2": levels counted as played already
(their ways back are no way out).

Host_God_f / Cmd_God_f.

Host_Noclip_f: the engine's fly mode passes through walls.

Q3's Cmd_SetViewpos_f: the feet at x y z, turned to yaw; pitch
(down positive, as Q3 reads it) is QuakePassion's own addition.

Where the feet are and which way the view faces: what setviewpos
takes back (Q3's viewpos prints the eye).

The breadcrumb trail, once: levels with a graph (Passion's, and the
originals Passion has read) have a guide.

g_cmds.c Cmd_Say_f: the line goes to everyone, the bots included
(they may answer it).

Q2/Q3 Cmd_Kill_f: suicide, even in god mode.

The topmost folder of the game's own, not the generated one over it.

SCR_ScreenShot_f: the next free numbered name, in the working folder.

CL_PlayCinematic_f: a film from video/, over whatever is running.

UI_SPLevelMenu_f, opened where ui_spSelection points: the arena
after the one played.

## App.handle_keys

Key_Event for this frame's keys: the console key, Escape, alt+enter,
the console's editing keys, and the bindings of the rest.

Key up events run the "-" half of button bindings in every mode,
so nothing stays held through a console or a menu.

CL_KeyEvent: alt+enter flips fullscreen and restarts the video.

The console key is hard-wired so it cannot be unbound (Q3), and
shift+Escape opens it too (ioquake3).

M_ToggleMenu_f: Escape puts the console away, else the menu.

The studio reads its own keys; the game's bindings rest.

A click on a free cursor captures the mouse rather than firing.

## App.read_config

The text of a config file: a loose file in the game's directory, else
one in its archives.

## App.give

give <item> [count] (Host_Give_f, Q2/Q3 Cmd_Give_f).

Q1 sets health to the count; Q2/Q3 fill it to the maximum.

Red armor (Q1), body armor (Q2), a full 200 (Q3).

Host_Give_f: a weapon number, or s, n, r, c for ammo.

A weapon by name, an ammo kind or a stored item by name or kind.

## App.use_named

Q2 `use <item>`: a weapon by name, else a stored item.

## App.impulse

Q1 ImpulseCommands' cheats: 9 all weapons and ammo, 255 quad.

CheatCommand: every weapon and full ammunition.

QuadCheat.

## App.prompt_key

Whether a raylib key was pressed for a prompt (Enter to continue and
the like); the console keeps its keys to itself.

## App.refresh_controls

M_Keys_Draw's rows: each action of the game and the keys bound to it.

## App.control_action

The controls menu's unbind (M_UnbindCommand) and reset to defaults.

## App.grab_key

A key pressed while the controls menu waits for one (M_Keys_Key's
bind_grab).

M_Keys_Key: an action holds two keys; a third replaces them.

## App.quicksave

save <name>: the quick save, or another slot beside it.

Q1 Host_Savegame_f and Q2 SV_Savegame_f refuse a dead player.

## App.quickload

load <name>.

## App.save_file

A save slot's file: "quick" (or none) is the quick save.

## App.toggle_help

p_hud.c Cmd_Help_f: open or close the Q2 help computer; opening it
reads the news.

## App.notify

A printed line at the top left (sprint / cprintf), kept three seconds.

Con_Printf: the console keeps the line; the view shows it for
con_notifytime seconds, NUM_CON_TIMES 4 lines.

## App.age_notify

Let the notify lines age by `seconds` (con_notifytime).

## App.play_at

Play an archive sound heard from `origin` (ATTN_NORM falloff).

## App.combat_feedback

Sounds and prints the combat simulation asked for this tick.

cg_playerstate.c CG_CheckLocalSounds: hit.wav when a shot lands.

## App.draw_view_blend

Liquid, damage and pickup screen tints and Q3's damage blob.

CG_DamageBlendBlob: viewBloodBlend (blood_screen.tga) eight units in
front of the eye, pushed toward the hit, radius 3 per point of kick.

At 8 units the half-height of the view spans 8 * tan(fov / 2).

## App.check_ammo

Q3 CG_CheckAmmo: warn when little ammo is left for the owned weapons.

## App.selected_icon

Q2 STAT_SELECTED_ICON: the icon of the selected stored item.

G_SetStats STAT_SELECTED_ICON: the selected item's icon, weapons too.

## App.board_lines

The scoreboard's lines: each competitor's score, rank, awards and head.

## App.finish_arena

Leave a finished match for the next ladder arena (`advance`) or a rematch.

Leave a finished match for the next arena along the ladder, or replay it.

## App.settle_sounds

Once for each frame that simulated, before the audio is fed: drop
the sounds the game's server would not have sent the player
(engine/world/hearing.jac), then sound the new explosions and impacts.

What the game's server would not send is not heard: Q2's PHS and Q3's
PVS, across open area portals.

## App.following_arena

The ladder arena after the one loaded ("" at the end of the ladder).

## App.postgame_input

Act on the postgame menu's key: skip ahead, or a button's action.

UI_SPPostgameMenu_MenuKey and its buttons: any key skips the podium and
then the awards; left and right choose a button and Enter presses it.

## App.prepare_presentation

Load the original status bar art and the light styles for the level.

Without the art the text status bar remains.

## App.hud_status

What the original status bar shows this frame.

G_SetStats: running Q2 power armor shows its cells and i_powershield,
taking turns with worn armor (level.framenum & 8).

cg.damageTime and cg.damageX from CG_DamageFeedback (DAMAGE_TIME 0.5 s).

CG_DrawCrosshair: none in the third-person view.

## App.render_bench

A frame while the workbench is active: the level from each of its
cameras, then its own drawing over them.

(jaseci-labs/jac#9969: a local named `culling` here is taken for the method.)

The level as far as the view's band of depth reaches.

## App.smoke_step

Headless validation script: steer the camera through three known
states and screenshot each, then quit. Drives the exact culling
behavior a human would check by hand.

A pair of captures, visibility culling on and then off, shows one
moment: the clock stands still from the first to the second. A
capture reads the framebuffer after the swap, which may hold a
frame or two before the last, so the clock stops three frames early.

Exercise the same free-flight integration used by WASD.

facing the doorway: both rooms should be visible

facing away: culling should leave only the current room

culling off: everything draws regardless of facing

## App.run

g_bot.c G_InitBots: the arena's own time limit (none in arenas.txt).

Q2 newgame: "map *ntro.cin+base1" plays the introduction first.

Q3 Com_Init, when the command line gave no commands: the id
logo, and after it the introduction the first time only.

Timed play only: smokes and fixed-step runs go as fast as they can.

QP_CAPTURE: one screenshot of the full frame, then exit.

Host_WriteConfiguration: keep what the console changed.

## App.fly

rewire the In edge when we cross into another area

## App.render_frame

RenderTimes: each stage's cost this frame, in milliseconds.

The view from the body between its last two physics ticks: eased
up steps, kicked, bobbed and rolled per game, or the dead view.

The simulation time the frame shows, a fraction of a tick behind.

Q3's podium is its intermission (PM_INTERMISSION): the view is
the intermission point's, without bob, kick or the dead roll.

Q3's death camera stands off from the body, and sees what is
visible from where it stands.

p_hud.c BeginIntermission in single player: the end of a Q2 unit is
the intermission view alone, with no scores laid over it; G_SetStats
goes on, so the status bar stays and the help computer still opens.

The status bar gives way to intermission views (Sbar_Draw draws only
the intermission or finale overlay then).
CG_Draw2D: the intermission shows no status bar.

Sbar_Draw: the solo scoreboard replaces the bar while scores are
held or the player is dead.

The status bar layer draws each game's crosshair art;
the hit marker is the diagnostic overlay's.

With the original art the HUD shows what is held, and the score
bar the secrets: the summary lines are the diagnostic overlay's.

What to do next, as the breadcrumb trail plans it.

With the original art the status bar layer prints messages.

p_hud.c HelpComputer (F1): skill, level name, the primary and
secondary objectives, and kills, goals and secrets so far.

cl_inv.c CL_DrawInventory: Tab's inventory screen (Cmd_Inven_f).

The intermission's chat (the bots' end-of-level lines)
over the podium and its menu (Con_DrawNotify).

A game played from the workbench, watched as it runs.

SCR_DrawLoading: the plaque over the view, with no console.

## App.switch_level

The menu lists one pack's maps: play that pack.

## App.load_destination

A Passion level is made by its run's forge; a scene the studio
built plays as it was built.

Q1 DecodeLevelParms: with any rune held, start.bsp takes away all
stuff (SetNewParms); the runes themselves are server flags and stay.

Q1 client.qc SetChangeParms clamps carried health to 50-100.

Q1 strips keys between levels; Q2 strips them between units only
in coop (BeginIntermission) but forgets the unit's cross-level
trigger flags (use_target_changelevel).
Passion's keys open their own level's doors only.

SetChangeParms: at least 25 shells carry over.

Q2's game state outlives each level: the help computer carries on.

The last level's graph lives until it is destroyed.

A restored level goes on from its saved clock.

Draw the new level once before play: a level's first draw uploads
and prepares what it shows, and a slow first frame would hand the
next one a long simulation step.

## App.step

Played from the workbench and held still there: the game's time
moves a sixtieth of a second for each tick asked for, and not otherwise.

The player bot gives this frame's command; films are skipped and
stats screens passed as a player pressing fire would.

The simulation stands still while the studio has the window.

Q3 CL_KeyEvent: Escape stops a film like any other key.

Q2 and Q3 pause single-player games while the console is down.

IntermissionThink: after the enforced wait, attack, jump or use (or
Enter) leaves; scripted runs press fire or jump.

ClientThink's BUTTON_ANY, and ClientCommand still runs
"help" during the intermission.

The intermission: bots think on (BotIntermission) and may say
how the match went, which shows over the podium as it does in
Q3 (Con_DrawNotify keeps drawing during PM_INTERMISSION).

The player bot goes on from a Passion tally as a player would.

The next level of a Passion run is made a little each frame.

Acceptance bots drive the real game loop through a scripted intent.

p_hud.c Cmd_Help_f: F1 opens and closes the Q2 help computer; opening
it reads the news (pers.helpchanged = 0) and hides the inventory.

Cmd_Inven_f: Tab shows and hides the Q2 inventory, closing the help.

A dead player's buttons only bring the player back: into the arena (Q3
respawn), or to the level as it was entered (Q1 respawn's `restart`, Q2
respawn's menu_loadgame of the entry autosave). Enter restarts a
campaign level too, whatever the body is doing.

Q1 leaves the dead view to the mouse; Q2 and Q3 fix it.

g_cmds.c SelectNextItem and SelectPrevItem (invnext, invprev):
through everything carried that has a use, weapons included.

Q2/Q3 IN_CenterView: level the view.

Sbar_DrawFace shows the pain face briefly after each hit.

g_combat.c player_die: TossClientItems, unless "client is in a
nodrop area".

cg_event.c: the player's own body cues its pain, death, jumps,
landings and footsteps in its character's voice.

Render interpolation: what each body, mover and the view start
this tick from (engine/math/interpolation.jac).

The eye rides a lift rigidly; only steps are eased in.

The dead body moves by its own rules, with no command.

A swimming monster out of its depth falls; its steps keep it in
the water (CombatTick.liquids).

UI_SetBestScore: against the finishes already kept.

oldone.qc finale_4: SVC_CDTRACK 3 under the end text.

Q1 and Q2 pain is voiced by VoiceTick, Q3's by its player model.

Shots wake nearby monsters (show_hostile, PlayerNoise).

Q2 FindTarget hears a noise only from inside its PHS,
and only across open area portals (gi.AreasConnected).

The gun's own shot, from its own game's archive.

Q1 throttles the quad cue to once a second; Q2/Q3 play it per shot.

Walkers for entities the level lacks are not spawned at all:
each spawn searches the world's edges (survey_level).

g_items.c Touch_Item: picking up an item with a use
selects it.

Q1 start map halls select the skill for the next level.

Q1 execute_changelevel shows the stats unless NO_INTERMISSION;
Q2 BeginIntermission pauses only at the end of a unit, and
ExitLevel's "gamemap" then plays the unit's closing film.

Flight moves the body every frame, not on ticks.

## App.begin_intermission

Freeze the player at the authored intermission camera and show a text panel.

Q2 BeginIntermission chooses among the first four spots (rand() & 3).

## App.adjust_setting

M_AdjustSliders: the selected settings row one step left or right; every
row but Movement is a cvar.

The window sizes the video menu offers (vid_width x vid_height).

Q1 and Q2 have four skills; the fifth is Q3's Nightmare!, which
they play as Nightmare. ui_spskill.c announces it.

## App.prepare_generated

Generated assets on or off for the level about to load, as `qp_generated`
says; when on, whatever the game draws on that is missing or out of date is
baked first (games/procgen/bake.jac), its progress on the console.

## App.reset_settings

Every archived cvar back to its default (Cvar_Restart_f), walking again.

## App.show_notice

Q2 SCR_CenterPrint: centred messages go to the console too.

## App.use_item

Q2 uses the selected stored item; Q3 uses its single holdable.

g_cmds.c Cmd_InvUse_f: the selected item, if it is still carried.

Use_Weapon: a weapon (or the grenades) is taken in hand.

Use_Quad and its kin: ValidateSelectedItem once one is spent.

## App.teleport_actor

Q3 personal teleporter (TeleportPlayer): SelectSpawnPoint picks at random
among the furthest half of the spawn spots nobody stands on, the actor lands
10 units above it facing its angle and is spat out at 400 units a second, and
G_KillBox telefrags whoever is there anyway.

Every spot is taken: the first one, as G_Find would return.

EV_PLAYER_TELEPORT_OUT where the actor left, _IN where it lands.

## App.tick_powerups

Rot and overcharge decay are not hits (Q1 PainSound, Q2
P_DamageFeedback and Q3 EV_PAIN all follow damage taken): the pain
face, the voice and the body are told the health they compare with
has fallen too.

ai_dmq3.c BotBattleUseItems: teleport out below 40, medkit below 60.

## App.draw_powerup_blend

Screen blends from Q1 view.c and Q2 p_view.c, flashing in the last seconds.

## App.respawn_arena_player

g_client.c ClientSpawn for the human: furthest spawn, fresh loadout, 125 health.

CopyToBodyQue: the body stays where it lay, unless it has gibbed.

g_client.c ClientSpawn: G_KillBox telefrags a bot standing on the spot.

## App.render_portal

Render the view through the first on-screen portal before the main view.

RF_THIRD_PERSON: the player's body shows only in the portal view,
until the death view shows it in the main one too (CG_Player).

## App.begin_podium

Q3 BeginIntermission in single player: the view moves to the intermission
point and the finishers take the podium.

BeginIntermission respawns the dead before moving them to the
intermission point (ClientSpawn: the maximum health plus 25).

UI_SPPostgameMenu_f: the player's awards for the match, logged to the
career totals (UI_LogAwardData), the podium names and the score lines.

UI_SPPostgameMenu_f: what a first place completed.

ui_sppostgame.c: "music music/win" (or loss) plays once.

## App.survey_level

Note once which per-tick entities the level has, so their walkers only
run where there is something to tick.

## App.tally_line

Kills, goals and secrets as the Q2 help computer lists them.

## App.draw_stats

The stats screen: Q1's intermission plaque and Q2's unit summary in the
original art (text panels without it).

## App.draw_cinematic

The level's own emitters hold still behind the film.

SCR_DrawCinematic: a menu blanks the picture; the console drops over it.
