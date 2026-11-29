# portals

Q3 portals and mirrors. A misc_portal_surface marks the portal surface
nearest it. Without a target it is a mirror; with one it looks out of a
misc_portal_camera, oriented as cgame's CG_Portal and g_misc.c locateCamera
set it up (aimed at the camera's target or along its angle, rolled, and
swaying or spinning). The view through a surface is tr_main.c's
R_GetPortalOrientations and R_MirrorViewBySurface.

## BYTE_DIRECTIONS

q_math.c bytedirs: the 162 directions an entity direction byte can hold.

## byte_direction

DirToByte then ByteToDir: the network-quantized direction the renderer
actually receives.

## PortalView

A view through a portal: the new eye and axes, whether it mirrors (so the
image must be flipped), the plane that clips what lies behind the portal
camera, and where visibility is flooded from.

## perpendicular

q_math.c PerpendicularVector: the smallest axis projected off `src`.

## rotate_about

q_math.c RotatePointAroundVector, `degrees` about the unit `axis`.

## camera_direction

G_SetMovedir: angle -1 is up, -2 down, otherwise the angles' forward.

## load_portals

locateCamera: frame holds the spin speed, powerups the sway,
clientNum the roll in 256ths of a turn.

The direction crosses the network as a byte (DirToByte); CG_Portal
then negates the perpendicular for axis 1.

## surface_plane

tr_main.c R_PlaneForSurface: a planar face's own plane, or for a triangle
soup (misc_model portals) the plane of its first triangle, PlaneFromPoints
over the original winding. Returns [normal, Vec3(x=dist)].

The loader stores triangles as (a, c, b); Q3 wound them (a, b, c).

## portal_view

R_GetPortalOrientations and R_MirrorViewBySurface for the view (eye,
forward, left, up) looking at `face`; None when no portal entity lies within
64 units of its plane.
