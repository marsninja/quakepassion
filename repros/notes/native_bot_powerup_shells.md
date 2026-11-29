# native_bot_powerup_shells

Native regression: GatherModels (models.jac, which never imports combat.jac)
must see an Opponent as the Actor it is, so a Q3 bot's powerups put their
shells on its body. `isinstance(here, Actor)` there was false natively for a
subclass from a module the checking module does not import (jaseci-labs/jac
\#9562). Build with `jac build repros/native_bot_powerup_shells.jac --native`
and run: it prints "ok".
