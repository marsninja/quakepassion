# area_portal_smoke

What closed area portals cull, measured on original maps (no window).

Each map is loaded with its monsters and items. From the player's start and
from four points around every door that holds an area portal, the world
faces `Level.visible` returns and the models `GatherModels` collects are
counted three ways: by the PVS alone (every portal open), with every portal
shut as the level starts, and with only the nearest door open. The report
gives the start's counts and the door where shutting the portals saves most.

    jac build scripts/area_portal_smoke.jac --native -o .jac/area-portal-smoke
    DYLD_LIBRARY_PATH=vendor .jac/area-portal-smoke

QP_PORTAL_MAPS=q2:bunk1,q3:q3dm12 chooses the maps.

## drawn

World faces and models drawn from `eye`.

## set_doors

Hold these portal doors open or let them rest, and flood.

## set_portals

Open or shut every portal: the doors', and the ones relays toggle.
