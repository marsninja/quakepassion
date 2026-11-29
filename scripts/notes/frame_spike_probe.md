# frame_spike_probe

Frame spike probe: play Q3 arenas as the ladder walkthrough does (player
idle in god mode, bots fighting from the first frame) and print every frame
slower than QP_SPIKE_MS (default 50) with its render stages
(App.render_times) and the rest of the frame (simulation, audio). Also the
median, 95th and 99th percentile and worst frame per arena, and load time.

    jac build scripts/frame_spike_probe.jac --native -o .jac/spike-probe
    DYLD_LIBRARY_PATH=vendor .jac/spike-probe   # QP_SPIKE_MAPS=q3dm11,q3dm12
