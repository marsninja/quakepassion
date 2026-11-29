graph layers {
    layer engine {
        layer math { engine.math.*; }

        layer physics { engine.physics.*; }

        layer formats { engine.formats.*; }

        layer assets { engine.assets.*; }

        layer console { engine.console.*; }

        layer world { engine.world.*; }

        layer nav { engine.nav.*; }

        layer input { engine.input.*; }

        layer level { engine.level.*; }

        layer render { engine.render.*; }

        layer audio { engine.audio.*; }
    }

    layer workshop {
        layer geometry { editor.geometry.*; }

        layer model { editor.model.*; }

        layer mapfiles { editor.formats.*; }

        layer compile { editor.compile.*; }

        layer classes { editor.classes.*; }

        layer document { editor.document.*; }

        layer explorer { editor.assets.*; }

        layer ui { editor.ui.*; }

        layer tools { editor.tools.*; }
    }

    layer games {
        layer rosters {
            games.arena_character
                | games.arenas
                | games.botfiles
                | games.controls
                | games.deaths
                | games.enemies
                | games.fixtures
                | games.gibs
                | games.hud_art
                | games.items
                | games.opponents
                | games.q2_layouts
                | games.viewweapons
                | games.weapons;
        }

        layer passion { games.passion.*; }

        layer procgen { games.procgen.*; }

        layer levels { games.levels | games.dev.*; }
    }

    layer application { engine.core.*; }

    layer studio { editor.camera | editor.project | editor.studio | editor.userland.*; }

    layer programs { launch | main | webmain | site.*; }

    layer checks { tests.* | scripts.* | repros.*; }
}

graph spaces {
    space qp: native { entry main; }

    space qpweb: wasm { webmain; }

    space site: browser { entry site.web; }

    space assets: native { site.assets; }

    space aas_smoke: native { entry scripts.aas_smoke; }

    space alias_models_smoke: native { entry scripts.alias_models_smoke; }

    space area_portal_smoke: native { entry scripts.area_portal_smoke; }

    space arena_ladder_walkthrough: native { entry scripts.arena_ladder_walkthrough; }

    space arena_match_smoke: native { entry scripts.arena_match_smoke; }

    space arena_navigation_smoke: native { entry scripts.arena_navigation_smoke; }

    space arena_screens_smoke: native { entry scripts.arena_screens_smoke; }

    space attack_timing_smoke: native { entry scripts.attack_timing_smoke; }

    space audit_campaigns: native { entry scripts.audit_campaigns; }

    space berserker_render_smoke: native { entry scripts.berserker_render_smoke; }

    space bot_bodies_smoke: native { entry scripts.bot_bodies_smoke; }

    space bot_combat_smoke: native { entry scripts.bot_combat_smoke; }

    space bot_files_smoke: native { entry scripts.bot_files_smoke; }

    space bot_fire_probe: native { entry scripts.bot_fire_probe; }

    space bot_frag_run: native { entry scripts.bot_frag_run; }

    space bot_jump_smoke: native { entry scripts.bot_jump_smoke; }

    space bot_obstacle_smoke: native { entry scripts.bot_obstacle_smoke; }

    space bot_render_profile: native { entry scripts.bot_render_profile; }

    space bot_rocket_jump_smoke: native { entry scripts.bot_rocket_jump_smoke; }

    space bot_think_profile: native { entry scripts.bot_think_profile; }

    space bot_travel_smoke: native { entry scripts.bot_travel_smoke; }

    space bot_travel_types_smoke: native { entry scripts.bot_travel_types_smoke; }

    space campaign_flow_smoke: native { entry scripts.campaign_flow_smoke; }

    space campaign_smoke: native { entry scripts.campaign_smoke; }

    space campaign_walkthrough: native { entry scripts.campaign_walkthrough; }

    space chain_audit: native { entry scripts.chain_audit; }

    space chick_render_smoke: native { entry scripts.chick_render_smoke; }

    space chthon_render_smoke: native { entry scripts.chthon_render_smoke; }

    space chthon_smoke: native { entry scripts.chthon_smoke; }

    space cinematic_smoke: native { entry scripts.cinematic_smoke; }

    space combat_smoke: native { entry scripts.combat_smoke; }

    space crouch_smoke: native { entry scripts.crouch_smoke; }

    space door_smoke: native { entry scripts.door_smoke; }

    space effects_gallery: native { entry scripts.effects_gallery; }

    space embed_script_library: native { entry scripts.embed_script_library; }

    space enemy_mover_smoke: native { entry scripts.enemy_mover_smoke; }

    space enemy_roster_smoke: native { entry scripts.enemy_roster_smoke; }

    space enemy_stance_smoke: native { entry scripts.enemy_stance_smoke; }

    space engagement_probe: native { entry scripts.engagement_probe; }

    space exits_smoke: native { entry scripts.exits_smoke; }

    space feedback_render_smoke: native { entry scripts.feedback_render_smoke; }

    space finale_smoke: native { entry scripts.finale_smoke; }

    space flares_smoke: native { entry scripts.flares_smoke; }

    space fog_smoke: native { entry scripts.fog_smoke; }

    space frame_spike_probe: native { entry scripts.frame_spike_probe; }

    space gameplay_smoke: native { entry scripts.gameplay_smoke; }

    space generated_bake: native { entry scripts.generated_bake; }

    space generated_coverage: native { entry scripts.generated_coverage; }

    space gladiator_render_smoke: native { entry scripts.gladiator_render_smoke; }

    space gpu_smoke: native { entry scripts.gpu_smoke; }

    space health_smoke: native { entry scripts.health_smoke; }

    space hell_knight_render_smoke: native { entry scripts.hell_knight_render_smoke; }

    space hud_icons_smoke: native { entry scripts.hud_icons_smoke; }

    space impact_marks_smoke: native { entry scripts.impact_marks_smoke; }

    space infantry_render_smoke: native { entry scripts.infantry_render_smoke; }

    space level_change_leak_probe: native { entry scripts.level_change_leak_probe; }

    space level_flow_smoke: native { entry scripts.level_flow_smoke; }

    space level_proof: native { entry scripts.level_proof; }

    space loading_screen_smoke: native { entry scripts.loading_screen_smoke; }

    space map_sweep: native { entry scripts.map_sweep; }

    space mechanics_smoke: native { entry scripts.mechanics_smoke; }

    space menu_smoke: native { entry scripts.menu_smoke; }

    space model_gpu_smoke: native { entry scripts.model_gpu_smoke; }

    space model_scene_smoke: native { entry scripts.model_scene_smoke; }

    space model_shader_smoke: native { entry scripts.model_shader_smoke; }

    space models_smoke: native { entry scripts.models_smoke; }

    space monster_hull_smoke: native { entry scripts.monster_hull_smoke; }

    space monsters_smoke: native { entry scripts.monsters_smoke; }

    space mover_flags_smoke: native { entry scripts.mover_flags_smoke; }

    space muzzle_flash_smoke: native { entry scripts.muzzle_flash_smoke; }

    space navigation_smoke: native { entry scripts.navigation_smoke; }

    space ogre_render_smoke: native { entry scripts.ogre_render_smoke; }

    space pain_render_smoke: native { entry scripts.pain_render_smoke; }

    space passion_blueprint: native { entry scripts.passion_blueprint; }

    space passion_forge: native { entry scripts.passion_forge; }

    space passion_kits: native { entry scripts.passion_kits; }

    space passion_look: native { entry scripts.passion_look; }

    space patch_lod_smoke: native { entry scripts.patch_lod_smoke; }

    space persistence_smoke: native { entry scripts.persistence_smoke; }

    space pickups_app_smoke: native { entry scripts.pickups_app_smoke; }

    space pickups_smoke: native { entry scripts.pickups_smoke; }

    space platform_smoke: native { entry scripts.platform_smoke; }

    space platform_walk_smoke: native { entry scripts.platform_walk_smoke; }

    space player_death_smoke: native { entry scripts.player_death_smoke; }

    space player_feedback_smoke: native { entry scripts.player_feedback_smoke; }

    space point_trace_smoke: native { entry scripts.point_trace_smoke; }

    space portal_smoke: native { entry scripts.portal_smoke; }

    space powerups_smoke: native { entry scripts.powerups_smoke; }

    space presentation_smoke: native { entry scripts.presentation_smoke; }

    space profile_campaign_maps: native { entry scripts.profile_campaign_maps; }

    space profile_gameplay: native { entry scripts.profile_gameplay; }

    space profile_model_lighting: native { entry scripts.profile_model_lighting; }

    space profile_navigation: native { entry scripts.profile_navigation; }

    space projectile_scene_smoke: native { entry scripts.projectile_scene_smoke; }

    space q2_attack_smoke: native { entry scripts.q2_attack_smoke; }

    space q2_presentation_smoke: native { entry scripts.q2_presentation_smoke; }

    space q3dm12_live_player_crash_repro: native { entry scripts.q3dm12_live_player_crash_repro; }

    space render_benchmark: native { entry scripts.render_benchmark; }

    space rocket_jump_probe: native { entry scripts.rocket_jump_probe; }

    space roster_smoke: native { entry scripts.roster_smoke; }

    space rune_smoke: native { entry scripts.rune_smoke; }

    space shoot_door_smoke: native { entry scripts.shoot_door_smoke; }

    space speaker_smoke: native { entry scripts.speaker_smoke; }

    space swimming_smoke: native { entry scripts.swimming_smoke; }

    space train_smoke: native { entry scripts.train_smoke; }

    space traversal_smoke: native { entry scripts.traversal_smoke; }

    space turret_smoke: native { entry scripts.turret_smoke; }

    space ui_gallery: native { entry scripts.ui_gallery; }

    space validate_alias_models: native { entry scripts.validate_alias_models; }

    space validate_brush_objects: native { entry scripts.validate_brush_objects; }

    space validate_buttons: native { entry scripts.validate_buttons; }

    space validate_collision_index: native { entry scripts.validate_collision_index; }

    space validate_doors: native { entry scripts.validate_doors; }

    space validate_events: native { entry scripts.validate_events; }

    space validate_exits: native { entry scripts.validate_exits; }

    space validate_gameplay: native { entry scripts.validate_gameplay; }

    space validate_hazards: native { entry scripts.validate_hazards; }

    space validate_item_clip: native { entry scripts.validate_item_clip; }

    space validate_ladders: native { entry scripts.validate_ladders; }

    space validate_menu: native { entry scripts.validate_menu; }

    space validate_models: native { entry scripts.validate_models; }

    space validate_monster_clip: native { entry scripts.validate_monster_clip; }

    space validate_movement: native { entry scripts.validate_movement; }

    space validate_patches: native { entry scripts.validate_patches; }

    space validate_platforms: native { entry scripts.validate_platforms; }

    space validate_progress: native { entry scripts.validate_progress; }

    space validate_quake: native { entry scripts.validate_quake; }

    space validate_secret_doors: native { entry scripts.validate_secret_doors; }

    space validate_studio: native { entry scripts.validate_studio; }

    space validate_swimming: native { entry scripts.validate_swimming; }

    space validate_trains: native { entry scripts.validate_trains; }

    space validate_traversal: native { entry scripts.validate_traversal; }

    space validate_triggers: native { entry scripts.validate_triggers; }

    space viewweapon_smoke: native { entry scripts.viewweapon_smoke; }

    space weapon_audio_smoke: native { entry scripts.weapon_audio_smoke; }

    space weapon_smoke: native { entry scripts.weapon_smoke; }

    space weapon_switch_smoke: native { entry scripts.weapon_switch_smoke; }

    space world_features_smoke: native { entry scripts.world_features_smoke; }

    space native_image: native { entry scripts.repros.native_image; }

    space native_sorted_set: native { entry scripts.repros.native_sorted_set; }

    space native_struct_bytes: native { entry scripts.repros.native_struct_bytes; }

    space native_zipfile: native { entry scripts.repros.native_zipfile; }

    space native_bot_powerup_shells: native { entry repros.native_bot_powerup_shells; }

    space native_decode_errors: native { entry repros.native_decode_errors; }

    space native_expanduser: native { entry repros.native_expanduser; }

    space native_file_listdir: native { entry repros.native_file_listdir; }

    space native_layout_cache: native { entry repros.native_layout_cache; }

    space native_monotonic_clock: native { entry repros.native_monotonic_clock; }

    space native_os_replace: native { entry repros.native_os_replace; }

    space native_oserror_handler: native { entry repros.native_oserror_handler; }

    space native_path_read_bytes: native { entry repros.native_path_read_bytes; }

    space native_quake_asset_ops: native { entry repros.native_quake_asset_ops; }

    space native_set_bytes: native { entry repros.native_set_bytes; }

    space native_splitlines: native { entry repros.native_splitlines; }

    space native_visit_list: native { entry repros.native_visit_list; }

    app qp { run qp; }

    app web { run assets; serve site, qpweb; }

    app aas_smoke { run aas_smoke; }

    app alias_models_smoke { run alias_models_smoke; }

    app area_portal_smoke { run area_portal_smoke; }

    app arena_ladder_walkthrough { run arena_ladder_walkthrough; }

    app arena_match_smoke { run arena_match_smoke; }

    app arena_navigation_smoke { run arena_navigation_smoke; }

    app arena_screens_smoke { run arena_screens_smoke; }

    app attack_timing_smoke { run attack_timing_smoke; }

    app audit_campaigns { run audit_campaigns; }

    app berserker_render_smoke { run berserker_render_smoke; }

    app bot_bodies_smoke { run bot_bodies_smoke; }

    app bot_combat_smoke { run bot_combat_smoke; }

    app bot_files_smoke { run bot_files_smoke; }

    app bot_fire_probe { run bot_fire_probe; }

    app bot_frag_run { run bot_frag_run; }

    app bot_jump_smoke { run bot_jump_smoke; }

    app bot_obstacle_smoke { run bot_obstacle_smoke; }

    app bot_render_profile { run bot_render_profile; }

    app bot_rocket_jump_smoke { run bot_rocket_jump_smoke; }

    app bot_think_profile { run bot_think_profile; }

    app bot_travel_smoke { run bot_travel_smoke; }

    app bot_travel_types_smoke { run bot_travel_types_smoke; }

    app campaign_flow_smoke { run campaign_flow_smoke; }

    app campaign_smoke { run campaign_smoke; }

    app campaign_walkthrough { run campaign_walkthrough; }

    app chain_audit { run chain_audit; }

    app chick_render_smoke { run chick_render_smoke; }

    app chthon_render_smoke { run chthon_render_smoke; }

    app chthon_smoke { run chthon_smoke; }

    app cinematic_smoke { run cinematic_smoke; }

    app combat_smoke { run combat_smoke; }

    app crouch_smoke { run crouch_smoke; }

    app door_smoke { run door_smoke; }

    app effects_gallery { run effects_gallery; }

    app embed_script_library { run embed_script_library; }

    app enemy_mover_smoke { run enemy_mover_smoke; }

    app enemy_roster_smoke { run enemy_roster_smoke; }

    app enemy_stance_smoke { run enemy_stance_smoke; }

    app engagement_probe { run engagement_probe; }

    app exits_smoke { run exits_smoke; }

    app feedback_render_smoke { run feedback_render_smoke; }

    app finale_smoke { run finale_smoke; }

    app flares_smoke { run flares_smoke; }

    app fog_smoke { run fog_smoke; }

    app frame_spike_probe { run frame_spike_probe; }

    app gameplay_smoke { run gameplay_smoke; }

    app generated_bake { run generated_bake; }

    app generated_coverage { run generated_coverage; }

    app gladiator_render_smoke { run gladiator_render_smoke; }

    app gpu_smoke { run gpu_smoke; }

    app health_smoke { run health_smoke; }

    app hell_knight_render_smoke { run hell_knight_render_smoke; }

    app hud_icons_smoke { run hud_icons_smoke; }

    app impact_marks_smoke { run impact_marks_smoke; }

    app infantry_render_smoke { run infantry_render_smoke; }

    app level_change_leak_probe { run level_change_leak_probe; }

    app level_flow_smoke { run level_flow_smoke; }

    app level_proof { run level_proof; }

    app loading_screen_smoke { run loading_screen_smoke; }

    app map_sweep { run map_sweep; }

    app mechanics_smoke { run mechanics_smoke; }

    app menu_smoke { run menu_smoke; }

    app model_gpu_smoke { run model_gpu_smoke; }

    app model_scene_smoke { run model_scene_smoke; }

    app model_shader_smoke { run model_shader_smoke; }

    app models_smoke { run models_smoke; }

    app monster_hull_smoke { run monster_hull_smoke; }

    app monsters_smoke { run monsters_smoke; }

    app mover_flags_smoke { run mover_flags_smoke; }

    app muzzle_flash_smoke { run muzzle_flash_smoke; }

    app navigation_smoke { run navigation_smoke; }

    app ogre_render_smoke { run ogre_render_smoke; }

    app pain_render_smoke { run pain_render_smoke; }

    app passion_blueprint { run passion_blueprint; }

    app passion_forge { run passion_forge; }

    app passion_kits { run passion_kits; }

    app passion_look { run passion_look; }

    app patch_lod_smoke { run patch_lod_smoke; }

    app persistence_smoke { run persistence_smoke; }

    app pickups_app_smoke { run pickups_app_smoke; }

    app pickups_smoke { run pickups_smoke; }

    app platform_smoke { run platform_smoke; }

    app platform_walk_smoke { run platform_walk_smoke; }

    app player_death_smoke { run player_death_smoke; }

    app player_feedback_smoke { run player_feedback_smoke; }

    app point_trace_smoke { run point_trace_smoke; }

    app portal_smoke { run portal_smoke; }

    app powerups_smoke { run powerups_smoke; }

    app presentation_smoke { run presentation_smoke; }

    app profile_campaign_maps { run profile_campaign_maps; }

    app profile_gameplay { run profile_gameplay; }

    app profile_model_lighting { run profile_model_lighting; }

    app profile_navigation { run profile_navigation; }

    app projectile_scene_smoke { run projectile_scene_smoke; }

    app q2_attack_smoke { run q2_attack_smoke; }

    app q2_presentation_smoke { run q2_presentation_smoke; }

    app q3dm12_live_player_crash_repro { run q3dm12_live_player_crash_repro; }

    app render_benchmark { run render_benchmark; }

    app rocket_jump_probe { run rocket_jump_probe; }

    app roster_smoke { run roster_smoke; }

    app rune_smoke { run rune_smoke; }

    app shoot_door_smoke { run shoot_door_smoke; }

    app speaker_smoke { run speaker_smoke; }

    app swimming_smoke { run swimming_smoke; }

    app train_smoke { run train_smoke; }

    app traversal_smoke { run traversal_smoke; }

    app turret_smoke { run turret_smoke; }

    app ui_gallery { run ui_gallery; }

    app validate_alias_models { run validate_alias_models; }

    app validate_brush_objects { run validate_brush_objects; }

    app validate_buttons { run validate_buttons; }

    app validate_collision_index { run validate_collision_index; }

    app validate_doors { run validate_doors; }

    app validate_events { run validate_events; }

    app validate_exits { run validate_exits; }

    app validate_gameplay { run validate_gameplay; }

    app validate_hazards { run validate_hazards; }

    app validate_item_clip { run validate_item_clip; }

    app validate_ladders { run validate_ladders; }

    app validate_menu { run validate_menu; }

    app validate_models { run validate_models; }

    app validate_monster_clip { run validate_monster_clip; }

    app validate_movement { run validate_movement; }

    app validate_patches { run validate_patches; }

    app validate_platforms { run validate_platforms; }

    app validate_progress { run validate_progress; }

    app validate_quake { run validate_quake; }

    app validate_secret_doors { run validate_secret_doors; }

    app validate_studio { run validate_studio; }

    app validate_swimming { run validate_swimming; }

    app validate_trains { run validate_trains; }

    app validate_traversal { run validate_traversal; }

    app validate_triggers { run validate_triggers; }

    app viewweapon_smoke { run viewweapon_smoke; }

    app weapon_audio_smoke { run weapon_audio_smoke; }

    app weapon_smoke { run weapon_smoke; }

    app weapon_switch_smoke { run weapon_switch_smoke; }

    app world_features_smoke { run world_features_smoke; }

    app native_image { run native_image; }

    app native_sorted_set { run native_sorted_set; }

    app native_struct_bytes { run native_struct_bytes; }

    app native_zipfile { run native_zipfile; }

    app native_bot_powerup_shells { run native_bot_powerup_shells; }

    app native_decode_errors { run native_decode_errors; }

    app native_expanduser { run native_expanduser; }

    app native_file_listdir { run native_file_listdir; }

    app native_layout_cache { run native_layout_cache; }

    app native_monotonic_clock { run native_monotonic_clock; }

    app native_os_replace { run native_os_replace; }

    app native_oserror_handler { run native_oserror_handler; }

    app native_path_read_bytes { run native_path_read_bytes; }

    app native_quake_asset_ops { run native_quake_asset_ops; }

    app native_set_bytes { run native_set_bytes; }

    app native_splitlines { run native_splitlines; }

    app native_visit_list { run native_visit_list; }
}

graph import {
    edge Math: math --> physics
        | formats
        | assets
        | world
        | nav
        | input
        | level
        | render
        | audio
        | geometry
        | model
        | mapfiles
        | compile
        | document
        | explorer
        | tools
        | rosters
        | passion
        | procgen
        | levels
        | application
        | studio
        | checks;
    edge Physics: physics --> formats | world | nav | level | render | geometry | passion | checks;
    edge Formats: formats --> assets
        | world
        | nav
        | level
        | render
        | audio
        | geometry
        | model
        | mapfiles
        | compile
        | document
        | explorer
        | tools
        | rosters
        | passion
        | procgen
        | levels
        | application
        | studio
        | checks;
    edge Assets: assets --> world
        | render
        | audio
        | mapfiles
        | compile
        | explorer
        | rosters
        | passion
        | procgen
        | levels
        | application
        | studio
        | programs
        | checks;
    edge Console: console --> input
        | render
        | audio
        | ui
        | application
        | studio
        | programs
        | checks;
    edge World: world --> nav
        | level
        | render
        | audio
        | model
        | compile
        | document
        | tools
        | rosters
        | passion
        | levels
        | application
        | studio
        | programs
        | checks;
    edge Nav: nav --> level;
    edge Input: input --> level | document | application | studio | checks;
    edge Level: level --> tools | rosters | passion | levels | application | studio | checks;
    edge Render: render --> rosters | procgen | application | studio | programs | checks;
    edge Audio: audio --> application | checks;
    edge Geometry: geometry --> mapfiles | compile | document | tools | passion | studio | checks;
    edge Model: model --> mapfiles | explorer | procgen | studio | checks;
    edge Mapfiles: mapfiles --> document | explorer | tools | passion | procgen | studio | checks;
    edge Compile: compile --> explorer | passion | studio | checks;
    edge Classes: classes --> document | studio | checks;
    edge Document: document --> compile | tools | passion | studio | checks;
    edge Explorer: explorer --> tools | passion | studio | checks;
    edge Ui: ui --> tools | studio | checks;
    edge Tools: tools --> studio | programs | checks;
    edge Rosters: rosters --> passion | application | studio | checks;
    edge Passion: passion --> procgen | levels | application | programs | checks;
    edge Procgen: procgen --> application | programs | checks;
    edge Levels: levels --> application | studio | programs | checks;
    edge Application: application --> studio | programs | checks;
    edge Studio: studio --> programs | checks;
    edge Engine: engine --> application | studio | programs | checks | workshop | games;
    edge Workshop: workshop --> studio | programs | checks | games;
    edge Games: games --> application | studio | programs | checks;

    editor.assets.districts ++> tests.studio_district_tests {
        DISTRICTS,
        SLOTS,
        SLOT_NAMES,
        DISTRICT_NAMES,
        DISTRICT_TEXTURES,
        district_table,
        material_word,
        material_spec,
        table_text,
        table_from,
        districts_path,
        kept_table,
        district_names,
        material,
    }
    editor.assets.entitylook ++> tests.studio_entitylook_tests {
        EntityLook,
        PreviewLook,
        is_sprite,
        class_sprite,
        sprite_corners,
        stood_at,
        frame_shown,
    }
    editor.assets.explorer ++> tests.studio_ownfiles_tests { own_files }
    editor.assets.finding ++> tests.studio_finding_tests {
        search_of,
        name_found,
        size_fits,
        tags_from,
        tags_text,
        tags_with,
        colours_used,
    }
    editor.assets.materials ++> [
        games.passion.generate { ArchiveMaterials },
        games.passion.run { ArchiveMaterials },
    ]
    editor.assets.moving ++> tests.studio_moving_tests {
        warps_name,
        frames_rate,
        frame_now,
        warped,
    }
    editor.assets.needs ++> [
        tests.studio_needs_tests {
            sound_file,
            model_file,
            needed_files,
            missing_files,
            held_names,
            names_file,
            material_spots,
        },
        tests.studio_shelves_tests { file_field, field_choices, sound_file },
    ]
    editor.assets.playback ++> tests.studio_playback_tests {
        frame_after,
        edges_between,
        facing_edges,
        box_corners,
        box_mesh,
        box_round,
        sequence_range,
        share_stepped,
        SEQUENCES,
    }
    editor.assets.shaders ++> [
        tests.studio_shader_tests {
            ShaderText,
            ShaderStage,
            read_shaders,
            write_shaders,
            directive,
            with_directive,
            shader_named,
            shader_faults,
        },
        tests.studio_shadertext_tests { ShaderText, ShaderStage, read_shaders },
    ]
    editor.assets.shadertext ++> tests.studio_shadertext_tests {
        script_shown,
        script_faults,
        script_sound,
        shader_brief,
    }
    editor.camera ++> [
        tests.studio_camera_tests { EditCamera, ray_enters_box, axis_camera },
        tests.studio_depthcut_tests { EditCamera, axis_camera, depth_cut, depth_of },
    ]
    editor.classes.registry ++> tests.studio_class_tests {
        classes,
        class_info,
        class_names,
        class_family,
        field_of,
        common_field,
        read_field,
        flag_set,
        flag_put,
        read_class,
        add_classes,
        drop_classes,
        names_offered,
        CLASS_TABLE,
    }
    editor.compile.bake ++> [
        tests.studio_bake_tests {
            bake_cells,
            leaf_at,
            cell_sees,
            scene_occluder,
            cell_job,
            bake_planes,
            BAKE_BY_PLANES,
            portal_file_text,
            portal_file_windings,
        },
        tests.studio_compile_tests { bake_cells, leaf_at },
        tests.studio_lightjob_tests { VisReport },
    ]
    editor.compile.kept ++> [
        tests.studio_bake_tests { keep_bake, give_bake },
        tests.studio_lightjob_tests { keep_bake, give_bake },
    ]
    editor.compile.leak ++> tests.studio_convert_tests { find_leak }
    editor.compile.light ++> [
        games.passion.generate { light_job_steps, Lighting, LightJob },
        tests.studio_bake_tests { bake_light },
        tests.studio_compile_tests { bake_light, scene_lamps, BrushOccluder },
        tests.studio_lightjob_tests { bake_light, light_job },
    ]
    editor.compile.live ++> [
        games.passion.generate { Compiling, compile_steps, LiveLevel, Materials, SwatchMaterials },
        games.passion.run { Materials },
        tests.studio_bake_tests { compile_scene, SwatchMaterials, LiveLevel },
        tests.studio_compile_tests {
            compile_scene,
            SwatchMaterials,
            swatch_texture,
            material_hidden,
            level_changes,
            take_changes,
            LiveChanges,
        },
        tests.studio_convert_tests { compile_scene, SwatchMaterials },
        tests.studio_lightjob_tests { compile_scene, SwatchMaterials, LiveLevel },
    ]
    editor.compile.spot ++> tests.studio_spot_tests {
        Cone,
        mangle_aim,
        cone_half,
        spot_cone,
        square_to,
        cone_rim,
        cone_through,
    }
    editor.compile.steps ++> tests.studio_steps_tests {
        recipe_steps,
        step_line,
        number_after,
        place_of_line,
        places_named,
        text_mark,
    }
    editor.document.chords ++> tests.studio_chords_tests {
        chord_parts,
        bind_chord,
        chord_command,
        bound_chords,
        layer_of,
    }
    editor.document.duplicate ++> tests.studio_duplicate_tests { regenerate, with_regenerated }
    editor.document.generate ++> [
        tests.studio_convert_tests { duplicates, image_brushes, with_images },
        tests.studio_duplicator_tests {
            duplicates,
            image_brushes,
            image_sets,
            with_images,
            counted_name,
        },
        tests.studio_faces_tests { with_holes, digs, DIGGER_KEY },
        tests.studio_fanpath_tests { path_spots, image_sets, duplicates },
        tests.studio_instance_tests {
            map_box,
            prefab_placed,
            prefab_change,
            prefab_yaw,
            prefab_turns,
            map_remapped,
            with_prefabs,
        },
        tests.studio_makers_tests { makes, made_brushes, with_makers, MAKER_KEYS },
        tests.studio_prefab_tests { map_box, map_shifted, prefab_overridden, with_prefabs },
        tests.studio_q3map_tests { with_patches },
    ]
    editor.document.liveroll ++> tests.studio_liveroll_tests {
        LiveRoll,
        opponent_words,
        door_words,
        pickup_words,
    }
    editor.document.overlays ++> tests.studio_overlay_tests { brush_kind, kind_tint }
    editor.document.playtest ++> tests.studio_playtest_tests {
        objectives,
        is_key_class,
        is_exit_class,
    }
    editor.document.readout ++> tests.studio_readout_tests {
        resident_megabytes,
        memory_words,
        flash_level,
        graph_places,
        journal_text,
        read_journal,
    }
    editor.document.scene ++> [
        games.passion.generate { Scene, scene_from_map },
        tests.studio_bake_tests { Scene },
        tests.studio_compile_tests { Scene },
        tests.studio_convert_tests { Scene, scene_from_map },
        tests.studio_cornerlock_tests { Scene },
        tests.studio_document_tests {
            Scene,
            scene_of,
            scene_map,
            scene_from_map,
            read_vector,
            write_vector,
            field_number,
            FaceEdit,
        },
        tests.studio_duplicate_tests { Scene, scene_map },
        tests.studio_entities_tests { Scene, Item },
        tests.studio_faces_tests { Scene, FaceEdit, scene_map, scene_from_map },
        tests.studio_grid_tests { Scene },
        tests.studio_lightjob_tests { Scene },
        tests.studio_linear_tests { Scene },
        tests.studio_links_tests { Scene, FaceEdit, scene_map, scene_from_map, planes_meet },
        tests.studio_nest_tests { Scene, Item, scene_map },
        tests.studio_patchskin_tests { Scene },
        tests.studio_paths_tests { Scene },
        tests.studio_q3map_tests { scene_from_map, scene_map },
        tests.studio_select_tests {
            Scene,
            scene_map,
            scene_from_map,
            item_veil,
            item_switched,
            VIEW_KEY,
            LOCK_KEY,
            SKIP_KEY,
        },
        tests.studio_softlock_tests { Scene },
        tests.studio_steps_tests { Scene, scene_map },
        tests.studio_touchup_tests { Scene, Item },
        tests.studio_transform_tests { Scene, Item },
        tests.studio_treedrop_tests { Scene },
        tests.studio_wrapround_tests { Scene, Solid },
    ]
    editor.document.scripting ++> tests.studio_scripting_tests {
        ASK_KINDS,
        json_word,
        scene_json,
        launcher_text,
        asked_words,
        read_asked,
        script_walkers,
        script_classes,
        said_faults,
        starter_script,
        library_text,
    }
    editor.document.settingstable ++> tests.studio_settingstable_tests {
        Setting,
        SUBJECTS,
        settings_table,
        read_setting,
        setting_takes,
        setting_value,
        setting_order,
        colour_parts,
        colour_words,
    }
    editor.document.shelves ++> tests.studio_shelves_tests {
        shelf_name,
        shelf_moved,
        shelf_rows,
        folders_and_files,
    }
    editor.document.thumbs ++> [
        tests.studio_thumbs_tests { sketch_edges, seen_from_corner, line_texels, sketch },
        tests.studio_waveform_tests { waveform },
    ]
    editor.formats.archive ++> [
        games.procgen.writers { crc32_of },
        tests.studio_archive_tests { write_pak, write_zip, crc32_of, folder_children, file_kind },
        tests.studio_ownfiles_tests { folder_children },
        tests.studio_repack_tests {
            write_pak,
            write_zip,
            pak_files,
            zip_files,
            files_with,
            files_without,
            wad_member,
            wad_names,
            wad_lump,
            folder_children,
            lies_in,
        },
    ]
    editor.formats.bspmap ++> tests.studio_convert_tests { bsp_items, level_material }
    editor.formats.image ++> [
        games.procgen.manifest { image_size },
        tests.studio_image_tests { image_size, image_kind },
    ]
    editor.formats.map ++> [
        games.passion.assemble { MapItem },
        games.passion.brushwork { MapItem },
        games.passion.cast { MapItem },
        games.passion.generate { MapItem, MapFile },
        tests.studio_convert_tests { MapItem, MapFile },
        tests.studio_document_tests { read_map, write_map },
        tests.studio_duplicate_tests { MapItem },
        tests.studio_duplicator_tests { MapItem },
        tests.studio_faces_tests { MapItem, read_map, write_map },
        tests.studio_fanpath_tests { MapItem },
        tests.studio_instance_tests { MapItem },
        tests.studio_links_tests { read_map, write_map },
        tests.studio_makers_tests { MapItem },
        tests.studio_map_tests { MapItem, map_tokens, read_map, write_map, map_decimal },
        tests.studio_prefab_tests { MapItem },
        tests.studio_q3map_tests {
            MapItem,
            MapPatch,
            read_map,
            write_map,
            map_materials,
            map_renamed,
        },
        tests.studio_select_tests { read_map, write_map },
        tests.studio_steps_tests { write_map },
    ]
    editor.formats.sound ++> tests.studio_sound_tests {
        Sound,
        sound_facts,
        read_sound,
        sound_at,
        sound_peak,
        sound_normalized,
        write_sound,
        converted_sound,
    }
    editor.formats.texwrite ++> tests.studio_texwrite_tests {
        rgba_halved,
        mip_indices,
        texture_refusal,
        write_wal,
        write_miptex,
        write_wad,
        texture_short,
    }
    editor.formats.wal ++> [
        tests.studio_sound_tests { wal_facts, wal_with, flag_names, flag_named, quake_frames },
        tests.studio_texwrite_tests { wal_facts },
    ]
    editor.geometry.adjoin ++> [
        tests.studio_adjoin_tests { outlines_adjoin, faces_beside, sides_used },
        tests.studio_wrapround_tests { faces_beside },
    ]
    editor.geometry.axes ++> tests.studio_axes_tests {
        world_axes,
        ordered_axes,
        brush_axes,
        facing_axes,
        kept_to_axis,
    }
    editor.geometry.axial ++> tests.studio_axial_tests {
        linear_about,
        linear_along,
        world_ways,
        point_sized,
    }
    editor.geometry.bits ++> tests.studio_bits_tests { bit_names, bit_of, bits_named, bit_table }
    editor.geometry.brush ++> [
        games.passion.brushwork { Side },
        games.passion.cast { Side },
        games.passion.dress { Side, Plane3, classic_mapping },
        games.passion.sculpt { Side },
        tests.studio_adjoin_tests { box_sides, brush_windings, Side, Plane3 },
        tests.studio_axes_tests { box_sides, side_turned },
        tests.studio_bake_tests { box_sides },
        tests.studio_brush_tests {
            Plane3,
            Side,
            plane_through,
            plane_winding,
            clip_winding,
            brush_windings,
            box_sides,
            windings_bounds,
            brush_holds,
            ray_enters_brush,
            winding_area,
            brush_volume,
            classic_axes,
            classic_mapping,
            clip_sides,
            side_turned,
            turned_z,
            cylinder_sides,
            wedge_sides,
        },
        tests.studio_compile_tests { box_sides },
        tests.studio_convert_tests {
            Side,
            box_sides,
            wedge_sides,
            brush_volume,
            brush_windings,
            windings_bounds,
        },
        tests.studio_cornerlock_tests { box_sides },
        tests.studio_csg_tests {
            Side,
            box_sides,
            brush_windings,
            brush_volume,
            brush_holds,
            windings_bounds,
            cylinder_sides,
            wedge_sides,
        },
        tests.studio_document_tests { box_sides, brush_volume, Plane3, Side },
        tests.studio_duplicate_tests { box_sides },
        tests.studio_duplicator_tests {
            Side,
            box_sides,
            brush_volume,
            brush_windings,
            windings_bounds,
        },
        tests.studio_entities_tests { box_sides },
        tests.studio_extrude_tests {
            Side,
            box_sides,
            brush_volume,
            brush_holds,
            brush_windings,
            windings_bounds,
            cylinder_sides,
        },
        tests.studio_faces_tests {
            Side,
            Plane3,
            box_sides,
            brush_volume,
            brush_windings,
            windings_bounds,
            classic_mapping,
            Mapping,
        },
        tests.studio_fanpath_tests { box_sides, brush_volume, brush_windings, windings_bounds },
        tests.studio_grid_tests { box_sides },
        tests.studio_instance_tests { box_sides, brush_windings, windings_bounds },
        tests.studio_integral_tests { Side, Plane3, box_sides, brush_volume, brush_windings },
        tests.studio_layhandle_tests { Plane3, Mapping, classic_mapping },
        tests.studio_lightjob_tests { box_sides },
        tests.studio_linear_tests {
            box_sides,
            brush_volume,
            brush_windings,
            windings_bounds,
            brush_holds,
        },
        tests.studio_links_tests { box_sides, brush_volume, Plane3 },
        tests.studio_makers_tests {
            Side,
            box_sides,
            brush_volume,
            brush_windings,
            windings_bounds,
        },
        tests.studio_map_tests { box_sides, brush_windings, brush_volume, windings_bounds },
        tests.studio_nest_tests { box_sides },
        tests.studio_patch_tests {
            Side,
            brush_volume,
            brush_windings,
            windings_bounds,
            brush_holds,
        },
        tests.studio_patchskin_tests { Mapping },
        tests.studio_prefab_tests { box_sides, brush_windings, windings_bounds },
        tests.studio_primitive_tests {
            Plane3,
            Mapping,
            box_sides,
            brush_windings,
            classic_mapping,
        },
        tests.studio_q3map_tests { Side, Mapping, box_sides, brush_windings },
        tests.studio_select_tests { box_sides },
        tests.studio_shape_tests {
            Side,
            brush_windings,
            brush_volume,
            brush_holds,
            windings_bounds,
        },
        tests.studio_softlock_tests { box_sides },
        tests.studio_steps_tests { box_sides },
        tests.studio_terrain_tests { brush_volume, brush_windings, windings_bounds, brush_holds },
        tests.studio_thumbs_tests { box_sides },
        tests.studio_transform_tests { box_sides, brush_volume },
        tests.studio_treedrop_tests { box_sides },
        tests.studio_wrapround_tests { box_sides, Side, Mapping },
    ]
    editor.geometry.csg ++> [
        tests.studio_csg_tests {
            common_sides,
            carve_sides,
            hollow_sides,
            merged_sides,
            brush_corners,
            brush_edges,
            hull_sides,
            corners_moved,
            joined_pieces,
        },
        tests.studio_shape_tests { common_sides, brush_corners },
        tests.studio_terrain_tests { common_sides },
    ]
    editor.geometry.extrude ++> tests.studio_extrude_tests {
        profile_pieces,
        profile_of,
        sweep_brushes,
        sweep_frame,
        PROFILE_KINDS,
    }
    editor.geometry.faces ++> tests.studio_faces_tests {
        brush_bounded,
        sides_dropped,
        side_flipped,
        cone_on,
        prism_on,
        walls_on,
        outline_width,
    }
    editor.geometry.integral ++> tests.studio_integral_tests {
        faces_astray,
        sides_integral,
        normal_snapped,
        sides_angled,
    }
    editor.geometry.layhandle ++> tests.studio_layhandle_tests {
        lay_arms,
        lay_dragged,
        onto_plane,
        swept_between,
    }
    editor.geometry.linear ++> [
        tests.studio_axial_tests { Linear, linear_turn, linear_size },
        tests.studio_instance_tests { linear_turn },
        tests.studio_linear_tests {
            Linear,
            linear_turn,
            linear_size,
            linear_shear,
            linear_text,
            linear_from,
            point_remapped,
            sides_remapped,
            box_part,
            box_drag,
        },
    ]
    editor.geometry.mapping ++> [
        tests.studio_convert_tests { side_like, mapping_slid, mapping_sized, mapping_spun },
        tests.studio_csg_tests {
            side_like,
            mapping_slid,
            mapping_sized,
            mapping_spun,
            mapping_flat,
            mapping_fitted,
            mapping_plain,
            side_stretched,
            side_spun,
            spun_about,
        },
        tests.studio_faces_tests { mapping_min_fitted, mapping_wrapped, mapping_bad, mapping_same },
        tests.studio_layhandle_tests { mapping_place },
        tests.studio_linear_tests { mapping_place, side_stretched, side_spun },
        tests.studio_patchskin_tests { mapping_through, mapping_place },
        tests.studio_transform_tests { mapping_same },
    ]
    editor.geometry.patch ++> [
        tests.studio_document_tests { patch_points },
        tests.studio_linear_tests { patch_points },
        tests.studio_patch_tests {
            points_text,
            points_from,
            patch_surface,
            patch_brushes,
            patch_points,
            grid_grown,
            grid_shrunk,
            PATCH_KINDS,
        },
        tests.studio_patchskin_tests {
            patch_points,
            patch_brushes,
            patch_surface,
            places_text,
            places_from,
            places_even,
            places_projected_from,
            places_slid,
        },
        tests.studio_transform_tests { patch_points, points_carried, points_reversed },
    ]
    editor.geometry.patchpreview ++> tests.studio_patchpreview_tests {
        lattice_edges,
        patch_takes,
        render_rows,
        collide_rows,
    }
    editor.geometry.primitive ++> tests.studio_primitive_tests {
        primitive_base,
        mapping_of_primitive,
        primitive_of_mapping,
        primitive_place,
    }
    editor.geometry.shapes ++> [
        tests.studio_fanpath_tests { level_fan_brushes, shape_brushes, SHAPE_KINDS },
        tests.studio_shape_tests {
            cone_brushes,
            ball_brushes,
            stair_brushes,
            spiral_brushes,
            arch_brushes,
            pipe_brushes,
            shape_brushes,
            bicone_brushes,
            torus_brushes,
            xtree_brushes,
            cap_brushes,
            corner_brushes,
            column_brushes,
            landing_brushes,
            caulked,
            SHAPE_KINDS,
        },
    ]
    editor.geometry.snapto ++> tests.studio_snapto_tests { loop_inside, loop_thinned, snapped_move }
    editor.geometry.terrain ++> [
        tests.studio_rectlift_tests { flat_heights, lifted, falloff_of },
        tests.studio_terrain_tests {
            terrain_brushes,
            flat_heights,
            heights_text,
            heights_from,
            sculpted,
            heights_image,
            image_heights,
            lifted,
        },
        tests.studio_touchup_tests { heights_from },
    ]
    editor.geometry.thick ++> tests.studio_readout_tests { thick_shifts, line_across, pixel_reach }
    editor.geometry.touchup ++> tests.studio_touchup_tests {
        corner_near,
        cell_at,
        kin_corners,
        kin_cells,
        cell_level,
        cells_corners,
        corners_lifted,
        cells_outline,
    }
    editor.model.assembly ++> tests.studio_assembly_tests {
        standing,
        placed_points,
        clip_frames,
        rule_frames,
        body_model,
        held_model,
    }
    editor.model.bones ++> tests.studio_bones_tests {
        point_swung,
        points_swung,
        points_carried,
        grip_with,
        grip_without,
        grip_share,
        shares_beside,
        bone_distance,
        nearest_bones,
        frames_spread,
        tint_mixed,
        BONE_TINTS,
    }
    editor.model.document ++> [
        games.procgen.bake { ModelDoc },
        games.procgen.characters { ModelDoc, Part, Pose, Tag, HasPart, HasPose, HasTag },
        games.procgen.models { ModelDoc, Part, Pose, Tag, HasPart, HasPose, HasTag },
        tests.studio_meshcut_tests { ModelDoc, Reshape },
        tests.studio_model_tests { ModelDoc, Pose, Tag, Reshape, HasPose, HasTag },
        tests.studio_modelfile_tests { ModelDoc, Reshape },
        tests.studio_modelmarks_tests { ModelDoc, Reshape },
        tests.studio_playback_tests { ModelDoc },
        tests.studio_rig_tests { ModelDoc },
    ]
    editor.model.files ++> [
        games.procgen.bake { write_md2, write_md3 },
        tests.studio_model_tests {
            doc_from_model,
            model_of,
            write_md3,
            md3_limits,
            write_md2,
            md2_limits,
            turned_about,
        },
        tests.studio_modelfile_tests {
            doc_from_model,
            write_mdl,
            mdl_limits,
            palette_indices,
            grey_palette,
            turned_about,
        },
        tests.studio_playback_tests { model_of },
    ]
    editor.model.gltf ++> tests.studio_gltf_tests { json_read, base64_bytes, write_glb, read_gltf }
    editor.model.marks ++> tests.studio_modelmarks_tests {
        MARK_STYLES,
        mark_lines,
        picks_middle,
        handle_tips,
        drag_along,
        drag_kept,
        locked_axes,
        tints_carried,
        tint_word,
        word_tint,
        face_light,
    }
    editor.model.mesh ++> [
        games.procgen.shapes { Mesh },
        tests.studio_gltf_tests { Mesh, mesh_volume, open_edges },
        tests.studio_mesh_tests {
            Mesh,
            mesh_volume,
            open_edges,
            mesh_faults,
            points_of_faces,
            faces_of_points,
            faces_toward,
            mesh_moved,
            mesh_turned,
            mesh_scaled,
            mesh_mirrored,
            mesh_flipped,
            mesh_subdivided,
            mesh_extruded,
            mesh_welded,
            ray_meets,
            face_under,
            point_under,
        },
        tests.studio_meshcut_tests { Mesh, mesh_cut, mesh_volume, open_edges, mesh_faults },
        tests.studio_meshfind_tests { Mesh, mesh_found },
        tests.studio_model_tests { Mesh, mesh_volume, open_edges },
        tests.studio_modelfile_tests { Mesh, mesh_volume },
        tests.studio_modelmarks_tests { Mesh },
        tests.studio_playback_tests { mesh_volume, open_edges },
        tests.studio_rig_tests { Mesh },
        tests.studio_skin_tests { Mesh },
    ]
    editor.model.pattern ++> tests.studio_skinpattern_tests { SKIN_PATTERNS, pattern_covers }
    editor.model.primitives ++> [
        tests.studio_mesh_tests { primitive_mesh, PRIMITIVE_KINDS },
        tests.studio_model_tests { primitive_mesh },
        tests.studio_modelfile_tests { primitive_mesh },
    ]
    editor.model.skin ++> [
        tests.studio_model_tests { places_projected, places_moved },
        tests.studio_modelmarks_tests { skin_filled, skin_dab, skin_colour },
        tests.studio_skin_tests {
            places_box,
            places_moved,
            places_scaled,
            places_turned,
            places_flipped,
            places_projected,
            skin_filled,
            skin_dab,
            place_under,
            skin_tga,
            tga_skin,
        },
    ]
    editor.model.skinpick ++> [
        tests.studio_placeframe_tests {
            place_frame,
            frame_fit,
            place_pixel,
            pixel_place,
            place_at_pixel,
        },
        tests.studio_skinpick_tests { skin_rect, skin_place, place_nearest, triangle_at },
    ]
    editor.model.wavefront ++> tests.studio_mesh_tests { mesh_obj, obj_mesh }
    editor.model.work ++> tests.studio_modelfile_tests { work_text, doc_from_work }
    editor.project ++> tests.studio_project_tests {
        read_project,
        write_project,
        manifest_words,
        manifest_word,
        file_name,
        addon_classes,
        addon_folders,
        addon_label,
    }
    editor.studio ++> launch { attach_studio }
    editor.tools.install ++> launch { studio_tools }
    editor.tools.paths ++> tests.studio_paths_tests { path_of }
    editor.ui.canvas ++> [
        scripts.ui_gallery { ScreenCanvas, Color },
        tests.studio_camera_tests { Rect },
        tests.studio_controls_tests { TraceCanvas, Rect },
        tests.studio_floater_tests { TraceCanvas, Rect, rects_outside, Theme, light_theme },
        tests.studio_flyover_tests { TraceCanvas },
        tests.studio_sash_tests { TraceCanvas },
        tests.studio_treedrop_tests { TraceCanvas },
        tests.ui_tests { TraceCanvas, Rect, ink },
    ]
    editor.ui.controls ++> [
        tests.studio_controls_tests { Combo, TextArea },
        tests.studio_dock_tests { dock_place },
    ]
    editor.ui.input ++> [
        scripts.ui_gallery { UiSource, UiStep, script_click, script_drag },
        tests.studio_controls_tests { UiSource, UiStep, script_click },
        tests.studio_floater_tests { UiSource, script_click, script_drag },
        tests.studio_flyover_tests { UiSource, UiStep },
        tests.studio_sash_tests { UiSource, script_click, script_drag },
        tests.studio_treedrop_tests { UiSource, script_click, script_drag },
        tests.ui_tests { UiInput, UiSource, UiStep, script_click, script_drag },
    ]
    editor.ui.logview ++> tests.studio_logpanel_tests { log_reach, log_window, log_fitted }
    editor.ui.order ++> tests.studio_treedrop_tests { moved_before }
    editor.ui.passage ++> tests.studio_controls_tests {
        row_starts,
        row_of,
        row_span,
        row_line,
        passage_line,
        passage_of,
        combo_matches,
        list_first,
    }
    editor.ui.widget ++> [
        scripts.ui_gallery { Stage },
        tests.studio_controls_tests { Stage },
        tests.studio_floater_tests { Stage },
        tests.studio_flyover_tests { Stage },
        tests.studio_sash_tests { Stage },
        tests.studio_treedrop_tests { Stage },
        tests.ui_tests { Widget, Stage },
    ]
    editor.ui.widgets ++> [
        scripts.ui_gallery {
            Box,
            Label,
            Header,
            Spacer,
            PushButton,
            Check,
            TextField,
            Scroll,
            Splitter,
            TreeView,
            TreeRow,
            Tabs,
            MenuBar,
            MenuItem,
            ViewArea,
        },
        tests.studio_controls_tests { Box },
        tests.studio_floater_tests { Box, PushButton, ViewArea, Floater },
        tests.studio_flyover_tests { Box, PushButton, TextField, ViewArea, TreeView },
        tests.studio_sash_tests { Box, ViewArea, Sash },
        tests.studio_treedrop_tests { Box, TreeView, TreeRow, ViewArea },
        tests.ui_tests {
            Box,
            Label,
            PushButton,
            Check,
            TextField,
            Scroll,
            Splitter,
            TreeView,
            TreeRow,
            Tabs,
            MenuBar,
            MenuItem,
            ViewArea,
            Gallery,
            Tile,
            GraphView,
            GraphNode,
            GraphLink,
            Dropdown,
            Swatch,
            MenuPopup,
            Picture,
            Palette,
            PaletteEntry,
            palette_score,
            Slider,
            Spinner,
            Radio,
            VectorField,
            ColourBars,
            number_words,
        },
    ]
    engine.assets.catalog ++> [
        editor.assets.districts { AssetCatalog },
        editor.assets.materials { AssetCatalog },
        editor.compile.live { AssetCatalog },
        games.deaths { AssetCatalog },
        games.fixtures { AssetCatalog },
        games.items { AssetCatalog },
        games.levels { AssetCatalog },
        games.opponents { AssetCatalog },
        games.passion.sky { AssetCatalog },
        scripts.weapon_smoke { AssetCatalog },
    ]
    engine.assets.content ++> [
        editor.studio { shelf, pack_folder, folders_path, set_folders, keep_folder },
        games.passion.blueprint { archive_paths, game_directory },
        games.passion.essence { game_directory },
        games.procgen.bake { playing, pack_path, assets_root, archive_paths },
        launch { play_pack, pack_start_map },
        scripts.generated_bake { shelf, pack_path },
        scripts.generated_coverage { shelf, pack_path },
        scripts.map_sweep { play_pack },
        scripts.passion_kits { game_directory },
        tests.studio_readout_tests { read_folders, folders_text },
    ]
    engine.assets.generated ++> [
        editor.assets.districts { generated_miptex },
        games.procgen.bake { generated_folder, generated_archive_name, miptex_path },
        launch { set_generated },
    ]
    engine.assets.library ++> [
        games.arena_character { AssetLibrary, ModelAsset },
        games.arenas { AssetLibrary },
        games.botfiles { AssetLibrary },
        games.gibs { AssetLibrary },
        games.hud_art { AssetLibrary },
        games.opponents { AssetLibrary },
        games.procgen.manifest { AssetLibrary },
        scripts.aas_smoke { AssetLibrary },
        scripts.arena_ladder_walkthrough { AssetLibrary },
        scripts.attack_timing_smoke { AssetLibrary },
        scripts.audit_campaigns { AssetLibrary },
        scripts.berserker_render_smoke { AssetLibrary },
        scripts.bot_files_smoke { AssetLibrary },
        scripts.chick_render_smoke { AssetLibrary },
        scripts.cinematic_smoke { AssetLibrary },
        scripts.enemy_roster_smoke { AssetLibrary },
        scripts.gladiator_render_smoke { AssetLibrary },
        scripts.hell_knight_render_smoke { AssetLibrary },
        scripts.hud_icons_smoke { AssetLibrary },
        scripts.infantry_render_smoke { AssetLibrary },
        scripts.model_gpu_smoke { AssetLibrary },
        scripts.model_scene_smoke { AssetLibrary },
        scripts.model_shader_smoke { AssetLibrary, ModelAsset },
        scripts.ogre_render_smoke { AssetLibrary },
        scripts.pain_render_smoke { AssetLibrary },
        scripts.presentation_smoke { AssetLibrary },
        scripts.q2_attack_smoke { AssetLibrary },
        scripts.roster_smoke { AssetLibrary },
        scripts.shoot_door_smoke { AssetLibrary },
        tests.cinematic_tests { AssetLibrary },
        tests.format_compat_tests { AssetLibrary },
    ]
    engine.assets.materials ++> [
        scripts.validate_alias_models { material_name },
        tests.fog_tests { model_materials },
        tests.format_compat_tests { material_name },
        tests.model_material_tests { material_name, model_materials },
    ]
    engine.assets.pak ++> [
        editor.formats.archive { parse_pak },
        games.passion.blueprint { open_pak, PakArchive },
        scripts.alias_models_smoke { open_pak, PakArchive },
        scripts.models_smoke { open_pak, PakArchive },
        scripts.validate_alias_models { open_pak, PakArchive },
        scripts.validate_models { open_pak, PakArchive },
        tests.cinematic_tests { PakArchive, PakEntry },
        tests.phase2_pak_tests { parse_pak, open_pak, HEADER_SIZE, ENTRY_SIZE, NAME_SIZE },
        tests.studio_archive_tests { parse_pak },
        tests.studio_repack_tests { parse_pak },
    ]
    engine.assets.pk3 ++> [
        editor.studio { Pk3Assets },
        games.arena_character { default_texture },
        scripts.alias_models_smoke { Pk3Assets },
        scripts.validate_alias_models { Pk3Assets },
        scripts.validate_patches { Pk3Assets },
        tests.format_compat_tests { Pk3Assets, file_key },
        tests.model_material_tests { Pk3Assets, default_texture },
        tests.phase3_formats_tests { Pk3Assets },
    ]
    engine.audio.feedback ++> [
        scripts.cinematic_smoke { Feedback },
        scripts.speaker_smoke { Feedback, IsMusicStreamPlaying },
        scripts.weapon_audio_smoke { Feedback },
        tests.cinematic_tests { Feedback },
        tests.hand_grenade_tests { q2_client_sound },
        tests.passion_arsenal_tests { named_game, unnamed },
        tests.speaker_tests { sound_falloff },
    ]
    engine.audio.streams ++> tests.cinematic_tests {
        RawStream,
        BackgroundTrack,
        music_path,
        level_music,
        cd_track_names,
    }
    engine.console.cvar ++> [
        editor.studio { Cvar },
        tests.console_shell_tests {
            Cvar,
            CVAR_ARCHIVE,
            CVAR_USER_CREATED,
            cvar_number,
            cvar_number_text,
        },
    ]
    engine.console.shell ++> [
        editor.studio { Shell, quote_command_word },
        editor.ui.controls { quote_command_word },
        editor.ui.widgets { quote_command_word },
        launch { Shell, command_line_text },
        tests.console_bindings_tests { Shell },
        tests.console_shell_tests {
            Shell,
            command_tokens,
            command_line_end,
            name_matches,
            command_line_text,
        },
    ]
    engine.core.app ++> [
        editor.studio { App },
        launch { App, HostCvars },
        scripts.arena_ladder_walkthrough { App },
        scripts.arena_screens_smoke { App },
        scripts.berserker_render_smoke { App },
        scripts.bot_bodies_smoke { App },
        scripts.bot_render_profile { App },
        scripts.campaign_smoke { App },
        scripts.campaign_walkthrough { App },
        scripts.chick_render_smoke { App },
        scripts.chthon_render_smoke { App },
        scripts.cinematic_smoke { App },
        scripts.combat_smoke { App },
        scripts.crouch_smoke { App },
        scripts.door_smoke { App },
        scripts.effects_gallery { App },
        scripts.exits_smoke { App },
        scripts.feedback_render_smoke { App },
        scripts.frame_spike_probe { App },
        scripts.gameplay_smoke { App },
        scripts.gladiator_render_smoke { App },
        scripts.health_smoke { App },
        scripts.hell_knight_render_smoke { App },
        scripts.impact_marks_smoke { App },
        scripts.infantry_render_smoke { App },
        scripts.input_events { App },
        scripts.level_change_leak_probe { App },
        scripts.level_flow_smoke { App },
        scripts.loading_screen_smoke { App },
        scripts.map_sweep { App },
        scripts.menu_smoke { App },
        scripts.muzzle_flash_smoke { App },
        scripts.ogre_render_smoke { App },
        scripts.pain_render_smoke { App },
        scripts.passion_look { App },
        scripts.persistence_smoke { App },
        scripts.pickups_app_smoke { App },
        scripts.platform_smoke { App },
        scripts.player_death_smoke { App },
        scripts.player_feedback_smoke { App },
        scripts.profile_campaign_maps { App },
        scripts.profile_gameplay { App },
        scripts.profile_model_lighting { App, RenderTimes },
        scripts.profile_navigation { App },
        scripts.q2_presentation_smoke { App },
        scripts.render_benchmark { App },
        scripts.swimming_smoke { App },
        scripts.traversal_smoke { App },
        webmain { App },
    ]
    engine.core.campaign ++> [
        scripts.campaign_smoke { Visited, MapState },
        tests.campaign_tests {
            Campaign,
            Remember,
            Recall,
            Visited,
            MapState,
            pack_campaign,
            unpack_campaign,
        },
    ]
    engine.core.cinematic ++> [
        scripts.cinematic_smoke { CinematicPlayer },
        tests.cinematic_tests { CinematicPlayer, open_film },
    ]
    engine.core.clock ++> [
        launch { Clock },
        scripts.arena_ladder_walkthrough { Clock },
        scripts.arena_screens_smoke { Clock },
        scripts.berserker_render_smoke { Clock },
        scripts.bot_bodies_smoke { Clock },
        scripts.bot_render_profile { Clock },
        scripts.campaign_smoke { Clock },
        scripts.campaign_walkthrough { Clock },
        scripts.chick_render_smoke { Clock },
        scripts.chthon_render_smoke { Clock },
        scripts.cinematic_smoke { Clock },
        scripts.combat_smoke { Clock },
        scripts.crouch_smoke { Clock },
        scripts.door_smoke { Clock },
        scripts.effects_gallery { Clock },
        scripts.exits_smoke { Clock },
        scripts.feedback_render_smoke { Clock },
        scripts.frame_spike_probe { Clock },
        scripts.gameplay_smoke { Clock },
        scripts.gladiator_render_smoke { Clock },
        scripts.health_smoke { Clock },
        scripts.hell_knight_render_smoke { Clock },
        scripts.impact_marks_smoke { Clock },
        scripts.infantry_render_smoke { Clock },
        scripts.level_change_leak_probe { Clock },
        scripts.level_flow_smoke { Clock },
        scripts.loading_screen_smoke { Clock },
        scripts.map_sweep { Clock },
        scripts.menu_smoke { Clock },
        scripts.muzzle_flash_smoke { Clock },
        scripts.ogre_render_smoke { Clock },
        scripts.pain_render_smoke { Clock },
        scripts.passion_look { Clock },
        scripts.persistence_smoke { Clock },
        scripts.pickups_app_smoke { Clock },
        scripts.platform_smoke { Clock },
        scripts.player_death_smoke { Clock },
        scripts.player_feedback_smoke { Clock },
        scripts.profile_campaign_maps { Clock },
        scripts.profile_gameplay { Clock },
        scripts.profile_model_lighting { Clock },
        scripts.profile_navigation { Clock },
        scripts.q2_presentation_smoke { Clock },
        scripts.render_benchmark { Clock },
        scripts.swimming_smoke { Clock },
        scripts.traversal_smoke { Clock },
        tests.phase1_tests { Clock },
        tests.render_interpolation_tests { Clock },
    ]
    engine.core.console ++> tests.console_bindings_tests { Console, console_rows, console_visible }
    engine.core.menu ++> [
        editor.studio { game_directory },
        launch { game_directory },
        scripts.aas_smoke { game_directory },
        scripts.area_portal_smoke { game_directory },
        scripts.arena_ladder_walkthrough { game_directory },
        scripts.arena_match_smoke { game_directory },
        scripts.arena_navigation_smoke { game_directory },
        scripts.arena_screens_smoke { game_directory },
        scripts.bot_bodies_smoke { game_directory },
        scripts.bot_combat_smoke { game_directory },
        scripts.bot_files_smoke { game_directory },
        scripts.bot_fire_probe { game_directory },
        scripts.bot_frag_run { game_directory },
        scripts.bot_jump_smoke { game_directory },
        scripts.bot_obstacle_smoke { game_directory },
        scripts.bot_rocket_jump_smoke { game_directory },
        scripts.bot_think_profile { game_directory },
        scripts.bot_travel_smoke { game_directory },
        scripts.bot_travel_types_smoke { game_directory },
        scripts.campaign_flow_smoke { game_directory },
        scripts.campaign_walkthrough { game_directory },
        scripts.chain_audit { LevelMenu, game_directory },
        scripts.cinematic_smoke { game_directory },
        scripts.combat_smoke { game_directory },
        scripts.crouch_smoke { game_directory },
        scripts.door_smoke { game_directory },
        scripts.enemy_roster_smoke { game_directory },
        scripts.engagement_probe { game_directory },
        scripts.exits_smoke { game_directory },
        scripts.flares_smoke { game_directory },
        scripts.fog_smoke { game_directory },
        scripts.frame_spike_probe { game_directory },
        scripts.health_smoke { game_directory },
        scripts.hud_icons_smoke { game_directory },
        scripts.impact_marks_smoke { game_directory },
        scripts.level_change_leak_probe { game_directory },
        scripts.loading_screen_smoke { game_directory },
        scripts.map_sweep { LevelMenu },
        scripts.mechanics_smoke { game_directory },
        scripts.menu_smoke { game_directory },
        scripts.monster_hull_smoke { game_directory },
        scripts.monsters_smoke { game_directory },
        scripts.muzzle_flash_smoke { game_directory },
        scripts.patch_lod_smoke { game_directory },
        scripts.pickups_smoke { game_directory },
        scripts.platform_smoke { game_directory },
        scripts.platform_walk_smoke { game_directory },
        scripts.player_feedback_smoke { game_directory },
        scripts.point_trace_smoke { game_directory },
        scripts.portal_smoke { game_directory },
        scripts.powerups_smoke { game_directory },
        scripts.presentation_smoke { game_directory },
        scripts.profile_campaign_maps { game_directory },
        scripts.profile_gameplay { game_directory },
        scripts.profile_model_lighting { game_directory },
        scripts.projectile_scene_smoke { game_directory },
        scripts.q3dm12_live_player_crash_repro { game_directory },
        scripts.render_benchmark { game_directory },
        scripts.rocket_jump_probe { game_directory },
        scripts.swimming_smoke { game_directory },
        scripts.traversal_smoke { game_directory },
        scripts.turret_smoke { game_directory },
        scripts.validate_collision_index { game_directory },
        scripts.validate_item_clip { game_directory },
        scripts.viewweapon_smoke { game_directory },
        scripts.weapon_switch_smoke { game_directory },
        scripts.world_features_smoke { game_directory },
        tests.content_pack_tests { loose_maps },
        tests.level_menu_tests { map_names, is_q1_level },
    ]
    engine.core.preferences ++> [
        launch { Preferences },
        scripts.menu_smoke { Preferences },
        scripts.persistence_smoke { Preferences },
        tests.console_bindings_tests { Preferences, legacy_settings },
    ]
    engine.core.savegame ++> [
        scripts.chthon_smoke { snapshot, restore },
        scripts.combat_smoke { snapshot, restore, write_save, read_save },
        scripts.finale_smoke { snapshot, restore },
        scripts.menu_smoke { write_save, read_save },
        scripts.pain_render_smoke { snapshot, restore },
        scripts.persistence_smoke { read_save, write_save },
        scripts.rune_smoke { snapshot, restore },
        scripts.train_smoke { snapshot, restore },
        scripts.validate_brush_objects { snapshot, restore },
        scripts.validate_events { snapshot, restore },
        scripts.validate_hazards { snapshot, restore },
        scripts.validate_progress { snapshot, restore },
        scripts.validate_secret_doors { snapshot, restore },
        scripts.validate_trains { snapshot, restore },
        scripts.weapon_smoke { snapshot, restore },
        tests.area_portal_tests { snapshot, restore },
        tests.arena_match_tests { snapshot, restore },
        tests.attack_timing_tests { snapshot, restore },
        tests.brush_object_tests { snapshot, restore },
        tests.campaign_tests { snapshot, restore },
        tests.chick_tests { snapshot, restore },
        tests.chthon_tests { snapshot, restore },
        tests.combat_tests { snapshot, restore },
        tests.door_flag_tests { snapshot, restore },
        tests.enemy_attack_tests { snapshot, restore },
        tests.enemy_pain_tests { snapshot, restore },
        tests.finale_tests { snapshot, restore },
        tests.hand_grenade_tests { snapshot, restore },
        tests.hazard_tests { snapshot, restore },
        tests.hell_knight_tests { snapshot, restore },
        tests.infantry_melee_tests { snapshot, restore },
        tests.item_drop_tests { snapshot, restore },
        tests.map_mechanics_tests { snapshot, restore },
        tests.monster_chase_tests { snapshot, restore },
        tests.monster_sequence_tests { snapshot, restore },
        tests.mover_push_tests { snapshot, restore },
        tests.mover_ramp_tests { snapshot, restore },
        tests.navigation_save_tests { snapshot, restore },
        tests.ogre_attack_tests { snapshot, restore },
        tests.patrol_tests { snapshot, restore },
        tests.powerup_tests { snapshot, restore },
        tests.progress_tests { snapshot, restore },
        tests.q1_roster_tests { snapshot, restore },
        tests.q2_attack_tests { snapshot, restore },
        tests.q2_presentation_tests { snapshot, restore },
        tests.q2_roster_expansion_tests { snapshot, restore },
        tests.q2_roster_tests { snapshot, restore },
        tests.rotation_tests { snapshot, restore },
        tests.rune_tests { snapshot, restore },
        tests.savegame_tags_tests { snapshot, restore },
        tests.savegame_tests { snapshot, restore, values },
        tests.secret_door_tests { snapshot, restore },
        tests.shoot_button_tests { snapshot, restore },
        tests.shoot_door_tests { snapshot, restore },
        tests.signal_tests { snapshot, restore },
        tests.speaker_tests { snapshot, restore },
        tests.train_tests { snapshot, restore },
        tests.weapon_tests { snapshot, restore },
    ]
    engine.core.workbench ++> editor.studio { Workbench, SceneView }
    engine.formats.aas ++> [
        editor.studio {
            Aas,
            TRAVEL_WALK,
            TRAVEL_BARRIERJUMP,
            TRAVEL_JUMP,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_TELEPORT,
            TRAVEL_JUMPPAD,
            TRAVEL_LADDER,
            TRAVEL_SWIM,
            TRAVEL_ELEVATOR,
            aas_bytes,
        },
        editor.tools.camproutes { TRAVEL_WALK, TRAVEL_BARRIERJUMP, TRAVEL_WALKOFFLEDGE },
        games.opponents { parse_aas },
        games.passion.cast { TRAVEL_TELEPORT, TRAVEL_JUMPPAD },
        games.passion.embed { TRAVEL_WALK, TRAVEL_TELEPORT, TRAVEL_ELEVATOR },
        games.passion.sculpt {
            TRAVEL_WALK,
            TRAVEL_BARRIERJUMP,
            TRAVEL_JUMP,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_SWIM,
            TRAVEL_WATERJUMP,
            TRAVEL_TELEPORT,
            TRAVEL_ELEVATOR,
        },
        games.passion.verify { TRAVEL_TELEPORT, TRAVEL_ELEVATOR },
        scripts.aas_smoke {
            parse_aas,
            TFL_DEFAULT,
            TFL_ROCKETJUMP,
            TRAVEL_ROCKETJUMP,
            TRAVEL_FUNCBOB,
            TRAVEL_ELEVATOR,
        },
        scripts.bot_jump_smoke { TRAVEL_JUMP },
        scripts.bot_obstacle_smoke { TFL_DEFAULT },
        scripts.bot_rocket_jump_smoke { TFL_DEFAULT, TFL_ROCKETJUMP, TRAVEL_ROCKETJUMP },
        scripts.bot_travel_types_smoke { TRAVEL_FUNCBOB, TRAVEL_ELEVATOR, TRAVEL_ROCKETJUMP },
        tests.arena_navigation_tests { TRAVEL_WALK },
        tests.bot_ai_tests { TRAVEL_WALK, TFL_DEFAULT, TFL_ROCKETJUMP },
        tests.bot_obstacle_tests { Aas, AREACONTENTS_MOVER, TRAVEL_WALK, TFL_DEFAULT },
        tests.bot_spawn_area_tests { Aas, AasArea, AasReach, AREA_GROUNDED },
        tests.bot_travel_tests {
            Aas,
            AasArea,
            AasReach,
            AREA_GROUNDED,
            AREACONTENTS_LAVA,
            TRAVEL_WALK,
            TRAVEL_SWIM,
            TRAVEL_JUMPPAD,
            TRAVEL_CROUCH,
            PRESENCE_CROUCH,
            TRAVEL_TELEPORT,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_BARRIERJUMP,
            TRAVEL_WATERJUMP,
            TRAVEL_ROCKETJUMP,
            TRAVEL_FUNCBOB,
            TFL_DEFAULT,
            TFL_ROCKETJUMP,
            TFL_LAVA,
        },
        tests.level_graph_support { TRAVEL_WALK, TRAVEL_WALKOFFLEDGE },
        tests.travel_table_tests { Aas, AasArea, AasReach, TRAVEL_WALK, TRAVEL_JUMP },
    ]
    engine.formats.animated ++> [
        editor.assets.entitylook { AnimatedModel },
        editor.assets.models { AnimatedModel },
        editor.assets.playback { AnimatedModel },
        editor.model.assembly { AnimatedModel, AnimatedSurface, AnimationFrame },
        editor.model.files { AnimatedModel, AnimatedSurface, AnimationFrame, ModelTag, TagFrame },
        editor.studio { AnimatedModel, AnimatedSurface, AnimationFrame },
        games.arena_character { AnimatedModel, AnimatedSurface },
        games.opponents { AnimationFrame },
        games.procgen.models { AnimatedModel },
        repros.native_bot_powerup_shells { AnimatedModel },
        scripts.alias_models_smoke { AnimatedModel },
        scripts.model_gpu_smoke { AnimatedModel, AnimatedSurface },
        scripts.projectile_scene_smoke { SHADER_CULL_NONE },
        scripts.validate_models { pose },
        tests.area_portal_tests { AnimatedModel },
        tests.character_tests { ModelTag },
        tests.finale_tests { AnimatedModel },
        tests.gib_tests { AnimatedModel },
        tests.item_drop_tests { AnimatedModel },
        tests.lightfx_render_tests { ModelStage, TexMod, ShaderWave },
        tests.model_gpu_tests {
            AnimatedModel,
            AnimatedSurface,
            AnimationFrame,
            ModelStage,
            Deform,
            ShaderWave,
        },
        tests.model_lighting_tests { frame_normals },
        tests.model_material_tests {
            ModelStage,
            stage_frame,
            SHADER_CULL_FRONT,
            SHADER_CULL_BACK,
            SHADER_CULL_NONE,
        },
        tests.model_tests { pose },
        tests.monster_skin_tests { AnimatedModel },
        tests.player_death_tests { AnimatedModel },
        tests.player_rig_tests { AnimatedModel, TagFrame, ModelTag },
        tests.podium_tests { AnimatedModel },
        tests.portal_tests { AnimatedModel },
        tests.powerup_tests { AnimatedModel },
        tests.render_interpolation_tests { AnimatedModel },
        tests.studio_assembly_tests {
            AnimatedModel,
            AnimatedSurface,
            AnimationFrame,
            ModelTag,
            TagFrame,
        },
        tests.studio_entitylook_tests { AnimatedModel },
        tests.studio_playback_tests { AnimatedModel, AnimatedSurface },
        tests.visual_tests { AnimatedModel },
        tests.world_mesh_tests { ModelStage, TexMod, ShaderWave },
    ]
    engine.formats.anorms ++> [
        editor.model.files { quake_vertex_normal },
        games.procgen.models { quake_vertex_normal },
        tests.model_lighting_tests { quake_vertex_normal },
        tests.particle_field_tests { quake_vertex_normal },
    ]
    engine.formats.botconfig ++> [
        games.botfiles {
            WeightConfig,
            ItemInfo,
            ChatMessage,
            read_weight_config,
            read_item_config,
            read_weapon_names,
            read_initial_chat,
            chat_in_file,
            read_random_strings,
            ReplyChat,
            SynonymList,
            MatchTemplate,
            read_reply_chats,
            read_synonyms,
            read_match_templates,
        },
        scripts.bot_files_smoke { WeightDice },
        tests.arena_navigation_tests { ItemInfo },
        tests.bot_ai_tests {
            ItemInfo,
            WeightDice,
            MatchPiece,
            MatchTemplate,
            read_weight_config,
            read_initial_chat,
            read_reply_chats,
        },
        tests.bot_obstacle_tests { ItemInfo },
        tests.bot_script_tests {
            WeightDice,
            read_weight_config,
            read_item_config,
            read_weapon_names,
            read_initial_chat,
            chat_in_file,
            read_random_strings,
            read_synonyms,
            read_match_templates,
            read_reply_chats,
            RCKFL_AND,
            RCKFL_NOT,
            RCKFL_NAME,
            RCKFL_VARIABLES,
            MAX_INVENTORYVALUE,
        },
        tests.bot_tactics_tests { read_weight_config },
    ]
    engine.formats.botscript ++> [
        games.botfiles { ScriptToken, precompile, script_includes },
        tests.bot_ai_tests { precompile },
        tests.bot_script_tests {
            precompile,
            script_includes,
            lex_script,
            TT_STRING,
            TT_NUMBER,
            TT_NAME,
        },
        tests.bot_tactics_tests { precompile },
    ]
    engine.formats.brush_collision ++> [
        editor.studio { refresh_world_hulls },
        tests.brush_collision_tests { build_brush_collision },
        tests.movement_profile_tests { build_brush_collision },
        tests.patch_collision_tests { build_brush_collision },
        tests.point_trace_tests { build_brush_collision },
        tests.studio_compile_tests { build_brush_collision, refresh_world_hulls },
        tests.traversal_tests { build_brush_collision },
        tests.trigger_tests { build_brush_collision },
    ]
    engine.formats.bsp ++> [
        editor.assets.districts { Texture },
        editor.assets.explorer { Texture },
        editor.assets.materials { Texture },
        editor.assets.models { Texture },
        editor.compile.bake { Bsp, Leaf, Branch, Plane, AreaLink },
        editor.compile.kept { Leaf, Branch, Plane, AreaLink },
        editor.compile.light { Texture },
        editor.compile.live { Bsp, Face, Brush, Plane, Leaf, Model, MapEntity, Texture },
        editor.document.scene { MapEntity, entity_text },
        editor.formats.bspmap { Bsp, Face },
        editor.studio { Model, Bsp, MapEntity, Texture },
        editor.tools.host { Texture },
        editor.tools.moving { Texture },
        games.arena_character { Texture },
        games.hud_art { Texture },
        games.levels { Bsp },
        games.opponents { MapEntity },
        games.passion.blueprint { Bsp },
        games.passion.sky { Texture },
        games.procgen.manifest { i32_at },
        scripts.alias_models_smoke { Texture },
        scripts.area_portal_smoke { model_bounds, mover_origin },
        scripts.audit_campaigns { i32_at, require_range, parse_entities },
        scripts.door_smoke { model_bounds },
        scripts.model_gpu_smoke { FogVolume },
        scripts.passion_kits { Bsp, Face },
        scripts.shoot_door_smoke { i32_at, parse_entities },
        scripts.validate_movement { Face },
        scripts.validate_triggers { model_bounds },
        tests.area_portal_tests { Bsp, MapEntity, AreaLink, Leaf, Model },
        tests.bot_ai_tests { MapEntity, Bsp },
        tests.bot_obstacle_tests { Bsp, Model, MapEntity },
        tests.brush_collision_tests { Bsp, Brush, Plane, Model, MapEntity },
        tests.button_tests { MapEntity },
        tests.campaign_flow_tests { MapEntity },
        tests.campaign_tests { MapEntity },
        tests.cinematic_tests { Bsp, MapEntity },
        tests.clock_tests { Bsp, Face },
        tests.curve_tests { Face },
        tests.door_support { Bsp, Face, Model, MapEntity },
        tests.door_tests { MapEntity },
        tests.exit_tests { MapEntity },
        tests.finale_tests { MapEntity },
        tests.flare_tests { FlareSurface, FogVolume, Bsp },
        tests.fog_tests { FogVolume },
        tests.hearing_tests { Bsp, MapEntity, AreaLink, Leaf, Model },
        tests.impact_tests { Face, Texture },
        tests.lightstyle_tests { Bsp, MapEntity },
        tests.liquid_tests { Bsp, Model, Leaf, Brush, Plane },
        tests.loose_ends_tests { Texture, Face },
        tests.map_mechanics_tests { Bsp, MapEntity },
        tests.model_gpu_tests { Texture },
        tests.model_lighting_tests { Bsp, Face, TexInfo },
        tests.model_material_tests { Texture },
        tests.movement_profile_tests { Bsp, Model, Brush, Plane },
        tests.mover_push_tests { Bsp, Face, Model, MapEntity },
        tests.patch_collision_tests { Bsp, Face, Texture, Model, MapEntity },
        tests.phase2_bsp_tests { parse_entities, decode_pvs },
        tests.phase2_level_tests { Bsp, Model, Leaf },
        tests.phase3_formats_tests { Bsp, Face, Leaf, Model },
        tests.podium_tests { Bsp, Model, MapEntity },
        tests.point_trace_tests { Bsp, Branch, Leaf, Model, Plane, MapEntity },
        tests.portal_tests { Bsp, Face, MapEntity },
        tests.progress_tests { MapEntity },
        tests.q1_mover_bounds_tests { Bsp, Model, Plane, Branch, MapEntity },
        tests.q2_presentation_tests { Bsp, parse_entities },
        tests.render_interpolation_tests { Face },
        tests.rotation_tests { Bsp, Face, Model, MapEntity },
        tests.savegame_tests { Bsp, Model },
        tests.signal_tests { MapEntity },
        tests.spawn_filter_tests { Bsp, MapEntity, Model, Leaf },
        tests.speaker_tests { Bsp, MapEntity },
        tests.studio_document_tests { parse_entities, entity_text },
        tests.train_support { MapEntity },
        tests.traversal_tests { MapEntity },
        tests.trigger_support { Brush, Plane, Model, MapEntity },
        tests.trigger_tests { MapEntity },
        tests.turret_tests { Bsp },
        tests.world_mesh_tests { Face, TexInfo },
    ]
    engine.formats.film ++> [
        editor.assets.explorer { Film },
        games.procgen.film { Film, FilmPicture },
        tests.cinematic_tests { Film },
    ]
    engine.formats.numbers ++> [
        games.fixtures { atof, atoi },
        games.items { atof, atoi },
        games.opponents { atof, atoi },
        games.passion.sky { atof },
    ]
    engine.formats.q1.bsp ++> [
        editor.assets.districts { parse_bsp },
        editor.assets.materials { parse_bsp },
        games.passion.blueprint { parse_bsp },
        games.procgen.manifest { parse_textures },
        tests.format_compat_tests { bsp29_child },
        tests.phase2_bsp_tests { parse_bsp },
        tests.q1_collision_format_tests { parse_bsp },
    ]
    engine.formats.q1.collision ++> [
        tests.point_trace_tests { build_collision },
        tests.q1_mover_bounds_tests { build_collision },
    ]
    engine.formats.q1.item_model ++> tests.model_lighting_tests {
        item_light_at,
        ItemFaceBake,
        pack_item_faces,
        ITEM_BAKE_BORDER,
    }
    engine.formats.q1.model ++> [
        editor.studio { parse_mdl },
        games.procgen.models { parse_mdl },
        scripts.alias_models_smoke { parse_mdl },
        scripts.validate_alias_models { parse_mdl },
        tests.model_lighting_tests { parse_mdl },
        tests.model_tests { parse_mdl },
        tests.studio_modelfile_tests { parse_mdl },
    ]
    engine.formats.q1.sprite ++> [
        editor.assets.explorer { parse_spr },
        games.procgen.manifest { parse_spr },
    ]
    engine.formats.q1.wad ++> [
        editor.assets.explorer { indexed_rgba },
        editor.formats.archive { wad_lumps },
        games.hud_art { wad_pictures, lump_picture },
        games.procgen.manifest { wad_lumps },
        tests.lightstyle_tests { wad_lumps, wad_pictures },
        tests.studio_texwrite_tests { wad_lumps },
    ]
    engine.formats.q2.bsp ++> [
        editor.assets.districts { parse_wal },
        games.passion.sky { worldspawn_fields },
        games.procgen.manifest { texture_names },
        tests.phase3_formats_tests { parse_wal, parse_q2 },
        tests.studio_sound_tests { parse_wal },
    ]
    engine.formats.q2.cin ++> [
        editor.assets.explorer { open_cin, cinematic_rgba },
        tests.cinematic_tests { open_cin, huff1_tree, huff1_decompress, cinematic_rgba },
    ]
    engine.formats.q2.model ++> [
        editor.assets.explorer { parse_pcx },
        editor.assets.materials { parse_pcx },
        editor.studio { parse_md2 },
        games.hud_art { parse_pcx },
        games.procgen.models { parse_md2 },
        scripts.models_smoke { parse_md2, parse_pcx },
        scripts.validate_models { parse_md2, parse_pcx },
        tests.model_lighting_tests { parse_md2 },
        tests.model_tests { parse_md2, parse_pcx },
        tests.studio_model_tests { parse_md2 },
    ]
    engine.formats.q2.sprite ++> [
        editor.assets.explorer { parse_sp2 },
        games.procgen.manifest { parse_sp2 },
        tests.model_tests { parse_sp2 },
    ]
    engine.formats.q3.bsp ++> [
        scripts.validate_patches { parse_q3 },
        tests.curve_tests { tessellate },
        tests.patch_collision_tests { tessellate },
        tests.phase3_formats_tests { tessellate, parse_q3 },
    ]
    engine.formats.q3.curve ++> [
        editor.geometry.patchpreview { Vertex, subdivide_patch, CURVE_SUBDIVISIONS },
        tests.curve_tests {
            Vertex,
            CurveGrid,
            subdivide_patch,
            stitch_patches,
            stitch_all_patches,
            fix_all_shared_lod_errors,
            make_mesh_normals,
            curve_error,
            CURVE_SUBDIVISIONS,
        },
        tests.patch_collision_tests { Vertex },
        tests.phase3_formats_tests { Vertex },
    ]
    engine.formats.q3.model ++> [
        editor.studio { parse_md3 },
        games.arena_character { parse_md3 },
        games.procgen.models { parse_md3 },
        scripts.alias_models_smoke { parse_md3 },
        scripts.validate_alias_models { parse_md3 },
        tests.format_compat_tests { parse_md3 },
        tests.model_tests { parse_md3 },
        tests.studio_model_tests { parse_md3 },
    ]
    engine.formats.q3.roq ++> [
        editor.assets.explorer { open_roq },
        tests.cinematic_tests { open_roq, RoqDecoder },
    ]
    engine.formats.sprite ++> [
        games.weapons { EffectRule, effect_game },
        tests.effect_quads_tests { SpriteFrame },
        tests.shadow_tests { SpriteFrame },
    ]
    engine.formats.wav ++> [
        editor.assets.explorer { parse_wav_pcm },
        editor.formats.sound { parse_wav_pcm },
        editor.studio { parse_wav_pcm },
        tests.cinematic_tests { parse_wav_pcm },
        tests.studio_sound_tests { parse_wav_pcm },
    ]
    engine.input.input ++> [
        editor.studio { _capture, _release, mouse_captured },
        scripts.campaign_walkthrough { Intent },
        scripts.cinematic_smoke { Intent },
        scripts.exits_smoke { Intent },
        scripts.gameplay_smoke { _capture, _release },
        scripts.level_flow_smoke { Intent },
        scripts.menu_smoke { mouse_captured, _capture },
        scripts.player_death_smoke { _capture, _release },
        scripts.q2_presentation_smoke { Intent },
        tests.console_bindings_tests { Controls },
    ]
    engine.input.keys ++> [
        editor.document.chords { Keyboard, BoundKeys },
        editor.studio { Keyboard },
        tests.console_bindings_tests { Keyboard, key_event_commands, key_canonical_name },
        tests.q2_presentation_tests { Keyboard, BoundKeys },
        tests.studio_chords_tests { Keyboard },
    ]
    engine.level.budget ++> [
        games.passion.assemble { foe_stats, BUDGET_EXPOSURE },
        games.passion.cast { stage_budget, foe_stats, ammo_damage },
        games.passion.essence { budget_route, start_kit },
        games.passion.generate { budget_route, start_kit },
        games.passion.prefab { foe_stats },
        tests.level_graph_tests { budget_route, start_kit },
    ]
    engine.level.extract ++> [
        editor.studio { ReadOptions, read_level_graph },
        games.passion.essence { read_level_graph },
        games.passion.generate { read_level_graph },
    ]
    engine.level.graph ++> [
        editor.studio {
            LevelGraph,
            Place as LevelPlace,
            Move,
            graph_places as level_places,
            graph_gates,
            graph_openers,
            opener_places,
        },
        games.levels { read_graph },
        games.passion.blueprint { LevelGraph, Move, graph_places, graph_gates, barred_places },
        games.passion.cast {
            LevelGraph,
            Move,
            Opener,
            graph_places,
            graph_gates,
            graph_openers,
            graph_things,
            thing_place,
            opener_places,
            barred_places,
        },
        games.passion.derive {
            LevelGraph,
            Place,
            Move,
            graph_places,
            graph_gates,
            graph_openers,
            opener_places,
        },
        games.passion.embed {
            LevelGraph,
            Place,
            Move,
            Thing,
            Holds,
            Guards,
            Offers,
            Contains,
            StandsIn,
            graph_places,
            graph_gates,
            graph_openers,
            graph_things,
            opener_places,
            barred_places,
            thing_place,
        },
        games.passion.essence { LevelGraph, write_graph, read_graph },
        games.passion.generate { LevelGraph, Move, graph_places },
        games.passion.sculpt { LevelGraph, Place, Move, graph_places, graph_gates },
        games.passion.transform {
            LevelGraph,
            Move,
            DoneFrom,
            graph_text,
            graph_from_text,
            graph_places,
            graph_gates,
            graph_openers,
            graph_things,
            opener_places,
        },
        games.passion.verify { LevelGraph, Place, Move, graph_places },
        scripts.passion_forge { write_graph },
        tests.level_graph_support {
            LevelGraph,
            Place,
            Move,
            Gate,
            Opener,
            Thing,
            Holds,
            Guards,
            Bars,
            Offers,
            DoneFrom,
            Contains,
            StandsIn,
        },
        tests.level_graph_tests {
            LevelGraph,
            graph_text,
            graph_from_text,
            graph_places,
            graph_gates,
            graph_openers,
            graph_things,
            opener_places,
        },
    ]
    engine.level.guide ++> [
        games.levels { guide_level },
        games.passion.generate { guide_level },
    ]
    engine.level.prove ++> [
        editor.studio { Proof, prove_level, explain_proof },
        games.passion.cast { search_of, reach_states },
        games.passion.embed { prove_level },
        games.passion.essence { prove_level, prune_traps },
        games.passion.generate { prove_level, explain_proof, prune_traps },
        games.passion.transform { prove, prove_level },
        scripts.level_proof { prove_level, explain_proof },
        tests.level_graph_tests { prove, prove_level, prune_traps },
    ]
    engine.level.routes ++> [
        editor.studio { graph_aas, route_time },
        editor.tools.camproutes { Leg, route_legs, legs_count },
        games.opponents { graph_aas, graph_from_aas },
    ]
    engine.level.solve ++> tests.level_graph_tests { Solver, MoveStep }
    engine.math.aabb ++> [
        games.dev.arena { AABB },
        games.passion.embed { AABB },
        games.passion.sculpt { AABB },
        games.passion.transform { AABB },
        repros.native_bot_powerup_shells { AABB },
        scripts.model_scene_smoke { AABB },
        scripts.swim_support { AABB },
        tests.area_portal_tests { AABB },
        tests.bot_obstacle_tests { AABB },
        tests.bot_travel_tests { AABB },
        tests.chthon_tests { AABB },
        tests.door_tests { AABB },
        tests.gib_tests { AABB },
        tests.hearing_tests { AABB },
        tests.impact_tests { AABB },
        tests.item_drop_tests { AABB },
        tests.level_graph_support { AABB },
        tests.level_teardown_tests { AABB },
        tests.model_lighting_tests { AABB },
        tests.monster_chase_tests { AABB },
        tests.monster_move_tests { AABB },
        tests.patch_collision_tests { AABB },
        tests.phase1_tests { AABB },
        tests.phase2_level_tests { AABB },
        tests.phase3_formats_tests { AABB },
        tests.pickup_tests { AABB },
        tests.player_death_tests { AABB },
        tests.player_rig_tests { AABB },
        tests.podium_tests { AABB },
        tests.powerup_tests { AABB },
        tests.render_interpolation_tests { AABB },
        tests.savegame_tests { AABB },
        tests.studio_liveroll_tests { AABB },
        tests.visual_tests { AABB },
    ]
    engine.math.interpolation ++> [
        tests.effect_quads_tests { TickBlend },
        tests.render_interpolation_tests { TickPose, TickBlend, lerp_radians },
        tests.shadow_tests { TickBlend },
    ]
    engine.math.orientation ++> [
        editor.model.assembly { Basis },
        scripts.model_gpu_smoke { model_basis },
        tests.character_tests { Basis },
        tests.orientation_tests { model_basis },
        tests.render_interpolation_tests { blend_basis, model_basis },
        tests.rotation_tests { quake_basis },
        tests.world_mesh_tests { quake_basis },
    ]
    engine.math.vec3 ++> [
        editor.assets.entitylook { Vec3 },
        editor.assets.models { Vec3 },
        editor.assets.playback { Vec3 },
        editor.camera { Vec3, forward_from, right_from },
        editor.compile.bake { Vec3 },
        editor.compile.cull { Vec3 },
        editor.compile.kept { Vec3 },
        editor.compile.leak { Vec3 },
        editor.compile.light { Vec3 },
        editor.compile.live { Vec3 },
        editor.compile.spot { Vec3 },
        editor.document.generate { Vec3 },
        editor.document.scene { Vec3 },
        editor.document.thumbs { Vec3 },
        editor.formats.bspmap { Vec3 },
        editor.formats.map { Vec3 },
        editor.geometry.adjoin { Vec3 },
        editor.geometry.axes { Vec3 },
        editor.geometry.axial { Vec3 },
        editor.geometry.brush { Vec3 },
        editor.geometry.csg { Vec3 },
        editor.geometry.extrude { Vec3 },
        editor.geometry.faces { Vec3 },
        editor.geometry.integral { Vec3 },
        editor.geometry.layhandle { Vec3 },
        editor.geometry.linear { Vec3 },
        editor.geometry.mapping { Vec3 },
        editor.geometry.patch { Vec3 },
        editor.geometry.patchpreview { Vec3 },
        editor.geometry.primitive { Vec3 },
        editor.geometry.shapes { Vec3 },
        editor.geometry.snapto { Vec3 },
        editor.geometry.terrain { Vec3 },
        editor.geometry.thick { Vec3 },
        editor.geometry.touchup { Vec3 },
        editor.model.assembly { Vec3 },
        editor.model.bones { Vec3 },
        editor.model.document { Vec3 },
        editor.model.files { Vec3 },
        editor.model.gltf { Vec3 },
        editor.model.marks { Vec3 },
        editor.model.mesh { Vec3 },
        editor.model.primitives { Vec3 },
        editor.model.skin { Vec3 },
        editor.model.wavefront { Vec3 },
        editor.model.work { Vec3 },
        editor.studio { Vec3, forward_from, right_from },
        editor.tools.camproutes { Vec3 },
        editor.tools.host { Vec3 },
        editor.tools.paths { Vec3 },
        editor.tools.starter { Vec3 },
        games.arena_character { Vec3 },
        games.dev.arena { Vec3 },
        games.enemies { Vec3 },
        games.fixtures { Vec3 },
        games.items { Vec3 },
        games.opponents { Vec3 },
        games.passion.blueprint { Vec3 },
        games.passion.brushwork { Vec3 },
        games.passion.cast { Vec3 },
        games.passion.derive { Vec3 },
        games.passion.dress { Vec3 },
        games.passion.embed { Vec3 },
        games.passion.generate { Vec3 },
        games.passion.massing { Vec3 },
        games.passion.prefab { Vec3 },
        games.passion.sculpt { Vec3 },
        games.passion.sky { Vec3 },
        games.passion.transform { Vec3 },
        games.passion.verify { Vec3 },
        games.procgen.characters { Vec3 },
        games.procgen.models { Vec3 },
        games.procgen.sculpt { Vec3 },
        games.procgen.shapes { Vec3 },
        games.weapons { Vec3 },
        repros.native_bot_powerup_shells { Vec3 },
        scripts.aas_smoke { Vec3 },
        scripts.alias_models_smoke { Vec3 },
        scripts.area_portal_smoke { Vec3 },
        scripts.arena_ladder_walkthrough { Vec3 },
        scripts.arena_match_smoke { Vec3 },
        scripts.arena_navigation_smoke { Vec3 },
        scripts.arena_screens_smoke { Vec3 },
        scripts.attack_timing_smoke { Vec3 },
        scripts.berserker_render_smoke { Vec3 },
        scripts.bot_bodies_smoke { Vec3 },
        scripts.bot_combat_smoke { Vec3 },
        scripts.bot_fire_probe { Vec3 },
        scripts.bot_frag_run { Vec3 },
        scripts.bot_jump_smoke { Vec3 },
        scripts.bot_obstacle_smoke { Vec3 },
        scripts.bot_rocket_jump_smoke { Vec3 },
        scripts.bot_think_profile { Vec3 },
        scripts.bot_travel_smoke { Vec3 },
        scripts.bot_travel_types_smoke { Vec3 },
        scripts.campaign_flow_smoke { Vec3 },
        scripts.campaign_smoke { Vec3 },
        scripts.campaign_walkthrough { Vec3 },
        scripts.chick_render_smoke { Vec3 },
        scripts.chthon_render_smoke { Vec3 },
        scripts.chthon_smoke { Vec3 },
        scripts.combat_smoke { Vec3 },
        scripts.crouch_smoke { Vec3 },
        scripts.door_smoke { Vec3 },
        scripts.effects_gallery { Vec3, forward_from, right_from },
        scripts.enemy_mover_smoke { Vec3 },
        scripts.enemy_stance_smoke { Vec3 },
        scripts.engagement_probe { Vec3 },
        scripts.feedback_render_smoke { Vec3 },
        scripts.finale_smoke { Vec3 },
        scripts.flares_smoke { Vec3, forward_from },
        scripts.fog_smoke { Vec3, forward_from },
        scripts.gladiator_render_smoke { Vec3 },
        scripts.gpu_smoke { Vec3 },
        scripts.hell_knight_render_smoke { Vec3 },
        scripts.hud_icons_smoke { Vec3 },
        scripts.impact_marks_smoke { Vec3, forward_from },
        scripts.infantry_render_smoke { Vec3 },
        scripts.level_flow_smoke { Vec3 },
        scripts.mechanics_smoke { Vec3 },
        scripts.model_gpu_smoke { Vec3 },
        scripts.model_scene_smoke { Vec3 },
        scripts.model_shader_smoke { Vec3 },
        scripts.models_smoke { Vec3 },
        scripts.monster_hull_smoke { Vec3 },
        scripts.monsters_smoke { Vec3 },
        scripts.mover_flags_smoke { Vec3 },
        scripts.muzzle_flash_smoke { Vec3 },
        scripts.navigation_smoke { Vec3 },
        scripts.ogre_render_smoke { Vec3 },
        scripts.pain_render_smoke { Vec3 },
        scripts.passion_kits { Vec3 },
        scripts.passion_look { Vec3 },
        scripts.patch_lod_smoke { Vec3, forward_from },
        scripts.pickups_app_smoke { Vec3 },
        scripts.pickups_smoke { Vec3 },
        scripts.platform_smoke { Vec3 },
        scripts.platform_walk_smoke { Vec3 },
        scripts.player_death_smoke { Vec3 },
        scripts.player_feedback_smoke { Vec3, forward_from },
        scripts.point_trace_smoke { Vec3 },
        scripts.portal_smoke { Vec3, forward_from },
        scripts.powerups_smoke { Vec3 },
        scripts.profile_campaign_maps { Vec3 },
        scripts.projectile_scene_smoke { Vec3 },
        scripts.q2_attack_smoke { Vec3 },
        scripts.q3dm12_live_player_crash_repro { Vec3 },
        scripts.render_benchmark { Vec3, forward_from, right_from },
        scripts.rocket_jump_probe { Vec3 },
        scripts.shoot_door_smoke { Vec3 },
        scripts.swim_support { Vec3 },
        scripts.train_smoke { Vec3 },
        scripts.traversal_smoke { Vec3 },
        scripts.turret_smoke { Vec3 },
        scripts.validate_brush_objects { Vec3 },
        scripts.validate_buttons { Vec3 },
        scripts.validate_collision_index { Vec3 },
        scripts.validate_doors { Vec3 },
        scripts.validate_hazards { Vec3 },
        scripts.validate_item_clip { Vec3 },
        scripts.validate_ladders { Vec3 },
        scripts.validate_monster_clip { Vec3 },
        scripts.validate_movement { Vec3 },
        scripts.validate_platforms { Vec3 },
        scripts.validate_swimming { Vec3 },
        scripts.validate_traversal { Vec3 },
        scripts.validate_triggers { Vec3 },
        scripts.weapon_smoke { Vec3 },
        scripts.world_features_smoke { Vec3, forward_from },
        tests.actor_body_integration_tests { Vec3 },
        tests.area_portal_tests { Vec3 },
        tests.arena_contact_index_tests { Vec3 },
        tests.arena_jump_movement_tests { Vec3 },
        tests.arena_match_tests { Vec3 },
        tests.arena_navigation_tests { Vec3 },
        tests.attack_timing_tests { Vec3 },
        tests.bot_ai_tests { Vec3 },
        tests.bot_obstacle_tests { Vec3 },
        tests.bot_spawn_area_tests { Vec3 },
        tests.bot_tactics_tests { Vec3 },
        tests.bot_travel_tests { Vec3 },
        tests.brush_collision_tests { Vec3 },
        tests.brush_object_tests { Vec3 },
        tests.button_tests { Vec3 },
        tests.campaign_flow_tests { Vec3 },
        tests.campaign_tests { Vec3 },
        tests.character_tests { Vec3 },
        tests.chick_tests { Vec3 },
        tests.chthon_tests { Vec3 },
        tests.clock_tests { Vec3 },
        tests.collision_tests { Vec3 },
        tests.combat_tests { Vec3 },
        tests.crouch_tests { Vec3 },
        tests.curve_tests { Vec3 },
        tests.dodge_tests { Vec3 },
        tests.door_flag_tests { Vec3 },
        tests.door_support { Vec3 },
        tests.door_tests { Vec3 },
        tests.effect_quads_tests { Vec3 },
        tests.enemy_aim_tests { Vec3 },
        tests.enemy_attack_tests { Vec3 },
        tests.enemy_door_tests { Vec3 },
        tests.enemy_pain_tests { Vec3 },
        tests.enemy_sound_tests { Vec3 },
        tests.enemy_stance_tests { Vec3 },
        tests.exit_tests { Vec3 },
        tests.feedback_tests { Vec3 },
        tests.finale_tests { Vec3 },
        tests.flare_tests { Vec3 },
        tests.fog_tests { Vec3 },
        tests.gib_tests { Vec3 },
        tests.hand_grenade_tests { Vec3 },
        tests.hazard_tests { Vec3 },
        tests.hearing_tests { Vec3 },
        tests.hell_knight_tests { Vec3 },
        tests.idle_work_tests { Vec3 },
        tests.impact_tests { Vec3 },
        tests.infantry_melee_tests { Vec3 },
        tests.infighting_tests { Vec3 },
        tests.item_drop_tests { Vec3 },
        tests.level_graph_support { Vec3 },
        tests.level_graph_tests { Vec3 },
        tests.level_teardown_tests { Vec3 },
        tests.lightfx_render_tests { Vec3 },
        tests.lighting_tests { Vec3 },
        tests.liquid_tests { Vec3 },
        tests.loose_ends_tests { Vec3 },
        tests.map_mechanics_tests { Vec3 },
        tests.model_gpu_tests { Vec3 },
        tests.model_lighting_tests { Vec3 },
        tests.monster_chase_tests { Vec3 },
        tests.monster_gait_tests { Vec3 },
        tests.monster_hull_tests { Vec3 },
        tests.monster_move_tests { Vec3 },
        tests.monster_sequence_tests { Vec3 },
        tests.monster_skin_tests { Vec3 },
        tests.monster_tactics_tests { Vec3 },
        tests.movement_profile_tests { Vec3 },
        tests.mover_push_tests { Vec3 },
        tests.mover_ramp_tests { Vec3 },
        tests.navigation_budget_tests { Vec3 },
        tests.navigation_hull_tests { Vec3 },
        tests.navigation_jump_tests { Vec3 },
        tests.navigation_revision_tests { Vec3 },
        tests.navigation_save_tests { Vec3 },
        tests.navigation_tests { Vec3 },
        tests.ogre_attack_tests { Vec3 },
        tests.orientation_tests { Vec3 },
        tests.particle_field_tests { Vec3 },
        tests.patch_collision_tests { Vec3 },
        tests.patrol_tests { Vec3 },
        tests.phase1_tests { Vec3, forward_from },
        tests.phase2_level_tests { Vec3 },
        tests.phase3_formats_tests { Vec3 },
        tests.pickup_tests { Vec3 },
        tests.platform_tests { Vec3 },
        tests.player_death_tests { Vec3 },
        tests.player_feedback_tests { Vec3 },
        tests.player_rig_tests { Vec3 },
        tests.podium_tests { Vec3 },
        tests.point_trace_tests { Vec3 },
        tests.portal_tests { Vec3 },
        tests.powerup_tests { Vec3 },
        tests.q1_mover_bounds_tests { Vec3 },
        tests.q1_roster_tests { Vec3 },
        tests.q2_attack_tests { Vec3, forward_from, right_from },
        tests.q2_roster_expansion_tests { Vec3 },
        tests.q2_roster_tests { Vec3 },
        tests.render_culling_tests { Vec3 },
        tests.render_interpolation_tests { Vec3 },
        tests.rotation_tests { Vec3 },
        tests.rune_tests { Vec3 },
        tests.savegame_tags_tests { Vec3 },
        tests.savegame_tests { Vec3 },
        tests.secret_door_tests { Vec3 },
        tests.shadow_tests { Vec3 },
        tests.shoot_button_tests { Vec3 },
        tests.shoot_door_tests { Vec3 },
        tests.spawn_filter_tests { Vec3 },
        tests.step_view_tests { Vec3 },
        tests.studio_adjoin_tests { Vec3 },
        tests.studio_assembly_tests { Vec3 },
        tests.studio_axes_tests { Vec3 },
        tests.studio_axial_tests { Vec3 },
        tests.studio_bake_tests { Vec3 },
        tests.studio_bones_tests { Vec3 },
        tests.studio_brush_tests { Vec3 },
        tests.studio_camera_tests { Vec3 },
        tests.studio_compile_tests { Vec3 },
        tests.studio_convert_tests { Vec3 },
        tests.studio_cornerlock_tests { Vec3 },
        tests.studio_csg_tests { Vec3 },
        tests.studio_depthcut_tests { Vec3 },
        tests.studio_document_tests { Vec3 },
        tests.studio_duplicate_tests { Vec3 },
        tests.studio_duplicator_tests { Vec3 },
        tests.studio_entities_tests { Vec3 },
        tests.studio_entitylook_tests { Vec3 },
        tests.studio_extrude_tests { Vec3 },
        tests.studio_faces_tests { Vec3 },
        tests.studio_fanpath_tests { Vec3 },
        tests.studio_gltf_tests { Vec3 },
        tests.studio_grid_tests { Vec3 },
        tests.studio_instance_tests { Vec3 },
        tests.studio_integral_tests { Vec3 },
        tests.studio_layhandle_tests { Vec3 },
        tests.studio_lightjob_tests { Vec3 },
        tests.studio_linear_tests { Vec3 },
        tests.studio_links_tests { Vec3 },
        tests.studio_liveroll_tests { Vec3 },
        tests.studio_makers_tests { Vec3 },
        tests.studio_map_tests { Vec3 },
        tests.studio_mesh_tests { Vec3 },
        tests.studio_meshcut_tests { Vec3 },
        tests.studio_meshfind_tests { Vec3 },
        tests.studio_model_tests { Vec3 },
        tests.studio_modelfile_tests { Vec3 },
        tests.studio_modelmarks_tests { Vec3 },
        tests.studio_nest_tests { Vec3 },
        tests.studio_patch_tests { Vec3 },
        tests.studio_patchpreview_tests { Vec3 },
        tests.studio_patchskin_tests { Vec3 },
        tests.studio_playback_tests { Vec3 },
        tests.studio_prefab_tests { Vec3 },
        tests.studio_primitive_tests { Vec3 },
        tests.studio_q3map_tests { Vec3 },
        tests.studio_readout_tests { Vec3 },
        tests.studio_rectlift_tests { Vec3 },
        tests.studio_rig_tests { Vec3 },
        tests.studio_select_tests { Vec3 },
        tests.studio_shape_tests { Vec3 },
        tests.studio_skin_tests { Vec3 },
        tests.studio_snapto_tests { Vec3 },
        tests.studio_softlock_tests { Vec3 },
        tests.studio_spot_tests { Vec3 },
        tests.studio_steps_tests { Vec3 },
        tests.studio_terrain_tests { Vec3 },
        tests.studio_thumbs_tests { Vec3 },
        tests.studio_touchup_tests { Vec3 },
        tests.studio_transform_tests { Vec3 },
        tests.studio_treedrop_tests { Vec3 },
        tests.studio_wrapround_tests { Vec3 },
        tests.telefrag_tests { Vec3 },
        tests.trail_tests { Vec3 },
        tests.train_tests { Vec3 },
        tests.travel_table_tests { Vec3 },
        tests.traversal_tests { Vec3, right_from },
        tests.trigger_support { Vec3 },
        tests.trigger_tests { Vec3 },
        tests.turret_tests { Vec3 },
        tests.unstick_tests { Vec3 },
        tests.view_sway_tests { Vec3 },
        tests.visual_tests { Vec3 },
        tests.weapon_tests { Vec3, right_from },
        tests.world_mesh_tests { Vec3 },
    ]
    engine.physics.collision ++> [
        games.passion.generate { CollisionMap },
        scripts.arena_ladder_walkthrough { CollisionMap },
        scripts.arena_screens_smoke { CollisionMap },
        scripts.attack_timing_smoke { CollisionMap },
        scripts.bot_bodies_smoke { CollisionMap },
        scripts.campaign_walkthrough { CollisionMap },
        scripts.door_smoke { Sweep },
        scripts.enemy_stance_smoke { CollisionMap },
        scripts.navigation_smoke { CollisionMap },
        scripts.platform_smoke { Sweep },
        scripts.q2_attack_smoke { CollisionMap },
        scripts.validate_collision_index { CollisionMap },
        scripts.validate_monster_clip { CollisionMap },
        scripts.validate_movement { CollisionMap },
        tests.actor_body_integration_tests { CollisionMap },
        tests.arena_contact_index_tests { CollisionMap },
        tests.arena_match_tests { CollisionMap },
        tests.arena_navigation_tests { CollisionMap },
        tests.attack_timing_tests { CollisionMap },
        tests.bot_ai_tests { CollisionMap },
        tests.bot_obstacle_tests { CollisionMap },
        tests.bot_tactics_tests { CollisionMap },
        tests.bot_travel_tests { CollisionMap },
        tests.brush_collision_tests { CollisionMap },
        tests.campaign_flow_tests { CollisionMap },
        tests.chick_tests { CollisionMap },
        tests.clock_tests { CollisionMap },
        tests.collision_tests { HullCell, HullFront, HullBack, CollisionMap },
        tests.combat_tests { CollisionMap },
        tests.crouch_tests { CollisionMap },
        tests.dodge_tests { CollisionMap },
        tests.door_support { CollisionMap },
        tests.enemy_aim_tests { CollisionMap },
        tests.enemy_attack_tests { CollisionMap },
        tests.enemy_sound_tests { CollisionMap },
        tests.enemy_stance_tests { CollisionMap },
        tests.exit_tests { CollisionMap },
        tests.feedback_tests { CollisionMap },
        tests.gib_tests { CollisionMap },
        tests.hand_grenade_tests { CollisionMap },
        tests.hell_knight_tests { CollisionMap },
        tests.idle_work_tests { CollisionMap, Sweep, HullCell, HullFront, HullBack },
        tests.impact_tests { CollisionMap },
        tests.infantry_melee_tests { CollisionMap },
        tests.infighting_tests { CollisionMap },
        tests.item_drop_tests { CollisionMap },
        tests.level_graph_tests { CollisionMap },
        tests.level_teardown_tests { HullCell, HullFront, HullBack, CollisionMap },
        tests.lighting_tests { CollisionMap },
        tests.liquid_tests { CollisionMap },
        tests.loose_ends_tests { CollisionMap },
        tests.map_mechanics_tests { CollisionMap },
        tests.monster_chase_tests { CollisionMap },
        tests.monster_gait_tests { CollisionMap },
        tests.monster_hull_tests { CollisionMap, HullCell, HullFront, HullBack },
        tests.monster_move_tests { CollisionMap },
        tests.monster_sequence_tests { CollisionMap },
        tests.monster_tactics_tests { CollisionMap },
        tests.movement_profile_tests { CollisionMap },
        tests.mover_push_tests { CollisionMap },
        tests.navigation_budget_tests { CollisionMap },
        tests.navigation_hull_tests { CollisionMap },
        tests.navigation_jump_tests { CollisionMap },
        tests.navigation_revision_tests { CollisionMap },
        tests.navigation_tests { CollisionMap },
        tests.patch_collision_tests { CollisionMap, group_hulls, FindHulls },
        tests.patrol_tests { CollisionMap },
        tests.player_death_tests { CollisionMap },
        tests.player_feedback_tests { HullCell, HullFront, HullBack, CollisionMap },
        tests.point_trace_tests { CollisionMap },
        tests.powerup_tests { CollisionMap },
        tests.q1_mover_bounds_tests { CollisionMap },
        tests.q1_roster_tests { CollisionMap },
        tests.q2_attack_tests { CollisionMap },
        tests.q2_presentation_tests { CollisionMap },
        tests.q2_roster_expansion_tests { CollisionMap },
        tests.rotation_tests { CollisionMap, hull_sweep },
        tests.savegame_tags_tests { CollisionMap },
        tests.shadow_tests { CollisionMap },
        tests.step_view_tests { HullCell, HullFront, HullBack, CollisionMap },
        tests.telefrag_tests { CollisionMap },
        tests.trail_tests { CollisionMap },
        tests.traversal_tests { CollisionMap },
        tests.turret_tests { CollisionMap },
        tests.unstick_tests { CollisionMap },
        tests.view_sway_tests { CollisionMap },
        tests.weapon_tests { CollisionMap },
    ]
    engine.physics.patch_collide ++> [
        editor.geometry.patchpreview { PatchGrid },
        tests.crouch_tests { generate_patch_collide },
        tests.patch_collision_tests { generate_patch_collide, PatchCollide },
        tests.point_trace_tests { generate_patch_collide },
    ]
    engine.render.arena_screens ++> [
        games.procgen.art2d { PROP_MAP, PROP_HEIGHT },
        tests.arena_match_tests { Postgame, prop_width, postgame_score_line },
    ]
    engine.render.cubes ++> tests.model_gpu_tests { unit_cube_corners }
    engine.render.effects ++> [
        scripts.flares_smoke { EffectQuads },
        scripts.portal_smoke { EffectScene },
        scripts.projectile_scene_smoke { EffectScene },
        tests.effect_quads_tests {
            EffectQuads,
            EffectScene,
            UploadedSprite,
            GatherEffects,
            BALLOON_SHADER,
            EFFECT_STRIDE,
            EFFECT_BLEND_ALPHA,
            EFFECT_BLEND_ADD,
            EFFECT_BLEND_DARKEN,
            EffectCvars,
            AWARD_SHADERS,
            rail_core_ends,
            rail_rings,
            effect_byte,
        },
        tests.shadow_tests { EffectScene, UploadedSprite, sight_cone },
    ]
    engine.render.flares ++> [
        scripts.flares_smoke { FlareRenderer },
        scripts.portal_smoke { FlareRenderer },
        tests.flare_tests { FlareCvars, ViewLens, flare_reach, flare_fog },
    ]
    engine.render.gpu ++> [
        scripts.flares_smoke { read_depth },
        scripts.gpu_smoke {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
            upload_float_texture,
            pack_floats,
            pack_indices,
        },
        tests.flare_tests { Matrix },
    ]
    engine.render.hud ++> [
        games.hud_art { HudRenderer },
        games.q2_layouts { InventoryRow, pad_number },
        scripts.hud_icons_smoke { HudRenderer, HudStatus },
        scripts.presentation_smoke { HudRenderer, HudStatus },
        tests.hud_head_tests { HudStatus, StatusHead },
        tests.loading_screen_tests { loading_plaque_place },
        tests.q2_presentation_tests { layout_tokens },
    ]
    engine.render.hud_models ++> [
        games.hud_art { HudModels },
        scripts.hud_icons_smoke { HudModels },
    ]
    engine.render.models ++> [
        editor.studio { ModelRenderer },
        games.hud_art { ModelRenderer },
        scripts.alias_models_smoke { ModelRenderer },
        scripts.mechanics_smoke { ModelScene },
        scripts.model_gpu_smoke { ModelRenderer },
        scripts.model_scene_smoke { ModelScene },
        scripts.model_shader_smoke { ModelRenderer },
        scripts.models_smoke { ModelRenderer },
        scripts.monster_hull_smoke { ModelScene },
        scripts.monsters_smoke { ModelScene },
        scripts.pickups_smoke { ModelScene },
        scripts.portal_smoke { ModelScene },
        scripts.powerups_smoke { ModelScene },
        scripts.turret_smoke { ModelScene },
        tests.fog_tests { model_fog },
        tests.lightfx_render_tests { MODEL_PLAIN_STEPS },
        tests.model_gpu_tests {
            pack_model_keyframes,
            pack_model_corners,
            model_normal_code,
            model_normal_decode,
            surface_sprite,
            steady_push,
            MODEL_FRAME_ROW,
            MODEL_CORNER_STRIDE,
        },
        tests.model_material_tests { UploadedStage, MODEL_ENTITY_COLOR },
        tests.render_culling_tests { sphere_in_view },
    ]
    engine.render.particles ++> tests.lightfx_render_tests { pack_particle, PARTICLE_STRIDE }
    engine.render.portal ++> scripts.portal_smoke { PortalTarget, draw_portal_view }
    engine.render.quake ++> [
        scripts.flares_smoke { QuakeRenderer },
        scripts.fog_smoke { QuakeRenderer, fog_density },
        scripts.mechanics_smoke { QuakeRenderer },
        scripts.model_gpu_smoke { upload_fog_image },
        scripts.monster_hull_smoke { QuakeRenderer },
        scripts.monsters_smoke { QuakeRenderer },
        scripts.patch_lod_smoke { QuakeRenderer },
        scripts.pickups_smoke { QuakeRenderer },
        scripts.portal_smoke { QuakeRenderer },
        scripts.powerups_smoke { QuakeRenderer },
        scripts.presentation_smoke { QuakeRenderer },
        scripts.repros.native_image { LoadImageFromMemory, UnloadImage },
        scripts.turret_smoke { QuakeRenderer },
        scripts.world_features_smoke { QuakeRenderer },
        tests.fog_tests { fog_density, fog_coords, apply_tcmods, fog_adjustment, stage_affine },
        tests.lightfx_render_tests { sky_turn, sky_matrix, packed_tcmods },
        tests.loose_ends_tests { QuakeRenderer },
        tests.model_material_tests { packed_deforms, stage_writes_depth },
        tests.world_mesh_tests {
            tcmod_steps,
            apply_tcmods,
            stage_affine,
            placed_matrix,
            same_placement,
            moved_face,
        },
    ]
    engine.render.renderer ++> [
        editor.studio { Color, Vector3, DrawCubeWires, DrawLine3D },
        launch { Renderer },
        scripts.alias_models_smoke { Renderer },
        scripts.arena_ladder_walkthrough { Renderer },
        scripts.arena_screens_smoke { Renderer },
        scripts.berserker_render_smoke { Renderer },
        scripts.bot_bodies_smoke { Renderer },
        scripts.bot_render_profile { Renderer },
        scripts.campaign_smoke { Renderer },
        scripts.campaign_walkthrough { Renderer },
        scripts.chick_render_smoke { Renderer },
        scripts.chthon_render_smoke { Renderer },
        scripts.cinematic_smoke { Renderer },
        scripts.combat_smoke { Renderer },
        scripts.crouch_smoke { Renderer },
        scripts.door_smoke { Renderer },
        scripts.effects_gallery { Renderer },
        scripts.exits_smoke { Renderer },
        scripts.feedback_render_smoke { Renderer },
        scripts.flares_smoke { Renderer },
        scripts.fog_smoke { Renderer },
        scripts.frame_spike_probe { Renderer },
        scripts.gameplay_smoke { Renderer },
        scripts.gladiator_render_smoke { Renderer },
        scripts.gpu_smoke { Renderer },
        scripts.health_smoke { Renderer },
        scripts.hell_knight_render_smoke { Renderer },
        scripts.hud_icons_smoke { Renderer },
        scripts.impact_marks_smoke { Renderer },
        scripts.infantry_render_smoke { Renderer },
        scripts.level_change_leak_probe { Renderer },
        scripts.level_flow_smoke { Renderer },
        scripts.loading_screen_smoke { Renderer },
        scripts.map_sweep { Renderer },
        scripts.mechanics_smoke { Renderer },
        scripts.menu_smoke { Renderer },
        scripts.model_gpu_smoke { Renderer },
        scripts.model_scene_smoke { Renderer },
        scripts.model_shader_smoke { Renderer },
        scripts.models_smoke { Renderer },
        scripts.monster_hull_smoke { Renderer },
        scripts.monsters_smoke { Renderer },
        scripts.muzzle_flash_smoke { Renderer },
        scripts.ogre_render_smoke { Renderer },
        scripts.pain_render_smoke { Renderer },
        scripts.passion_look { Renderer },
        scripts.patch_lod_smoke { Renderer },
        scripts.persistence_smoke { Renderer },
        scripts.pickups_app_smoke { Renderer },
        scripts.pickups_smoke { Renderer },
        scripts.platform_smoke { Renderer },
        scripts.player_death_smoke { Renderer },
        scripts.player_feedback_smoke { Renderer },
        scripts.portal_smoke { Renderer },
        scripts.powerups_smoke { Renderer },
        scripts.presentation_smoke { Renderer },
        scripts.profile_campaign_maps { Renderer },
        scripts.profile_gameplay { Renderer },
        scripts.profile_model_lighting { Renderer },
        scripts.profile_navigation { Renderer },
        scripts.projectile_scene_smoke { Renderer },
        scripts.q2_presentation_smoke { Renderer },
        scripts.render_benchmark { Renderer },
        scripts.swimming_smoke { Renderer },
        scripts.traversal_smoke { Renderer },
        scripts.turret_smoke { Renderer },
        scripts.viewweapon_smoke { Renderer },
        scripts.weapon_switch_smoke { Renderer },
        scripts.world_features_smoke { Renderer },
        tests.console_bindings_tests { Renderer, SMOKE_VIDEO },
    ]
    engine.render.view_feedback ++> [
        tests.player_feedback_tests { ViewFeedback },
        tests.q2_presentation_tests { ViewFeedback },
        tests.step_view_tests { ViewFeedback },
        tests.view_sway_tests { ViewFeedback, third_person_view },
    ]
    engine.render.view_sway ++> [
        scripts.viewweapon_smoke { ViewPlacement },
        scripts.weapon_switch_smoke { ViewPlacement },
        tests.view_sway_tests {
            ViewBase,
            Q1ViewSway,
            Q2ViewSway,
            Q3ViewSway,
            q1_view_bob,
            q1_view_roll,
            view_sway_for,
        },
    ]
    engine.render.viewweapon ++> [
        scripts.viewweapon_smoke { ViewWeapon },
        scripts.weapon_switch_smoke { ViewWeapon },
    ]
    engine.render.world_mesh ++> [
        scripts.patch_lod_smoke { grid_lines, CURVE_LOD_ERROR },
        scripts.validate_patches { grid_lines, grid_steps },
        tests.curve_tests {
            lod_error_for_volume,
            grid_lines,
            grid_steps,
            grid_level,
            grid_index_bytes,
            CURVE_LOD_ERROR,
        },
        tests.lightfx_render_tests {
            sky_box_vertices,
            triangle_points,
            SKY_BOX_STRIDE,
            SKY_BOX_AXES,
        },
        tests.model_material_tests { STAGE_FS },
        tests.render_interpolation_tests { BrushGroup },
        tests.world_mesh_tests {
            IndexLists,
            IndexSpan,
            assign_chunks,
            face_triangles,
            face_index_bytes,
            gather_indices,
            pack_world_face,
            sprite_quad,
            file_winding,
            pack_light_blocks,
            fit_light_atlas,
            WORLD_FOG_LIMIT,
            WORLD_FOG_GLSL,
            LIGHT_ATLAS_SIZES,
            SPRITE_STAMP_CORNERS,
            batch_key,
            WORLD_VERTEX_STRIDE,
            PASS_LIT,
            PASS_LIQUID,
            PASS_BASE,
            PASS_FOG,
        },
    ]
    engine.world.area_portals ++> [
        scripts.area_portal_smoke { AreaPortalTick, OpensPortal, HasAreaPortal },
        scripts.muzzle_flash_smoke { HasAreaPortal, OpensPortal },
        tests.area_portal_tests {
            HasAreaPortal,
            OpensPortal,
            AreaPortalTick,
            chart_areas,
            load_area_portals,
            open_portals,
        },
        tests.hearing_tests { AreaPortalTick, chart_areas, load_area_portals, HasAreaPortal },
        tests.studio_bake_tests { chart_areas, load_area_portals, HasAreaPortal, AreaPortalTick },
    ]
    engine.world.arena ++> [
        games.opponents { ArenaMatch, HasMatch, Competes, SpawnPoint, HasSpawn, ChooseSpawn },
        scripts.arena_ladder_walkthrough {
            ArenaMatch,
            Competes,
            match_of,
            standings,
            competitor_name,
        },
        scripts.arena_match_smoke { MatchTick, SpawnPoint, HasSpawn, match_of, standings },
        scripts.arena_screens_smoke { MatchTick, Competes, match_of, join_match },
        scripts.bot_bodies_smoke { MatchTick, match_of, Competes, show_award },
        scripts.bot_combat_smoke { MatchTick, match_of, standings },
        scripts.bot_fire_probe { MatchTick, match_of },
        scripts.bot_frag_run { MatchTick, Competes, match_of, standings },
        scripts.bot_jump_smoke { match_of },
        scripts.bot_obstacle_smoke { match_of },
        scripts.bot_rocket_jump_smoke { match_of },
        scripts.bot_think_profile { MatchTick, match_of },
        scripts.bot_travel_smoke { MatchTick, match_of, standings },
        scripts.bot_travel_types_smoke { MatchTick, match_of },
        scripts.cinematic_smoke { Competes, match_of },
        scripts.effects_gallery { match_of },
        scripts.frame_spike_probe { match_of },
        scripts.gameplay_smoke { match_of, Competes },
        scripts.player_death_smoke { match_of },
        scripts.q3dm12_live_player_crash_repro { MatchTick, match_of },
        scripts.render_benchmark { match_of },
        tests.arena_match_tests {
            ArenaMatch,
            HasMatch,
            Competes,
            SpawnPoint,
            HasSpawn,
            MatchTick,
            ChooseSpawn,
            join_match,
            standings,
            score_rows,
            place_string,
            ordinal,
        },
        tests.bot_ai_tests { ArenaMatch, HasMatch, Competes },
        tests.bot_obstacle_tests { ArenaMatch, HasMatch, Competes },
        tests.effect_quads_tests {
            ArenaMatch,
            HasMatch,
            Competes,
            MatchTick,
            credit_impressive,
            REWARD_SPRITE_TIME,
        },
        tests.podium_tests { ArenaMatch, HasMatch, Competes },
        tests.savegame_tags_tests { ArenaMatch, HasMatch, Competes },
        tests.telefrag_tests { SpawnPoint, HasSpawn, ChooseSpawn },
    ]
    engine.world.arena_navigation ++> [
        scripts.aas_smoke { prepare_arena_links },
        scripts.arena_match_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.arena_navigation_smoke { prepare_arena_links, ArenaNavigationTick },
        scripts.arena_screens_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_bodies_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_combat_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_fire_probe { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_frag_run { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_jump_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_obstacle_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_rocket_jump_smoke {
            ArenaNavigationTick,
            ArenaContactIndex,
            prepare_arena_links,
        },
        scripts.bot_think_profile { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_travel_smoke { ArenaNavigationTick, ArenaContactIndex, prepare_arena_links },
        scripts.bot_travel_types_smoke {
            ArenaNavigationTick,
            ArenaContactIndex,
            prepare_arena_links,
        },
        scripts.q3dm12_live_player_crash_repro {
            ArenaNavigationTick,
            ArenaContactIndex,
            prepare_arena_links,
        },
        tests.arena_contact_index_tests { ArenaContactIndex, ArenaNavigationTick },
        tests.arena_navigation_tests {
            ArenaNavigationTick,
            ArenaContactIndex,
            prepare_arena_links,
        },
        tests.item_drop_tests { ArenaContactIndex },
    ]
    engine.world.body_queue ++> [
        scripts.arena_screens_smoke { Corpse, HasCorpse, damage_corpse },
        scripts.bot_bodies_smoke { Corpse, HasCorpse },
        scripts.player_death_smoke { Corpse, HasCorpse, NoDropSpace, HasNoDrop, in_no_drop },
        tests.gib_tests {
            Corpse,
            HasCorpse,
            NoDropSpace,
            HasNoDrop,
            leave_corpse,
            damage_corpse,
            in_no_drop,
        },
        tests.player_death_tests { NoDropSpace, HasNoDrop, in_no_drop },
        tests.player_rig_tests { Corpse, HasCorpse, CorpseTick, leave_corpse },
        tests.shadow_tests { Corpse, HasCorpse },
    ]
    engine.world.bot_ai ++> [
        scripts.arena_match_smoke { BotTactics },
        scripts.arena_screens_smoke { BotTactics },
        scripts.bot_bodies_smoke { BotTactics },
        scripts.bot_combat_smoke { BotTactics },
        scripts.bot_fire_probe { BotTactics },
        scripts.bot_frag_run { BotTactics },
        scripts.bot_jump_smoke { BotTactics },
        scripts.bot_obstacle_smoke { BotTactics },
        scripts.bot_render_profile { BotTactics },
        scripts.bot_rocket_jump_smoke { BotTactics },
        scripts.bot_think_profile { BotTactics },
        scripts.bot_travel_smoke { BotTactics },
        scripts.bot_travel_types_smoke { BotTactics },
        scripts.q3dm12_live_player_crash_repro { BotTactics },
        tests.bot_ai_tests { BotTactics, BotThink, AINode, Leads, build_bot_brain },
        tests.bot_obstacle_tests { BotTactics, BotThink, bot_brain },
        tests.bot_tactics_tests { BotTactics },
    ]
    engine.world.bot_character ++> [
        games.botfiles { BotCharacter },
        games.opponents { bot_skill, bot_handicap },
        scripts.bot_jump_smoke { BotState },
        scripts.bot_obstacle_smoke { BotState },
        tests.bot_ai_tests { BotCharacter, bot_travel_flags },
        tests.bot_obstacle_tests { ActivateGoal, ActivateState },
        tests.bot_tactics_tests {
            BotCharacter,
            BotState,
            bot_skill,
            bot_handicap,
            bot_aggression,
            enemy_view,
            entity_visible,
            Q3_SKILL_NAMES,
        },
        tests.savegame_tags_tests { BotCharacter },
    ]
    engine.world.bot_chat ++> [
        tests.bot_ai_tests { CHAT_EC },
        tests.bot_script_tests {
            BotChatState,
            construct_chat,
            choose_chat,
            initial_chat,
            enter_chat,
            easy_client_name,
            unify_white_spaces,
            string_contains_word,
            string_replace_words,
            replace_synonyms,
            replace_reply_synonyms,
            find_match,
            reply_chat,
            CHAT_EC,
            CONTEXT_NEARBYITEM,
            CONTEXT_REPLY,
        },
    ]
    engine.world.bot_goals ++> [
        games.opponents { BotItems, HasBotItems, init_camp_spots },
        scripts.aas_smoke { BotItems, HasBotItems, LevelItem, HasLevelItem },
        scripts.arena_ladder_walkthrough { BotItems, HasBotItems, LevelItem, HasLevelItem },
        scripts.bot_jump_smoke { BotGoal },
        scripts.bot_obstacle_smoke { LevelItem, HasLevelItem, BotGoal, bot_items },
        scripts.bot_rocket_jump_smoke { LevelItem, HasLevelItem, BotGoal, bot_items },
        tests.arena_navigation_tests { BotItems, HasBotItems, LevelItem, HasLevelItem },
        tests.bot_ai_tests {
            BotItems,
            HasBotItems,
            GoalState,
            LevelItem,
            CampSpot,
            HasCampSpot,
            GFL_AIR,
            add_level_item,
            choose_item_goal,
            init_camp_spots,
            bot_items,
        },
        tests.bot_obstacle_tests { BotItems, HasBotItems, BotGoal, add_level_item },
    ]
    engine.world.bot_obstacles ++> [
        scripts.bot_obstacle_smoke { FindActivator, brush_model },
        tests.bot_obstacle_tests { FindActivator, activate_weapon },
    ]
    engine.world.bot_routes ++> [
        editor.studio { NavMesh, HasNavMesh, build_navmesh },
        editor.tools.host { NavMesh },
        games.opponents { build_navmesh },
        scripts.aas_smoke { build_navmesh, plan_route },
        scripts.arena_ladder_walkthrough { NavMesh, HasNavMesh, Passage, Exits, area_travel_time },
        scripts.bot_jump_smoke { NavMesh, HasNavMesh, Passage, Exits, plan_route, jump_run_start },
        scripts.bot_obstacle_smoke { NavMesh, HasNavMesh, predict_mover, area_travel_time },
        scripts.bot_rocket_jump_smoke { NavMesh, HasNavMesh, plan_route },
        scripts.bot_travel_smoke { NavMesh, HasNavMesh },
        scripts.bot_travel_types_smoke { NavMesh, HasNavMesh },
        tests.arena_navigation_tests { build_navmesh },
        tests.bot_ai_tests { NavMesh, HasNavMesh, build_navmesh },
        tests.bot_obstacle_tests { NavMesh, build_navmesh, predict_mover, plan_route, UNREACHED },
        tests.bot_spawn_area_tests { NavMesh },
        tests.bot_travel_tests {
            avoid_spot_type,
            line_distance_squared,
            AvoidSpot,
            AVOID_ALWAYS,
            AVOID_DONTBLOCK,
            best_exit,
            AvoidReach,
            Passage,
            Exits,
            BotRoute,
            build_navmesh,
            plan_route,
            area_travel_time,
            bob_ends,
            UNREACHED,
        },
        tests.travel_table_tests { build_navmesh, UNREACHED },
    ]
    engine.world.bot_tactics ++> [
        games.opponents { Q3_FIRE_SOUNDS, Arms, hold_weapon },
        scripts.bot_fire_probe { turn_between },
        tests.bot_tactics_tests {
            choose_weapon,
            change_view,
            steer_view,
            look_at,
            bot_fire,
            rule_for,
            attack_move,
            can_step,
            walk_in_direction,
        },
    ]
    engine.world.bot_travel ++> [
        scripts.arena_ladder_walkthrough { mover_box, on_mover, bob_position },
        tests.bot_obstacle_tests { FollowRoute, TravelResult, check_blocked },
        tests.bot_tactics_tests { predict_jump },
        tests.bot_travel_tests {
            FollowRoute,
            travel_weapon_jump,
            travel_funcbob,
            travel_water_jump,
            goal_area_speed,
            finish_jump_pad,
            came_through,
            gap_distance,
            fall_speed,
            travel_walk_off_ledge,
            finish_walk_off_ledge,
            finish_water_jump,
            air_control,
            mover_box,
        },
    ]
    engine.world.bot_weights ++> [
        scripts.bot_files_smoke {
            INVENTORY_HEALTH,
            INVENTORY_MACHINEGUN,
            INVENTORY_BULLETS,
            INVENTORY_LIGHTNING,
            INVENTORY_LIGHTNINGAMMO,
            INVENTORY_ROCKETLAUNCHER,
            INVENTORY_ROCKETS,
            INVENTORY_GAUNTLET,
            ENEMY_HORIZONTAL_DIST,
            BOT_INVENTORY_SIZE,
            best_fight_weapon,
        },
        tests.bot_ai_tests { bot_inventory },
        tests.bot_tactics_tests { bot_inventory, battle_inventory },
    ]
    engine.world.brushes ++> [
        scripts.validate_brush_objects { BrushObject, HasBrush, BrushTick, ShootBrush },
        tests.brush_object_tests { BrushObject, HasBrush, BrushTick, ShootBrush, load_brushes },
        tests.campaign_flow_tests { BrushObject, HasBrush, BrushTick, load_brushes },
    ]
    engine.world.chthon ++> [
        scripts.chthon_render_smoke { boss_pose },
        scripts.chthon_smoke { ChthonTick, LightningEvent, HasLightning, Electrode },
        tests.chthon_tests {
            ChthonTick,
            LightningEvent,
            HasLightning,
            Electrode,
            BOSS_RISE,
            BOSS_MISSILE,
            BOSS_SHOCKA,
            BOSS_IDLE,
            BOSS_GONE,
        },
    ]
    engine.world.clocks ++> tests.clock_tests {
        Clock,
        HasClock,
        Readout,
        Glyph,
        Spells,
        Shows,
        ClockTick,
        clock_text,
        glyph_frame,
    }
    engine.world.combat ++> [
        editor.document.liveroll { Opponent, HasOpponent },
        editor.studio { Opponent, HasOpponent },
        games.opponents { Opponent, HasOpponent, Drops, Bloodied, Sheds, ensure_profiles, arm_bot },
        games.weapons { CombatState },
        repros.native_bot_powerup_shells { Opponent },
        scripts.arena_ladder_walkthrough { Opponent, HasOpponent },
        scripts.arena_match_smoke { Opponent, HasOpponent, CombatState, CombatTick },
        scripts.arena_navigation_smoke { Opponent, HasOpponent },
        scripts.arena_screens_smoke {
            Opponent,
            HasOpponent,
            CombatTick,
            ProjectileTick,
            damage_opponent,
        },
        scripts.attack_timing_smoke {
            Opponent,
            HasOpponent,
            HasProjectile,
            Projectile,
            CombatState,
            CombatTick,
        },
        scripts.berserker_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.bot_bodies_smoke { Opponent, HasOpponent, CombatTick, ProjectileTick },
        scripts.bot_combat_smoke { Opponent, HasOpponent, CombatState, CombatTick, ProjectileTick },
        scripts.bot_fire_probe { Opponent, HasOpponent, CombatState, CombatTick, ProjectileTick },
        scripts.bot_frag_run { Opponent, HasOpponent, CombatState, CombatTick, ProjectileTick },
        scripts.bot_jump_smoke { Opponent, HasOpponent, CombatState, CombatTick, ProjectileTick },
        scripts.bot_obstacle_smoke {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        scripts.bot_render_profile { Opponent, HasOpponent, CombatTick },
        scripts.bot_rocket_jump_smoke {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        scripts.bot_think_profile {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        scripts.bot_travel_smoke { Opponent, HasOpponent, CombatState, CombatTick },
        scripts.bot_travel_types_smoke {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        scripts.campaign_flow_smoke { Opponent, HasOpponent, CombatState, damage_opponent },
        scripts.campaign_smoke { Opponent, HasOpponent, select_weapon, weapon_input },
        scripts.chick_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.chthon_render_smoke { Opponent, HasOpponent },
        scripts.chthon_smoke { Opponent, HasOpponent, CombatState, damage_opponent },
        scripts.combat_smoke {
            Opponent,
            HasOpponent,
            CombatTick,
            Projectile,
            HasProjectile,
            ProjectileTick,
            fire_weapon,
            select_weapon,
        },
        scripts.effects_gallery { Projectile, HasProjectile },
        scripts.enemy_mover_smoke { Opponent, HasOpponent },
        scripts.enemy_stance_smoke { Opponent, HasOpponent, CombatTick, CombatState, Aim },
        scripts.engagement_probe { CombatState, CombatTick, ProjectileTick, Opponent, HasOpponent },
        scripts.feedback_render_smoke { fire_weapon, Opponent, HasOpponent, CombatTick },
        scripts.finale_smoke { Opponent, HasOpponent, CombatState },
        scripts.gameplay_smoke { Opponent, HasOpponent, selected_weapon },
        scripts.gladiator_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.hell_knight_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.impact_marks_smoke { fire_weapon, ProjectileTick, HasProjectile, weapon_rule },
        scripts.infantry_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.map_sweep { Opponent, HasOpponent },
        scripts.mechanics_smoke { CombatState, ProjectileTick },
        scripts.monster_hull_smoke {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            monster_collision,
            leaving_of,
        },
        scripts.monsters_smoke {
            CombatState,
            CombatTick,
            ProjectileTick,
            Opponent,
            HasOpponent,
            damage_opponent,
            provoked,
        },
        scripts.muzzle_flash_smoke {
            Opponent,
            HasOpponent,
            ensure_profiles,
            begin_attack,
            advance_attack,
            muzzle_flash_age,
        },
        scripts.navigation_smoke { Opponent, HasOpponent, CombatTick, CombatState },
        scripts.ogre_render_smoke { Opponent, HasOpponent, CombatTick },
        scripts.pain_render_smoke { Opponent, HasOpponent, CombatTick, damage_opponent },
        scripts.persistence_smoke { Opponent, HasOpponent },
        scripts.player_death_smoke {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            damage_opponent,
        },
        scripts.player_feedback_smoke { fire_weapon, select_weapon },
        scripts.profile_campaign_maps { CombatTick, Opponent, HasOpponent },
        scripts.profile_gameplay { CombatTick },
        scripts.profile_navigation { CombatTick, HasOpponent, Opponent },
        scripts.projectile_scene_smoke { Projectile, HasProjectile },
        scripts.q2_attack_smoke {
            Opponent,
            HasOpponent,
            HasProjectile,
            CombatState,
            CombatTick,
            attack_pose_time,
        },
        scripts.q3dm12_live_player_crash_repro {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        scripts.render_benchmark { Projectile, HasProjectile },
        scripts.rocket_jump_probe {
            CombatState,
            CombatTick,
            ProjectileTick,
            weapon_input,
            select_weapon,
        },
        scripts.rune_smoke { CombatState },
        scripts.train_smoke { CombatState },
        scripts.turret_smoke { Opponent, Projectile, HasProjectile, damage_opponent },
        scripts.validate_brush_objects { CombatState },
        scripts.validate_events { CombatState },
        scripts.validate_hazards { CombatState },
        scripts.validate_progress { CombatState },
        scripts.validate_secret_doors { CombatState },
        scripts.validate_trains { CombatState },
        scripts.viewweapon_smoke { CombatState },
        scripts.weapon_smoke {
            CombatState,
            Opponent,
            HasOpponent,
            HasProjectile,
            ProjectileTick,
            fire_weapon,
            weapon_input,
            select_weapon,
        },
        scripts.weapon_switch_smoke { CombatState, change_weapon, weapon_rule },
        tests.actor_body_integration_tests { Opponent, HasOpponent, CombatState, fire_weapon },
        tests.area_portal_tests { CombatState },
        tests.arena_contact_index_tests { Opponent, HasOpponent },
        tests.arena_jump_movement_tests { Opponent, CombatState, CombatTick, HasOpponent },
        tests.arena_match_tests { CombatState, CombatTick, Opponent, HasOpponent, strike },
        tests.arena_navigation_tests { Opponent, HasOpponent },
        tests.attack_timing_tests {
            Opponent,
            HasOpponent,
            HasProjectile,
            CombatState,
            CombatTick,
            damage_opponent,
        },
        tests.bot_ai_tests { Opponent, HasOpponent, CombatState, arm_bot },
        tests.bot_obstacle_tests { Opponent, HasOpponent, CombatState, arm_bot },
        tests.bot_tactics_tests {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            Projectile,
            HasProjectile,
            arm_bot,
        },
        tests.bot_travel_tests { Opponent, CombatState, CombatTick, HasOpponent },
        tests.brush_object_tests { CombatState, Opponent, HasOpponent },
        tests.campaign_flow_tests { Opponent, HasOpponent, CombatState },
        tests.campaign_tests { CombatState },
        tests.chick_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            ProjectileTick,
            attack_charge,
            damage_opponent,
        },
        tests.chthon_tests {
            Opponent,
            HasOpponent,
            CombatState,
            damage_opponent,
            HasProjectile,
            Projectile,
        },
        tests.clock_tests { CombatState },
        tests.combat_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            fire_weapon,
            actor_fraction,
            attack_pause,
            attack_chance,
            damage_opponent,
        },
        tests.dodge_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            Aim,
            Dodge,
            check_dodge,
            crouching,
            duck_length,
        },
        tests.door_flag_tests { CombatState },
        tests.effect_quads_tests { Projectile, HasProjectile, Opponent, HasOpponent },
        tests.enemy_aim_tests { Opponent, opponent_shot },
        tests.enemy_attack_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            ProjectileTick,
        },
        tests.enemy_door_tests { Opponent, HasOpponent },
        tests.enemy_pain_tests { Opponent, HasOpponent, CombatState, CombatTick, damage_opponent },
        tests.enemy_sound_tests { Opponent, HasOpponent, CombatState, CombatTick },
        tests.enemy_stance_tests {
            Opponent,
            HasOpponent,
            CombatTick,
            CombatState,
            Aim,
            actor_fraction,
        },
        tests.feedback_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            fire_weapon,
            damage_opponent,
        },
        tests.finale_tests { Opponent, HasOpponent, CombatState, damage_opponent },
        tests.gib_tests {
            Opponent,
            HasOpponent,
            Aim,
            CombatState,
            damage_opponent,
            fire_weapon,
            blast_actors,
        },
        tests.hand_grenade_tests {
            CombatState,
            Projectile,
            HasProjectile,
            weapon_input,
            select_weapon,
            CombatTick,
            Opponent,
            HasOpponent,
            release_live_grenade,
        },
        tests.hazard_tests { CombatState, Opponent, HasOpponent },
        tests.hearing_tests { Projectile, HasProjectile },
        tests.hell_knight_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            damage_opponent,
            choose_attack,
            begin_attack,
            current_profile,
            attack_duration,
            skips_attack_waits,
        },
        tests.idle_work_tests { CombatState, CombatTick, Opponent, HasOpponent },
        tests.impact_tests { CombatState, fire_weapon },
        tests.infantry_melee_tests {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            attack_duration,
            attack_pose_time,
        },
        tests.infighting_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            ProjectileTick,
            damage_opponent,
            opponent_shot,
        },
        tests.item_drop_tests { CombatState },
        tests.liquid_tests { Opponent, HasOpponent },
        tests.loose_ends_tests { CombatState, Opponent, HasOpponent },
        tests.map_mechanics_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            ProjectileTick,
            CombatState,
        },
        tests.monster_chase_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            StepField,
            attack_charge,
            begin_attack,
            damage_opponent,
            ensure_profiles,
            pain_length,
            pain_stagger,
        },
        tests.monster_count_tests { Opponent, HasOpponent, CombatState, damage_opponent },
        tests.monster_gait_tests {
            Opponent,
            HasOpponent,
            CombatState,
            CombatTick,
            frame_step,
            striding,
            choose_walk,
            walk_frames,
            faces_to_attack,
            facing_ideal,
        },
        tests.monster_hull_tests { Opponent, monster_collision, monster_body_key },
        tests.monster_sequence_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            select_death,
            Aim,
            CombatState,
            CombatTick,
            damage_opponent,
            actor_overlap,
            ensure_profiles,
            pain_length,
            pain_stagger,
            StepField,
            death_stride,
            corpse_settled,
            Sheds,
            leaving_of,
        },
        tests.monster_skin_tests {
            Opponent,
            Bloodied,
            damage_opponent,
            raise_patient,
            show_wounds,
        },
        tests.monster_tactics_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            Mends,
            Drops,
            damage_opponent,
            attack_chance,
        },
        tests.mover_push_tests { Opponent, HasOpponent, CombatState, monster_collision },
        tests.mover_ramp_tests { CombatState },
        tests.navigation_budget_tests { CombatTick, CombatState, HasOpponent, Opponent },
        tests.navigation_save_tests { Opponent, HasOpponent, CombatState },
        tests.ogre_attack_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
        },
        tests.particle_field_tests { Projectile, HasProjectile, CombatState },
        tests.passion_arsenal_tests {
            CombatState,
            change_weapon,
            cycle_weapon,
            owns_weapon,
            selected_weapon,
            shot_game,
            weapon_cue,
        },
        tests.patrol_tests { CombatState, CombatTick, Opponent, HasOpponent },
        tests.player_death_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            ProjectileTick,
            line_of_fire,
            blast_actors,
            strike,
            brutal_toward,
            current_profile,
        },
        tests.player_feedback_tests {
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            ProjectileTick,
            fire_weapon,
            weapon_input,
            select_weapon,
            change_weapon,
            cycle_weapon,
            pickup_switch,
            blast_actors,
            strike,
        },
        tests.podium_tests { Opponent, HasOpponent },
        tests.powerup_tests { CombatState, Opponent, HasOpponent, fire_weapon, CombatTick },
        tests.progress_tests { CombatState },
        tests.q1_roster_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            ProjectileTick,
            damage_opponent,
            choose_attack,
            ensure_profiles,
            begin_attack,
            advance_attack,
            attack_event_count,
        },
        tests.q2_attack_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            attack_pose_time,
            attack_charge,
            advance_attack,
            begin_attack,
            choose_attack,
            ensure_profiles,
            crouching,
            damage_opponent,
            muzzle_origin,
            muzzle_flash_age,
            launch_missile,
        },
        tests.q2_presentation_tests { CombatState },
        tests.q2_roster_expansion_tests {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            CombatState,
            CombatTick,
            ProjectileTick,
            damage_opponent,
            choose_attack,
            attack_chance,
        },
        tests.q2_roster_tests { Opponent, HasOpponent, CombatState, CombatTick },
        tests.render_interpolation_tests { Projectile, HasProjectile },
        tests.rotation_tests { CombatState },
        tests.rune_tests { CombatState },
        tests.savegame_tags_tests {
            CombatState,
            Projectile,
            HasProjectile,
            Opponent,
            HasOpponent,
            arm_bot,
        },
        tests.savegame_tests { Opponent, HasOpponent, CombatState },
        tests.secret_door_tests { CombatState },
        tests.shadow_tests { Opponent, HasOpponent },
        tests.shoot_button_tests { CombatState },
        tests.shoot_door_tests { CombatState },
        tests.signal_tests { CombatState },
        tests.speaker_tests { CombatState },
        tests.studio_liveroll_tests { Opponent, HasOpponent },
        tests.telefrag_tests { Opponent, HasOpponent, CombatState, KillBox },
        tests.trail_tests { CombatState, CombatTick, Opponent, HasOpponent },
        tests.train_tests { CombatState },
        tests.turret_tests { Opponent, HasOpponent, Projectile, HasProjectile },
        tests.viewweapon_tests { CombatState, change_weapon },
        tests.weapon_tests {
            CombatState,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            ProjectileTick,
            fire_weapon,
            select_weapon,
        },
    ]
    engine.world.damage ++> [
        scripts.menu_smoke { Damage },
        scripts.player_death_smoke { Damage },
        scripts.q2_presentation_smoke { Damage },
        tests.gameplay_tests { Damage, Heal },
        tests.player_death_tests { Damage },
        tests.player_feedback_tests { Damage, Heal },
        tests.portal_tests { Damage },
        tests.powerup_tests { Damage },
    ]
    engine.world.demise ++> [
        games.deaths { DeathRule, BodyForm, Mortality, HasMortality },
        scripts.gameplay_smoke { Mortality, HasMortality, mortality_of },
        scripts.player_death_smoke { Mortality, HasMortality, mortality_of, body_struck },
        tests.player_death_tests {
            LieDead,
            mortality_of,
            in_touch,
            stand_again,
            body_struck,
            body_gibbed,
        },
    ]
    engine.world.doors ++> [
        editor.document.liveroll { Door, HasDoor },
        editor.studio { Door, HasDoor },
        scripts.area_portal_smoke { Door },
        scripts.bot_combat_smoke { DoorTick },
        scripts.bot_frag_run { DoorTick },
        scripts.bot_obstacle_smoke { Door, HasDoor, DoorMember, DoorTick },
        scripts.bot_think_profile { DoorTick },
        scripts.bot_travel_types_smoke { DoorTick },
        scripts.campaign_flow_smoke { DoorTick },
        scripts.campaign_smoke { Door, HasDoor, DoorTick },
        scripts.chain_audit { Door, HasDoor, DoorMember },
        scripts.chthon_smoke { Door, DoorTick },
        scripts.door_smoke { Door, HasDoor, DoorMember, DoorTick, union_bounds },
        scripts.enemy_mover_smoke { Door, HasDoor },
        scripts.mechanics_smoke { Door, HasDoor, DoorTick },
        scripts.mover_flags_smoke { Door, HasDoor, DoorMember, DoorTick },
        scripts.muzzle_flash_smoke { Door },
        scripts.platform_smoke { Door, HasDoor },
        scripts.platform_walk_smoke { Door, HasDoor, DoorTick },
        scripts.player_death_smoke { Door, HasDoor },
        scripts.profile_campaign_maps { DoorTick, Door, HasDoor },
        scripts.q3dm12_live_player_crash_repro { DoorTick },
        scripts.shoot_door_smoke { Door, HasDoor, DoorMember, DoorTick },
        scripts.validate_buttons { Door, HasDoor, DoorTick },
        scripts.validate_doors { Door, HasDoor, DoorMember, DoorTick },
        scripts.validate_platforms { Door, HasDoor, DoorTick },
        scripts.validate_triggers { Door, HasDoor, DoorTick },
        tests.area_portal_tests { Door, HasDoor },
        tests.bot_obstacle_tests { Door, HasDoor },
        tests.button_tests { Door, HasDoor, load_doors },
        tests.campaign_flow_tests {
            Door,
            HasDoor,
            DoorTick,
            load_doors,
            connect_targets,
            key_text,
            mover_voices,
        },
        tests.campaign_tests { Door, HasDoor, DoorTick, load_doors },
        tests.chthon_tests { Door, HasDoor },
        tests.door_flag_tests { Door, HasDoor, DoorMember, load_doors },
        tests.door_support { load_doors, DoorTick },
        tests.door_tests { Door, HasDoor, DoorMember, door_direction, door_field, field_reach },
        tests.enemy_door_tests { Door, HasDoor, DoorTick },
        tests.enemy_stance_tests { Door, HasDoor },
        tests.exit_tests { load_doors },
        tests.map_mechanics_tests { Door, HasDoor, authored_cue },
        tests.mover_push_tests { Door, HasDoor, DoorTick },
        tests.mover_ramp_tests { Door, HasDoor },
        tests.platform_tests { Door, HasDoor, DoorTick, load_doors },
        tests.player_death_tests { Door, HasDoor, DoorTick },
        tests.progress_tests { load_doors, Door, HasDoor },
        tests.rotation_tests { Door, HasDoor, DoorTick },
        tests.secret_door_tests { connect_targets },
        tests.shoot_button_tests { Door, HasDoor },
        tests.shoot_door_tests { Door, DoorMember, HasDoor, load_doors },
        tests.signal_tests { load_doors, Door, HasDoor },
        tests.step_view_tests { Door, HasDoor, DoorTick },
        tests.studio_liveroll_tests { Door, HasDoor },
        tests.train_support { connect_targets },
        tests.trigger_tests { Door, HasDoor },
    ]
    engine.world.drops ++> [
        games.items { ItemDrop, HasItemDrop, DropsAs, let_fall, ITEM_RADIUS },
        scripts.arena_screens_smoke { TossTick, in_flight },
        tests.item_drop_tests {
            ItemDrop,
            HasItemDrop,
            DropsAs,
            toss_items,
            TossTick,
            in_flight,
            restore_drop,
            dropped_items,
            flight_of,
        },
        tests.savegame_tests { Flight, HasFlight, Carries, let_fall, end_flight },
    ]
    engine.world.environment ++> [
        tests.gameplay_tests { EnvironmentTick },
        tests.player_death_tests { EnvironmentTick },
        tests.powerup_tests { EnvironmentTick },
    ]
    engine.world.exits ++> [
        games.passion.generate { LevelExit, HasExit },
        scripts.campaign_flow_smoke { LevelExit, HasExit, ExitTick },
        scripts.campaign_walkthrough { LevelExit, HasExit, exit_map, exit_spawn },
        scripts.chain_audit { LevelExit, HasExit },
        scripts.exits_smoke { LevelExit, HasExit, exit_map },
        scripts.level_flow_smoke { LevelExit, HasExit },
        scripts.validate_exits { LevelExit, HasExit, exit_map, exit_spawn },
        tests.campaign_flow_tests { LevelExit, HasExit, ExitTick, load_exits },
        tests.exit_tests { LevelExit, HasExit, ExitTick, load_exits, exit_map, exit_spawn },
        tests.finale_tests { exit_map, exit_spawn, exit_cinematic },
        tests.player_death_tests { LevelExit, HasExit, ExitTick },
    ]
    engine.world.finale ++> [
        games.opponents { TeleportTrain, HasTeleportTrain, LeftStanding },
        scripts.finale_smoke {
            TeleportTrain,
            HasTeleportTrain,
            TeleportTrainTick,
            Finale,
            HasFinale,
            FinaleTick,
            telefrag,
            intermission_camera,
            SHUB_TEXT,
        },
        tests.finale_tests {
            TeleportTrain,
            HasTeleportTrain,
            TeleportTrainTick,
            Finale,
            HasFinale,
            FinaleTick,
            telefrag,
            episode_text,
            intermission_camera,
            SHUB_TEXT,
            SHUB_THRASH_LIGHT,
            LeftStanding,
            shub_thrash,
        },
    ]
    engine.world.fixtures ++> [
        games.fixtures { Fixture, HasFixture, FIXTURE_USES, fixture_signal },
        games.opponents { Fixture, HasFixture, Hums },
        scripts.mechanics_smoke { Fixture, HasFixture, FixtureTick },
        scripts.monster_hull_smoke { Hums },
        tests.finale_tests { Fixture, HasFixture },
        tests.lightfx_render_tests { Fixture, HasFixture },
        tests.map_mechanics_tests { Fixture, HasFixture, FixtureTick },
        tests.monster_sequence_tests { Fixture, HasFixture, Hums, FixtureTick },
    ]
    engine.world.flares ++> [
        scripts.flares_smoke { LightFlare, HasFlare },
        tests.flare_tests {
            LightFlare,
            HasFlare,
            FlareSight,
            FlarePlace,
            FlareLens,
            WatchFlares,
            seed_flares,
            FLARE_DEPTH_SLACK,
        },
    ]
    engine.world.flyers ++> [
        games.fixtures { Flyer, HasFlyer, Bomb, HasBomb },
        tests.clock_tests { Flyer, HasFlyer, Bomb, HasBomb, FlyerTick },
    ]
    engine.world.gates ++> [
        scripts.rune_smoke { ApplyGates, CampaignGate, HasGate },
        tests.rune_tests { load_gates, ApplyGates, HasGate, CampaignGate, rune_summary },
    ]
    engine.world.gibs ++> [
        games.gibs { GibRule, GibsInto },
        scripts.arena_screens_smoke { Gib, HasGib, GibTick },
        scripts.monsters_smoke { Gib, HasGib, GibTick },
        scripts.player_death_smoke { Gib, HasGib, GibsInto },
        tests.finale_tests { Gib, HasGib, GibsInto },
        tests.gib_tests { Gib, HasGib, GibsInto, GibTick, throw_gibs },
        tests.monster_sequence_tests { GibRule },
        tests.monster_tactics_tests { GibRule },
        tests.player_death_tests { Gib, HasGib, GibsInto },
    ]
    engine.world.hazards ++> [
        scripts.validate_hazards { Hazard, HasHazard, HazardTick },
        tests.hazard_tests { Hazard, HasHazard, HazardTick, load_hazards },
        tests.player_death_tests { Hazard, HasHazard, HazardTick },
        tests.savegame_tags_tests { Hazard, HasHazard },
    ]
    engine.world.hearing ++> tests.hearing_tests { SoundReach, hearing_rule }
    engine.world.inventory ++> [
        games.q2_layouts { quantity },
        games.weapons { AdjustInventory },
        scripts.arena_screens_smoke { AdjustInventory },
        scripts.bot_combat_smoke { quantity },
        scripts.bot_rocket_jump_smoke { AdjustInventory, quantity },
        scripts.bot_travel_types_smoke { AdjustInventory },
        scripts.campaign_smoke { AdjustInventory, quantity },
        scripts.combat_smoke { AdjustInventory },
        scripts.exits_smoke { quantity },
        scripts.gameplay_smoke { AdjustInventory, quantity },
        scripts.impact_marks_smoke { AdjustInventory },
        scripts.level_flow_smoke { quantity, AdjustInventory },
        scripts.persistence_smoke { AdjustInventory, quantity },
        scripts.player_feedback_smoke { AdjustInventory },
        scripts.q2_presentation_smoke { AdjustInventory },
        scripts.rocket_jump_probe { AdjustInventory },
        scripts.rune_smoke { quantity },
        scripts.weapon_smoke { AdjustInventory },
        scripts.weapon_switch_smoke { AdjustInventory },
        tests.arena_navigation_tests { quantity },
        tests.bot_ai_tests { AdjustInventory },
        tests.bot_tactics_tests { quantity, AdjustInventory },
        tests.campaign_flow_tests { AdjustInventory, quantity },
        tests.campaign_tests { Inventory, AdjustInventory, quantity },
        tests.combat_tests { AdjustInventory, quantity },
        tests.feedback_tests { AdjustInventory },
        tests.gameplay_tests { AdjustInventory, quantity, InventorySlot, ItemStack },
        tests.hand_grenade_tests { AdjustInventory, quantity },
        tests.item_drop_tests { AdjustInventory },
        tests.map_mechanics_tests { quantity, CopyInventory, AdjustInventory },
        tests.passion_arsenal_tests { AdjustInventory, quantity },
        tests.pickup_tests { quantity },
        tests.player_death_tests { quantity },
        tests.player_feedback_tests { AdjustInventory, quantity },
        tests.powerup_tests { AdjustInventory, quantity },
        tests.q2_presentation_tests { AdjustInventory },
        tests.rune_tests { quantity, AdjustInventory, CopyInventory },
        tests.savegame_tags_tests { quantity, AdjustInventory },
        tests.savegame_tests { AdjustInventory, quantity },
        tests.signal_tests { AdjustInventory },
        tests.viewweapon_tests { AdjustInventory },
        tests.weapon_tests { AdjustInventory, quantity },
    ]
    engine.world.level ++> [
        games.fixtures { Level },
        games.items { Level },
        games.levels { Level, load_level, prepare_level },
        games.opponents { Level, spawn_player },
        games.passion.blueprint { asset },
        games.passion.essence { load_level },
        games.passion.generate { Level, prepare_level },
        games.passion.sky { Level },
        launch { Level, spawn_player },
        scripts.aas_smoke { load_level },
        scripts.alias_models_smoke { asset },
        scripts.area_portal_smoke { Level, load_level, spawn_player },
        scripts.arena_match_smoke { load_level },
        scripts.arena_screens_smoke { load_level, spawn_player },
        scripts.berserker_render_smoke { load_level, spawn_player },
        scripts.bot_bodies_smoke { load_level, spawn_player },
        scripts.bot_combat_smoke { load_level },
        scripts.bot_fire_probe { load_level, spawn_player },
        scripts.bot_frag_run { load_level },
        scripts.bot_jump_smoke { load_level },
        scripts.bot_obstacle_smoke { load_level },
        scripts.bot_rocket_jump_smoke { load_level },
        scripts.bot_think_profile { load_level },
        scripts.bot_travel_smoke { load_level },
        scripts.bot_travel_types_smoke { load_level },
        scripts.campaign_flow_smoke { Level, load_level },
        scripts.chain_audit { load_level },
        scripts.chick_render_smoke { load_level, spawn_player },
        scripts.chthon_render_smoke { load_level, spawn_player },
        scripts.chthon_smoke { load_level, spawn_player },
        scripts.combat_smoke { load_level, spawn_player },
        scripts.crouch_smoke { load_level, spawn_player },
        scripts.door_smoke { load_level, spawn_player },
        scripts.engagement_probe { Level, load_level },
        scripts.exits_smoke { load_level, spawn_player },
        scripts.feedback_render_smoke { load_level, spawn_player },
        scripts.finale_smoke { load_level, spawn_player },
        scripts.flares_smoke { Level, load_level },
        scripts.fog_smoke { Level, load_level },
        scripts.gladiator_render_smoke { load_level, spawn_player },
        scripts.health_smoke { load_level },
        scripts.hell_knight_render_smoke { load_level, spawn_player },
        scripts.impact_marks_smoke { load_level, spawn_player },
        scripts.infantry_render_smoke { load_level, spawn_player },
        scripts.mechanics_smoke { Level, load_level, spawn_player },
        scripts.menu_smoke { load_level, spawn_player },
        scripts.models_smoke { asset },
        scripts.monster_hull_smoke { Level, load_level },
        scripts.monsters_smoke { Level, load_level },
        scripts.mover_flags_smoke { load_level },
        scripts.muzzle_flash_smoke { load_level, spawn_player },
        scripts.ogre_render_smoke { load_level, spawn_player },
        scripts.pain_render_smoke { load_level, spawn_player },
        scripts.passion_kits { load_level },
        scripts.patch_lod_smoke { Level, load_level },
        scripts.pickups_smoke { load_level, spawn_player },
        scripts.platform_smoke { load_level },
        scripts.platform_walk_smoke { load_level },
        scripts.player_feedback_smoke { load_level, spawn_player },
        scripts.point_trace_smoke { load_level, spawn_player },
        scripts.portal_smoke { load_level },
        scripts.powerups_smoke { Level, load_level, spawn_player },
        scripts.presentation_smoke { load_level, spawn_player },
        scripts.q3dm12_live_player_crash_repro { load_level, spawn_player },
        scripts.rocket_jump_probe { load_level, spawn_player },
        scripts.rune_smoke { load_level },
        scripts.shoot_door_smoke { load_level },
        scripts.speaker_smoke { load_level, spawn_player },
        scripts.swim_support { Level },
        scripts.swimming_smoke { load_level },
        scripts.train_smoke { Level },
        scripts.traversal_smoke { load_level },
        scripts.turret_smoke { Level, load_level },
        scripts.validate_alias_models { asset },
        scripts.validate_brush_objects { load_level },
        scripts.validate_buttons { load_level },
        scripts.validate_collision_index { load_level, spawn_player },
        scripts.validate_doors { load_level },
        scripts.validate_events { load_level },
        scripts.validate_exits { load_level, spawn_player },
        scripts.validate_hazards { load_level },
        scripts.validate_item_clip { load_level },
        scripts.validate_ladders { load_level },
        scripts.validate_models { asset },
        scripts.validate_monster_clip { load_level },
        scripts.validate_movement { Level, load_level, spawn_player },
        scripts.validate_platforms { load_level },
        scripts.validate_progress { load_level },
        scripts.validate_secret_doors { load_level },
        scripts.validate_swimming { load_level },
        scripts.validate_trains { load_level },
        scripts.validate_traversal { load_level },
        scripts.validate_triggers { load_level },
        scripts.weapon_smoke { Level },
        scripts.world_features_smoke { Level, load_level },
        tests.area_portal_tests { Level, Split, BspArea, Front, Back, BspAreaProbe },
        tests.arena_match_tests { Level },
        tests.attack_timing_tests { Level },
        tests.bot_ai_tests { Level },
        tests.bot_obstacle_tests { Level },
        tests.brush_object_tests { Level },
        tests.campaign_tests { Level },
        tests.chick_tests { Level },
        tests.chthon_tests { Level },
        tests.combat_tests { Level },
        tests.content_pack_tests { asset },
        tests.door_flag_tests { Level },
        tests.enemy_attack_tests { Level },
        tests.enemy_pain_tests { Level },
        tests.finale_tests { Level },
        tests.flare_tests { Level },
        tests.hand_grenade_tests { Level },
        tests.hazard_tests { Level },
        tests.hearing_tests { Level, Split, BspArea, Front, Back },
        tests.hell_knight_tests { Level },
        tests.impact_tests { Split, BspArea, Front, Back, BspMarkSurfaces },
        tests.infantry_melee_tests { Level },
        tests.item_drop_tests { Level },
        tests.level_teardown_tests { Split, BspArea, Front, Back },
        tests.liquid_tests { Level },
        tests.loose_ends_tests { Level },
        tests.map_mechanics_tests { Level },
        tests.model_lighting_tests { Split, BspArea, Front, Back, BspLightPoint },
        tests.monster_chase_tests { Level },
        tests.monster_sequence_tests { Level },
        tests.movement_profile_tests { Level },
        tests.mover_push_tests { Level },
        tests.mover_ramp_tests { Level },
        tests.navigation_save_tests { Level },
        tests.ogre_attack_tests { Level },
        tests.patrol_tests { Level },
        tests.phase2_level_tests { Level, Split, BspArea, Front, Back, Locate, CollectFaces },
        tests.phase3_formats_tests { Level, Split, BspArea, Front, Back },
        tests.podium_tests { Level, BspArea },
        tests.powerup_tests { Level },
        tests.progress_tests { Level },
        tests.q1_roster_tests { Level },
        tests.q2_attack_tests { Level },
        tests.q2_presentation_tests { Level },
        tests.q2_roster_expansion_tests { Level },
        tests.q2_roster_tests { Level },
        tests.rotation_tests { Level },
        tests.rune_tests { Level },
        tests.savegame_tags_tests { Level },
        tests.savegame_tests { Level, BspArea },
        tests.secret_door_tests { Level },
        tests.shoot_button_tests { Level },
        tests.shoot_door_tests { Level },
        tests.signal_tests { Level },
        tests.spawn_filter_tests { Level, prepare_level },
        tests.speaker_tests { Level },
        tests.studio_compile_tests { Level, prepare_level, spawn_player },
        tests.train_tests { Level },
        tests.unstick_tests { unstick },
        tests.weapon_tests { Level },
    ]
    engine.world.light_effects ++> tests.particle_field_tests {
        combat_lights,
        explosion_light,
        missile_light,
        DYNAMIC_LIGHT_LIMIT,
    }
    engine.world.lighting ++> [
        editor.compile.light { Lamp, Occluder, shade },
        games.items { MODEL_LIGHT_GLOW },
        scripts.model_gpu_smoke { Illumination },
        scripts.model_shader_smoke { Illumination },
        scripts.viewweapon_smoke { Lighting },
        scripts.weapon_switch_smoke { Lighting },
        tests.lighting_tests {
            Lamp,
            Lighting,
            ProbeRegion,
            Illumination,
            irradiance,
            load_light_grid,
            shift_light,
            FlashLight,
        },
        tests.model_lighting_tests {
            Lighting,
            FlashLight,
            ModelLight,
            MODEL_LIGHT_VIEW,
            MODEL_LIGHT_MINLIGHT,
            MODEL_LIGHT_FULLBRIGHT,
            MODEL_LIGHT_GLOW,
            QUAKE2_SHADE_REAR,
            load_light_grid,
        },
        tests.particle_field_tests { Lighting },
        tests.studio_lightjob_tests { load_light_grid, LightGrid },
    ]
    engine.world.lightstyles ++> [
        scripts.presentation_smoke { LightStyles, HasLightStyles, LightStyleTick },
        scripts.world_features_smoke { LightStyles, HasLightStyles, LightStyleTick },
        tests.finale_tests { LightStyles, HasLightStyles },
        tests.lightstyle_tests {
            LightSwitch,
            Switches,
            LightStyleTick,
            load_light_styles,
            letter_scale,
            LightRamp,
            Ramps,
        },
    ]
    engine.world.liquids ++> [
        scripts.swim_support { LiquidVolume, HasLiquid },
        scripts.validate_ladders { LiquidVolume, HasLiquid },
        tests.bot_ai_tests { LiquidSpace, LiquidVolume, HasLiquid },
        tests.bot_travel_tests { LiquidProbe },
        tests.liquid_tests {
            LiquidSpace,
            LiquidVolume,
            HasLiquid,
            SampleLiquid,
            TraceLiquid,
            liquid_kind,
            load_liquids,
        },
        tests.monster_move_tests { LiquidProbe },
        tests.movement_profile_tests { load_liquids },
    ]
    engine.world.map_areas ++> [
        scripts.area_portal_smoke { AreaPortal },
        scripts.muzzle_flash_smoke { AreaPortal },
        tests.area_portal_tests {
            AreaMap,
            MapArea,
            AreaPortal,
            HasAreaMap,
            Within,
            Joins,
            FloodAreaConnections,
            area_map_of,
        },
        tests.hearing_tests { AreaPortal },
        tests.studio_bake_tests { AreaMap, AreaPortal },
    ]
    engine.world.missile_trails ++> [
        tests.lightfx_render_tests { EmitTrails },
        tests.particle_field_tests { EmitTrails },
    ]
    engine.world.models ++> [
        editor.model.assembly { lerp_tag, Placement, AnimationClip },
        games.arena_character {
            ModelResource,
            HasModelResource,
            AnimationClip,
            WeaponKit,
            KitPart,
            PlayerRig,
        },
        games.deaths { ModelResource, HasModelResource },
        games.fixtures { ModelResource, HasModelResource, attach_model },
        games.gibs { ModelResource, HasModelResource },
        games.items { ModelResource, HasModelResource, UsesModel, attach_model },
        games.opponents {
            WeaponKit,
            PlayerRig,
            ModelResource,
            HasModelResource,
            HasVisual,
            attach_model,
        },
        repros.native_bot_powerup_shells {
            PlayerRig,
            ModelResource,
            Wears,
            HasVisual,
            GatherModels,
        },
        scripts.area_portal_smoke { GatherModels },
        scripts.arena_match_smoke { ModelResource, PlayerRig, Wears, Holds, WeaponKit },
        scripts.arena_screens_smoke { PlayerRig },
        scripts.berserker_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.bot_bodies_smoke { PlayerRig },
        scripts.bot_fire_probe { PlayerRig },
        scripts.bot_frag_run { PlayerRig },
        scripts.chick_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.gladiator_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.hell_knight_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.infantry_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.model_scene_smoke { ModelResource, HasModelResource, attach_model },
        scripts.ogre_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.pain_render_smoke { ModelResource, HasModelResource, attach_model },
        scripts.passion_look { UsesModel, ModelResource },
        scripts.powerups_smoke { UsesModel, ModelResource },
        scripts.render_benchmark { GatherModels },
        tests.area_portal_tests { ModelResource, attach_model, GatherModels },
        tests.character_tests { Placement },
        tests.finale_tests { ModelResource },
        tests.gib_tests { PlayerRig, ModelResource, GatherModels },
        tests.item_drop_tests { ModelResource, powerup_shaders },
        tests.monster_skin_tests { ModelResource, UsesModel, attach_model },
        tests.player_death_tests { ModelResource },
        tests.player_rig_tests {
            ModelResource,
            GatherModels,
            PlayerRig,
            LerpFrame,
            WeaponKit,
            KitPart,
            HasVisual,
        },
        tests.podium_tests { ModelResource, PlayerRig, WeaponKit, Holds },
        tests.portal_tests { ModelResource, WeaponKit, Holds },
        tests.powerup_tests { ModelResource, GatherModels, attach_model },
        tests.render_interpolation_tests {
            Visual,
            ModelResource,
            HasVisual,
            UsesModel,
            GatherModels,
        },
        tests.shadow_tests { PlayerRig },
        tests.studio_assembly_tests { AnimationClip },
        tests.visual_tests { ModelResource, attach_model, GatherModels },
    ]
    engine.world.monster_count ++> tests.monster_count_tests { monster_total }
    engine.world.monster_move ++> [
        scripts.monster_hull_smoke { StepSpace, WalkMove },
        tests.monster_chase_tests { sweep_entry },
        tests.monster_hull_tests { StepSpace, WalkMove },
        tests.monster_move_tests {
            MonsterBody,
            StepSpace,
            WalkMove,
            MoveToGoal,
            SlideMove,
            anglemod,
            vectoyaw,
        },
    ]
    engine.world.motion ++> tests.render_interpolation_tests { CaptureMotion }
    engine.world.movement ++> [
        scripts.enemy_stance_smoke { SetStance, movement_profile },
        scripts.platform_walk_smoke { MovePlayer },
        scripts.rocket_jump_probe { MovePlayer, movement_profile },
        scripts.validate_ladders { MovePlayer, movement_profile },
        scripts.validate_movement { MovePlayer, movement_profile },
        scripts.validate_swimming { MovePlayer },
        tests.collision_tests { slide, step_slide, MovePlayer, movement_profile },
        tests.crouch_tests { SetStance, movement_profile },
        tests.enemy_stance_tests { SetStance, movement_profile },
        tests.gib_tests { MovePlayer },
        tests.liquid_tests { movement_profile, MovePlayer },
        tests.monster_gait_tests { MovePlayer },
        tests.movement_profile_tests { MovePlayer, SetStance, MovementProfile, movement_profile },
        tests.patch_collision_tests { MovePlayer, MovementProfile, movement_profile },
        tests.player_death_tests { movement_profile },
        tests.player_feedback_tests { MovePlayer, movement_profile },
        tests.powerup_tests { MovePlayer },
        tests.step_view_tests { MovePlayer, movement_profile },
        tests.traversal_tests { MovePlayer, movement_profile },
    ]
    engine.world.mover_ramp ++> tests.mover_ramp_tests {
        MoverRamp,
        q2_mover_ramp,
        ramp_step,
        ramp_rest,
    }
    engine.world.navigation ++> [
        scripts.navigation_smoke { ground_route, walk_edge },
        tests.navigation_budget_tests {
            RouteSearch,
            RouteQueue,
            WalkProbe,
            NavigationGraph,
            walk_edge,
        },
        tests.navigation_hull_tests { ground_route, walk_edge },
        tests.navigation_jump_tests { JumpProbe, RouteSearch, RouteQueue },
        tests.navigation_revision_tests { NavigationGraph, RouteSearch },
        tests.navigation_save_tests { RouteSearch },
        tests.navigation_tests { ground_route, walk_edge },
    ]
    engine.world.opponent_rule ++> [
        games.enemies { OpponentRule, AttackProfile, Gait, Reaction, FrameEvent, Leaving },
        games.opponents { OpponentRule, Gait, Reaction },
        scripts.q2_attack_smoke { rule_profiles },
        scripts.roster_smoke { rule_profiles },
        tests.hell_knight_tests { OpponentRule },
        tests.map_mechanics_tests { OpponentRule },
        tests.monster_chase_tests { OpponentRule },
        tests.monster_hull_tests { OpponentRule },
        tests.monster_move_tests { OpponentRule },
        tests.monster_sequence_tests { Reaction },
        tests.mover_push_tests { OpponentRule },
        tests.q2_attack_tests { AttackProfile, rule_profiles },
    ]
    engine.world.particle_field ++> [
        scripts.campaign_flow_smoke { particle_field },
        scripts.feedback_render_smoke { particle_field },
        scripts.model_gpu_smoke { particle_field, spark_spray },
        tests.effect_quads_tests { particle_field },
        tests.feedback_tests { particle_field, particle_state, PARTICLE_LIMIT },
        tests.impact_tests { particle_field },
        tests.lightfx_render_tests { Particle, particle_field, PARTICLE_QUAKE2 },
        tests.particle_field_tests {
            Particle,
            particle_field,
            particle_state,
            puff_state,
            quake_rocket_trail,
            quake2_diminishing_trail,
            quake2_particle,
            quake2_bfg_particles,
            quake3_smoke_trail,
            quake_trail_kind,
            PARTICLE_FIRE,
            PARTICLE_EXPLODE,
            PARTICLE_EXPLODE2,
            PARTICLE_BLOB2,
            PARTICLE_GRAV,
            PARTICLE_STATIC,
            PARTICLE_SLOWGRAV,
            PARTICLE_QUAKE2,
            QUAKE_RAMP1,
            QUAKE_RAMP3,
        },
        tests.player_feedback_tests { particle_field },
        tests.traversal_tests { particle_field },
    ]
    engine.world.particles ++> [
        scripts.bot_bodies_smoke { Explosion, HasExplosion, SPAWN_EFFECT_KIND },
        scripts.effects_gallery {
            ParticleTick,
            Explosion,
            HasExplosion,
            ShotTrail,
            HasTrail,
            explode,
            quake3_missile_hit_wall,
            rail_trail,
            beam_trail,
            impact_spray,
            impact_mark,
        },
        scripts.feedback_render_smoke { ParticleTick },
        scripts.impact_marks_smoke {
            HasMark,
            ImpactMark,
            HasImpactSound,
            ImpactSound,
            ParticleTick,
        },
        scripts.player_feedback_smoke { explode, ParticleTick, HasExplosion, HasTrail },
        scripts.render_benchmark { explode, rail_trail, beam_trail, impact_spray, impact_mark },
        tests.chthon_tests { ShotTrail, HasTrail },
        tests.effect_quads_tests {
            ImpactMark,
            HasMark,
            ShotTrail,
            HasTrail,
            Explosion,
            HasExplosion,
        },
        tests.feedback_tests { ParticleTick, impact_spray },
        tests.hearing_tests { Explosion, HasExplosion, ImpactSound, HasImpactSound },
        tests.impact_tests {
            ImpactMark,
            HasMark,
            ImpactSound,
            HasImpactSound,
            Explosion,
            HasExplosion,
            ParticleTick,
            impact_spray,
            missile_hit_flesh,
            ricochet_sound,
            wall_impact,
            impact_mark,
            MAX_MARK_POLYS,
            HasMarkSurfaces,
            mark_axes,
        },
        tests.lightfx_render_tests { ParticleTick },
        tests.particle_field_tests {
            Explosion,
            HasExplosion,
            ParticleTick,
            explode,
            impact_spray,
            wall_impact,
            blast_kind,
        },
        tests.player_feedback_tests {
            ShotTrail,
            HasTrail,
            Explosion,
            HasExplosion,
            ImpactSound,
            HasImpactSound,
        },
        tests.q1_roster_tests { HasTrail, ShotTrail },
        tests.q2_roster_expansion_tests { HasTrail, ShotTrail },
        tests.q2_roster_tests { HasTrail, ShotTrail, ParticleTick },
        tests.shadow_tests { ImpactMark, HasMark },
        tests.traversal_tests {
            Explosion,
            HasExplosion,
            teleport_splash,
            spawn_effect,
            SPAWN_EFFECT_KIND,
        },
    ]
    engine.world.patrols ++> [
        games.opponents { Patrols, Holds },
        scripts.monsters_smoke { Patrols, Holds, PatrolTick },
        scripts.profile_campaign_maps { PatrolTick },
        tests.patrol_tests { Patrols, Holds, PatrolTick },
    ]
    engine.world.pickups ++> [
        editor.document.liveroll { Pickup, HasPickup },
        editor.studio { Pickup, HasPickup },
        games.items {
            PickupRule,
            Pickup,
            HasPickup,
            ItemTeam,
            start_item_team,
            TeamMember,
            InTeam,
            item_view,
            drop_to_floor,
        },
        games.opponents { Pickup, HasPickup },
        scripts.arena_ladder_walkthrough { Pickup, HasPickup },
        scripts.arena_screens_smoke { PickupTick, Pickup, HasPickup },
        scripts.bot_bodies_smoke { PickupTick, Pickup, HasPickup },
        scripts.bot_combat_smoke { PickupTick },
        scripts.bot_fire_probe { PickupTick },
        scripts.bot_frag_run { PickupTick },
        scripts.bot_travel_types_smoke { PickupTick },
        scripts.campaign_smoke { Pickup, HasPickup, PickupTick },
        scripts.passion_look { Pickup, HasPickup },
        scripts.pickups_app_smoke { Pickup, HasPickup },
        scripts.pickups_smoke { Pickup, HasPickup, PickupTick },
        scripts.player_death_smoke { Pickup, HasPickup },
        scripts.powerups_smoke { Pickup, HasPickup, PickupTick },
        scripts.q3dm12_live_player_crash_repro { PickupTick },
        scripts.rune_smoke { Pickup, HasPickup, PickupTick },
        scripts.validate_item_clip { Pickup, HasPickup, PickupTick },
        tests.arena_contact_index_tests { Pickup, PickupRule, HasPickup },
        tests.arena_navigation_tests { Pickup, PickupRule, HasPickup },
        tests.bot_ai_tests { Pickup, PickupRule, HasPickup },
        tests.bot_obstacle_tests { Pickup, PickupRule, HasPickup },
        tests.item_drop_tests {
            PickupRule,
            Pickup,
            HasPickup,
            PickupTick,
            ItemTeam,
            TeamMember,
            InTeam,
            respawn_wait,
            start_item_team,
            remove_pickup,
        },
        tests.map_mechanics_tests { Pickup, PickupRule, HasPickup },
        tests.monster_tactics_tests { Pickup, HasPickup },
        tests.mover_push_tests { Pickup, PickupRule, HasPickup, item_view, drop_to_floor },
        tests.pickup_tests {
            Pickup,
            PickupRule,
            PickupTick,
            HasPickup,
            pickup_contact,
            touch_reach,
        },
        tests.player_death_tests { Pickup, HasPickup, PickupRule, PickupTick },
        tests.player_feedback_tests { Pickup, HasPickup, PickupTick },
        tests.powerup_tests { Pickup, PickupRule, HasPickup, PickupTick },
        tests.rune_tests { Pickup, HasPickup, PickupTick },
        tests.savegame_tags_tests { Pickup, PickupRule, HasPickup },
        tests.savegame_tests { Pickup, PickupRule, HasPickup },
        tests.studio_liveroll_tests { Pickup, PickupRule, HasPickup },
        tests.weapon_tests { Pickup, HasPickup, PickupTick },
    ]
    engine.world.player_rig ++> [
        games.arena_character { rig_clips, dress_rig },
        games.opponents { rig_sound_paths },
        scripts.bot_bodies_smoke { ANIM_LEGS_RUN, ANIM_LEGS_BACK, ANIM_BOTH_DEATH1 },
        tests.player_death_tests { dress_rig, rig_clips },
        tests.player_rig_tests {
            PoseRig,
            rig_clips,
            dress_rig,
            hold_kit,
            run_lerp_frame,
            swing_angle,
            movement_dir,
            rig_sound,
            ANIM_LEGS_IDLE,
            ANIM_LEGS_RUN,
            ANIM_LEGS_BACK,
            ANIM_LEGS_JUMP,
            ANIM_LEGS_LAND,
            ANIM_LEGS_TURN,
            ANIM_LEGS_BACKWALK,
            ANIM_TORSO_ATTACK,
            ANIM_TORSO_ATTACK2,
            ANIM_TORSO_STAND,
            ANIM_TORSO_STAND2,
            ANIM_TORSO_DROP,
            ANIM_TORSO_RAISE,
            ANIM_TORSO_GESTURE,
            ANIM_BOTH_DEATH1,
        },
        tests.podium_tests {
            dress_rig,
            rig_clips,
            hold_kit,
            ANIM_TORSO_GESTURE,
            ANIM_TORSO_STAND,
            ANIM_LEGS_IDLE,
        },
        tests.portal_tests { dress_rig, rig_clips, ANIM_LEGS_IDLE, ANIM_LEGS_RUN },
    ]
    engine.world.podium ++> [
        games.opponents { Podium, HasPodium, Poses, Portrays, Wields, podium_figure },
        tests.podium_tests {
            Podium,
            HasPodium,
            Figure,
            Poses,
            Portrays,
            Wields,
            Stands,
            PodiumTick,
            podium_figure,
            raise_podium,
            arena_intermission,
        },
    ]
    engine.world.portals ++> [
        scripts.portal_smoke { PortalSurface, HasPortal, surface_plane },
        tests.portal_tests { PortalSurface, HasPortal, portal_view, perpendicular, load_portals },
    ]
    engine.world.powerups ++> [
        games.items { powerup_rule },
        repros.native_bot_powerup_shells { Powerup, Empowered },
        scripts.arena_screens_smoke { GrantPowerup },
        scripts.bot_bodies_smoke { GrantPowerup },
        scripts.powerups_smoke { PowerupTick, UseItem, powerup_left, owned_items },
        scripts.q2_presentation_smoke { Powerup, Empowered },
        tests.arena_navigation_tests { powerup_left },
        tests.item_drop_tests { Powerup, Empowered, powerup_left },
        tests.map_mechanics_tests { GrantPowerup, powerup_left },
        tests.player_rig_tests { GrantPowerup },
        tests.powerup_tests {
            Powerup,
            Empowered,
            GrantPowerup,
            PowerupTick,
            UseItem,
            effect,
            powerup_left,
            damage_scale,
            owned_items,
        },
        tests.savegame_tags_tests { GrantPowerup, powerup_left },
        tests.shadow_tests { Powerup, Empowered },
    ]
    engine.world.pusher ++> tests.mover_push_tests { Pushable, HullStep, push_move, riders_of }
    engine.world.reflection ++> [
        games.opponents { HasBody, Carries, player_body },
        scripts.player_death_smoke { PlayerBody, HasBody },
        tests.player_death_tests { HasBody, player_body, show_body, follow_body },
        tests.portal_tests { HasBody, Carries, player_body, show_body, follow_body },
    ]
    engine.world.rotators ++> [
        scripts.bot_frag_run { RotatorTick },
        scripts.bot_travel_types_smoke { RotatorTick },
        scripts.mechanics_smoke { Rotator, HasRotator, RotatorTick },
        scripts.profile_campaign_maps { RotatorTick, Rotator, HasRotator },
        tests.mover_push_tests { RotatorTick, load_rotators },
        tests.rotation_tests { Rotator, HasRotator, RotatorTick, load_rotators },
        tests.savegame_tags_tests { Rotator, HasRotator },
    ]
    engine.world.secret_doors ++> tests.secret_door_tests { load_secret_doors }
    engine.world.shadows ++> tests.shadow_tests {
        CastShadows,
        ShadowCut,
        shadow_caster,
        shadow_strength,
        SHADOW_MARK,
        SHADOW_RADIUS,
        SHADOW_DISTANCE,
    }
    engine.world.shooters ++> [
        scripts.mechanics_smoke { Shooter, HasShooter, ShooterTick },
        tests.map_mechanics_tests {
            Shooter,
            HasShooter,
            ShooterTick,
            load_shooters,
            move_direction,
        },
        tests.savegame_tags_tests { Shooter, HasShooter },
    ]
    engine.world.signals ++> [
        editor.studio { Signal, Fire, HasSignal },
        games.items { Signal, HasSignal },
        games.levels { HasSignal },
        games.opponents { Signal, HasSignal },
        games.passion.generate { HasSignal },
        scripts.bot_obstacle_smoke { Signal, Targets, SignalTick },
        scripts.campaign_flow_smoke { Signal, HasSignal, Fire, SignalTick },
        scripts.campaign_smoke { SignalTick, progress_for },
        scripts.campaign_walkthrough { Signal, Targets, Fire },
        scripts.chain_audit { Signal, HasSignal, chain_notes },
        scripts.chthon_smoke { Fire },
        scripts.door_smoke { Signal },
        scripts.mechanics_smoke { Signal, HasSignal, SignalTick },
        scripts.speaker_smoke { Fire },
        scripts.validate_buttons { Signal, HasSignal },
        scripts.validate_events { Signal, HasSignal, SignalTick, Fire },
        scripts.validate_progress { Signal, HasSignal, Fire, progress_for },
        tests.area_portal_tests { Fire },
        tests.bot_obstacle_tests { Signal, Targets },
        tests.brush_object_tests { Signal, Targets, Fire },
        tests.button_tests { Signal, Targets },
        tests.campaign_flow_tests { Signal, HasSignal, Targets, Fire, chain_notes },
        tests.campaign_tests { Signal, HasSignal, Targets, Fire },
        tests.chthon_tests { Signal, HasSignal, Targets },
        tests.clock_tests { Signal, Targets },
        tests.combat_tests { Signal, Targets, Fire },
        tests.door_tests { chain_notes },
        tests.finale_tests { Signal, Targets },
        tests.hazard_tests { Fire },
        tests.hearing_tests { Fire },
        tests.loose_ends_tests { Signal },
        tests.map_mechanics_tests { Signal, HasSignal, Targets, Kills, Fire, counter_text },
        tests.patrol_tests { Signal, Targets },
        tests.progress_tests { Signal, HasSignal, Fire, progress_for, progress_summary },
        tests.rune_tests { Signal, Targets },
        tests.savegame_tags_tests { progress_for },
        tests.secret_door_tests { Signal, Targets },
        tests.shoot_button_tests { Signal, Targets },
        tests.shoot_door_tests { Signal, Targets },
        tests.signal_tests { Signal, Targets, Fire, HasSignal, SignalTick },
        tests.spawn_filter_tests { Signal, HasSignal, SignalTick, progress_for },
        tests.speaker_tests { Fire },
        tests.studio_bake_tests { Fire },
        tests.train_tests { Signal, Targets },
        tests.trigger_tests { SignalTick },
    ]
    engine.world.spawns ++> tests.spawn_filter_tests { active_entities }
    engine.world.speakers ++> [
        games.fixtures { Speaker, HasSpeaker },
        games.opponents { Speaker, HasSpeaker },
        scripts.mechanics_smoke { Speaker, HasSpeaker },
        scripts.monster_hull_smoke { Speaker },
        scripts.speaker_smoke { Speaker, HasSpeaker, SpeakerTick },
        tests.chthon_tests { Speaker },
        tests.enemy_sound_tests { Speaker, HasSpeaker },
        tests.gib_tests { Speaker },
        tests.hearing_tests { Speaker, HasSpeaker },
        tests.monster_sequence_tests { HasSpeaker, Speaker },
        tests.q1_roster_tests { Speaker, HasSpeaker },
        tests.q2_attack_tests { Speaker },
        tests.q2_roster_tests { Speaker, HasSpeaker },
        tests.savegame_tags_tests { Speaker, HasSpeaker },
        tests.speaker_tests { Speaker, HasSpeaker, SpeakerTick, load_speakers },
    ]
    engine.world.targets ++> [
        scripts.campaign_flow_smoke { TargetTick },
        scripts.mechanics_smoke { TargetEvent, HasTarget, TargetTick },
        scripts.profile_campaign_maps { TargetTick },
        scripts.q2_presentation_smoke { help_for },
        tests.idle_work_tests { TargetEvent, HasTarget, TargetTick },
        tests.loose_ends_tests { TargetEvent, HasTarget, TargetTick },
        tests.map_mechanics_tests { TargetEvent, HasTarget, TargetTick, HasHelp, HelpComputer },
        tests.q2_presentation_tests { TargetEvent, HasTarget, TargetTick, help_for, carry_help },
    ]
    engine.world.teardown ++> [
        games.passion.essence { destroy_graph, level_roots },
        games.passion.generate { destroy_graph, level_roots },
        tests.level_teardown_tests { Teardown, destroy_graph, collision_roots },
    ]
    engine.world.trail ++> [
        tests.monster_chase_tests { TrailTick },
        tests.trail_tests { TrailMark, Crumb, TrailTick, trail_of, next_crumb },
    ]
    engine.world.trains ++> [
        games.opponents { TrackPoint, HasTrack },
        scripts.bot_obstacle_smoke { ShootMover },
        scripts.campaign_flow_smoke { Train, HasTrain, TrainTick },
        scripts.campaign_smoke { ShootMover },
        scripts.chain_audit { Train, HasTrain },
        scripts.monsters_smoke { TrackPoint },
        scripts.profile_campaign_maps { TrainTick, Train, HasTrain },
        scripts.shoot_door_smoke { ShootMover },
        scripts.train_smoke { Train, HasTrain, TrainTick },
        scripts.validate_secret_doors { Train, HasTrain, TrainTick },
        scripts.validate_trains { Train, HasTrain, TrainTick },
        tests.actor_body_integration_tests { Train, HasTrain, TrainTick },
        tests.campaign_flow_tests { Train, HasTrain, TrainTick, load_trains },
        tests.clock_tests { TrackPoint, TrackNext, HasTrack },
        tests.finale_tests { TrackPoint, HasTrack, TrackNext },
        tests.idle_work_tests { Train, HasTrain, TrainTick },
        tests.patrol_tests { TrackPoint, TrackNext, HasTrack },
        tests.secret_door_tests { Train, HasTrain, TrainTick, ShootMover, BlastMover },
        tests.shoot_button_tests { ShootMover, BlastMover },
        tests.shoot_door_tests { ShootMover, BlastMover },
        tests.train_support { load_trains },
        tests.train_tests { Train, HasTrain, TrainTick },
    ]
    engine.world.traversal ++> [
        scripts.arena_navigation_smoke { HasTraversal, Traversal },
        scripts.campaign_flow_smoke { TraversalTick, TeleportMonsters },
        scripts.chain_audit { Traversal, HasTraversal },
        scripts.finale_smoke { Traversal, HasTraversal },
        scripts.profile_campaign_maps { TeleportMonsters },
        scripts.traversal_smoke { Traversal, HasTraversal },
        scripts.validate_traversal {
            Traversal,
            Destination,
            HasTraversal,
            ArrivesAt,
            TraversalTick,
        },
        tests.arena_contact_index_tests { Traversal, Destination, ArrivesAt, HasTraversal },
        tests.arena_navigation_tests { Traversal, Destination, HasTraversal, ArrivesAt },
        tests.campaign_flow_tests {
            Traversal,
            Destination,
            HasTraversal,
            ArrivesAt,
            TraversalTick,
            TeleportMonsters,
        },
        tests.crouch_tests { Traversal, Destination, ArrivesAt, HasTraversal, TraversalTick },
        tests.map_mechanics_tests {
            Traversal,
            HasTraversal,
            TraversalTick,
            Destination,
            ArrivesAt,
        },
        tests.player_death_tests { Traversal, Destination, HasTraversal, ArrivesAt, TraversalTick },
        tests.telefrag_tests { Traversal, Destination, ArrivesAt, HasTraversal, TraversalTick },
        tests.traversal_tests {
            Traversal,
            Destination,
            HasTraversal,
            ArrivesAt,
            TraversalTick,
            load_traversal,
        },
    ]
    engine.world.triggers ++> [
        scripts.bot_obstacle_smoke { TriggerTick },
        scripts.campaign_walkthrough { TouchTrigger, HasTrigger },
        scripts.chain_audit { TouchTrigger, HasTrigger },
        scripts.door_smoke { TouchTrigger, HasTrigger, Activates },
        scripts.mechanics_smoke { TouchTrigger, HasTrigger },
        scripts.profile_campaign_maps { MonsterJumpTick },
        scripts.validate_progress { TouchTrigger, HasTrigger, Activates, TriggerTick },
        scripts.validate_triggers { TouchTrigger, HasTrigger, TriggerTick },
        tests.bot_obstacle_tests { TouchTrigger, HasTrigger, TriggerTick },
        tests.campaign_flow_tests { load_triggers },
        tests.crouch_tests { TouchTrigger, HasTrigger, TriggerTick },
        tests.exit_tests { load_triggers, TriggerTick },
        tests.idle_work_tests { MonsterJump, HasMonsterJump, MonsterJumpTick },
        tests.loose_ends_tests { TouchTrigger, HasTrigger, TriggerTick },
        tests.map_mechanics_tests {
            TouchTrigger,
            HasTrigger,
            Activates,
            TriggerTick,
            ShootTrigger,
            MonsterJump,
            HasMonsterJump,
            MonsterJumpTick,
            load_triggers,
        },
        tests.player_death_tests { TouchTrigger, HasTrigger, TriggerTick },
        tests.savegame_tags_tests { TouchTrigger, HasTrigger },
        tests.trigger_support { TriggerTick },
        tests.trigger_tests { TouchTrigger, HasTrigger, load_triggers },
    ]
    engine.world.turrets ++> [
        games.opponents { link_turret_drivers },
        scripts.turret_smoke {
            Turret,
            HasTurret,
            TurretBase,
            Mounts,
            Mans,
            TurretTick,
            turret_axes,
        },
        tests.mover_push_tests { Turret, HasTurret, TurretTick },
        tests.turret_tests {
            Turret,
            HasTurret,
            Mans,
            TurretTick,
            link_turret_drivers,
            snap_eighths,
        },
    ]
    engine.world.vitals ++> [
        tests.player_death_tests { VoiceTick, q3_gibbed },
        tests.player_feedback_tests { CrashLand, VoiceTick },
    ]
    engine.world.wading ++> [
        scripts.arena_match_smoke { ImmerseBots },
        scripts.arena_screens_smoke { ImmerseBots },
        scripts.bot_bodies_smoke { ImmerseBots },
        scripts.bot_combat_smoke { ImmerseBots },
        scripts.bot_fire_probe { ImmerseBots },
        scripts.bot_frag_run { ImmerseBots },
        scripts.bot_jump_smoke { ImmerseBots },
        scripts.bot_obstacle_smoke { ImmerseBots },
        scripts.bot_render_profile { ImmerseBots },
        scripts.bot_rocket_jump_smoke { ImmerseBots },
        scripts.bot_think_profile { ImmerseBots },
        scripts.bot_travel_smoke { ImmerseBots },
        scripts.bot_travel_types_smoke { ImmerseBots },
        tests.bot_ai_tests { ImmerseBots },
        tests.liquid_tests { ImmerseBots },
    ]
    engine.world.weapons ++> [
        editor.model.assembly { ViewWeaponRule },
        editor.studio { ViewWeaponRule },
        games.q2_layouts { WeaponRule },
        games.viewweapons { ViewWeaponRule, passion_slot },
        games.weapons { WeaponRule, passion_slot },
        tests.feedback_tests { WeaponRule },
        tests.passion_arsenal_tests { owned_kind, passion_slot },
        tests.studio_assembly_tests { ViewWeaponRule },
        tests.viewweapon_tests { ViewWeaponRule, GunAnimation, grenade_frame, switch_frame },
    ]
    engine.world.world ++> [
        editor.document.liveroll { World },
        editor.studio { move_to_area },
        games.arena_character { World },
        games.deaths { World, Player },
        games.dev.arena { World, Area, Portal, Player, Surface, move_to_area },
        games.fixtures { World, Entity, move_to_area },
        games.gibs { World, Entity },
        games.items { World, move_to_area },
        games.levels { World },
        games.opponents { World, move_to_area },
        games.passion.essence { World },
        games.passion.generate { World },
        games.passion.run { Player },
        games.q2_layouts { Player },
        games.weapons { Player },
        launch { World },
        repros.native_bot_powerup_shells { World, Area, move_to_area },
        scripts.aas_smoke { World },
        scripts.area_portal_smoke { World },
        scripts.arena_ladder_walkthrough { World, Player },
        scripts.arena_match_smoke { World, Player },
        scripts.arena_navigation_smoke { World },
        scripts.arena_screens_smoke { World, Player },
        scripts.attack_timing_smoke { World, Player },
        scripts.berserker_render_smoke { World, move_to_area },
        scripts.bot_bodies_smoke { World, Player, Entity },
        scripts.bot_combat_smoke { World, Player },
        scripts.bot_fire_probe { World, Player },
        scripts.bot_frag_run { World, Player },
        scripts.bot_jump_smoke { World, Player },
        scripts.bot_obstacle_smoke { World, Player },
        scripts.bot_render_profile { World, Player },
        scripts.bot_rocket_jump_smoke { World, Player },
        scripts.bot_think_profile { World, Player },
        scripts.bot_travel_smoke { World, Player },
        scripts.bot_travel_types_smoke { World, Player },
        scripts.campaign_flow_smoke { World, Player },
        scripts.campaign_smoke { World, Player },
        scripts.campaign_walkthrough { World, Player },
        scripts.chain_audit { World },
        scripts.chick_render_smoke { World, move_to_area },
        scripts.chthon_render_smoke { World },
        scripts.chthon_smoke { World },
        scripts.cinematic_smoke { World, Player },
        scripts.combat_smoke { World },
        scripts.crouch_smoke { World },
        scripts.door_smoke { World },
        scripts.effects_gallery { World, Player },
        scripts.enemy_stance_smoke { World, Player },
        scripts.engagement_probe { World, Player },
        scripts.exits_smoke { World },
        scripts.feedback_render_smoke { World },
        scripts.finale_smoke { World },
        scripts.flares_smoke { World },
        scripts.fog_smoke { World },
        scripts.frame_spike_probe { World, Player },
        scripts.gameplay_smoke { World, Player },
        scripts.gladiator_render_smoke { World, move_to_area },
        scripts.health_smoke { World, Player },
        scripts.hell_knight_render_smoke { World, move_to_area },
        scripts.impact_marks_smoke { World },
        scripts.infantry_render_smoke { World, move_to_area },
        scripts.level_change_leak_probe { World, Player },
        scripts.level_flow_smoke { World, Player },
        scripts.loading_screen_smoke { World, Player },
        scripts.map_sweep { World, Player },
        scripts.mechanics_smoke { World, Player },
        scripts.menu_smoke { World },
        scripts.model_gpu_smoke { World },
        scripts.model_scene_smoke { World, Area, Actor, move_to_area },
        scripts.monster_hull_smoke { World, Player },
        scripts.monsters_smoke { World, Player },
        scripts.mover_flags_smoke { World },
        scripts.muzzle_flash_smoke { World },
        scripts.navigation_smoke { World, Player },
        scripts.ogre_render_smoke { World, move_to_area },
        scripts.pain_render_smoke { World, move_to_area },
        scripts.passion_kits { World },
        scripts.passion_look { World, Player },
        scripts.patch_lod_smoke { World },
        scripts.persistence_smoke { World, Player },
        scripts.pickups_app_smoke { World, Player },
        scripts.pickups_smoke { World },
        scripts.platform_smoke { World, Player },
        scripts.platform_walk_smoke { World, Player },
        scripts.player_death_smoke { World, Player },
        scripts.player_feedback_smoke { World },
        scripts.point_trace_smoke { World },
        scripts.portal_smoke { World },
        scripts.powerups_smoke { World },
        scripts.presentation_smoke { World },
        scripts.profile_campaign_maps { World, Player, ThinkPass },
        scripts.profile_gameplay { World, Player },
        scripts.profile_model_lighting { World, Player },
        scripts.profile_navigation { World, Player },
        scripts.projectile_scene_smoke { World },
        scripts.q2_attack_smoke { World, Player },
        scripts.q2_presentation_smoke { World, Player },
        scripts.q3dm12_live_player_crash_repro { World, Player },
        scripts.render_benchmark { World, Player },
        scripts.rocket_jump_probe { World },
        scripts.rune_smoke { World, Player },
        scripts.shoot_door_smoke { World },
        scripts.speaker_smoke { World },
        scripts.swimming_smoke { World, Player },
        scripts.train_smoke { Player },
        scripts.traversal_smoke { World, Player },
        scripts.turret_smoke { World, Player },
        scripts.validate_brush_objects { World, Player },
        scripts.validate_buttons { World },
        scripts.validate_collision_index { World },
        scripts.validate_doors { World },
        scripts.validate_events { World, Player },
        scripts.validate_exits { World },
        scripts.validate_hazards { World, Player },
        scripts.validate_item_clip { World, Player },
        scripts.validate_ladders { World, Player },
        scripts.validate_monster_clip { World },
        scripts.validate_movement { World, Player },
        scripts.validate_platforms { World, Player },
        scripts.validate_progress { World, Player },
        scripts.validate_secret_doors { World, Player },
        scripts.validate_swimming { World, Player },
        scripts.validate_trains { World, Player },
        scripts.validate_traversal { World, Player },
        scripts.validate_triggers { World },
        scripts.viewweapon_smoke { Player },
        scripts.weapon_smoke { World, Player },
        scripts.weapon_switch_smoke { Player },
        scripts.world_features_smoke { World },
        tests.actor_body_integration_tests { World, Player },
        tests.area_portal_tests { Player, World, Actor, move_to_area },
        tests.arena_contact_index_tests { World },
        tests.arena_jump_movement_tests { World, Player },
        tests.arena_match_tests { World, Player },
        tests.arena_navigation_tests { World },
        tests.attack_timing_tests { World, Player },
        tests.bot_ai_tests { World, Player },
        tests.bot_obstacle_tests { World, Player },
        tests.bot_tactics_tests { World, Player },
        tests.bot_travel_tests { World, Player },
        tests.brush_object_tests { Player },
        tests.button_tests { World },
        tests.campaign_flow_tests { World, Player },
        tests.campaign_tests { Player, World },
        tests.chick_tests { World, Player },
        tests.chthon_tests { World, Player },
        tests.clock_tests { World, Player },
        tests.collision_tests { Player },
        tests.combat_tests { World, Player },
        tests.crouch_tests { Player, World },
        tests.dodge_tests { World, Player },
        tests.door_flag_tests { World, Player },
        tests.door_support { World, Player },
        tests.effect_quads_tests { World, Player },
        tests.enemy_aim_tests { World, Player },
        tests.enemy_attack_tests { World, Player },
        tests.enemy_door_tests { Player },
        tests.enemy_pain_tests { World, Player },
        tests.enemy_sound_tests { World, Player },
        tests.enemy_stance_tests { World, Player },
        tests.exit_tests { World },
        tests.feedback_tests { World, Player },
        tests.finale_tests { World, Player },
        tests.flare_tests { World },
        tests.gameplay_tests { Actor, Player },
        tests.gib_tests { World, Area, move_to_area, Player },
        tests.hand_grenade_tests { World, Player },
        tests.hazard_tests { Player },
        tests.hearing_tests { World },
        tests.hell_knight_tests { World, Player },
        tests.idle_work_tests { World, Player },
        tests.impact_tests { World, Player },
        tests.infantry_melee_tests { World, Player },
        tests.infighting_tests { World, Player },
        tests.item_drop_tests { World, Player, Area, move_to_area },
        tests.level_teardown_tests { World },
        tests.lightfx_render_tests { World },
        tests.lightstyle_tests { World },
        tests.liquid_tests { World, Player },
        tests.loose_ends_tests { World, Player },
        tests.map_mechanics_tests { World, Player },
        tests.monster_chase_tests { World, Player },
        tests.monster_count_tests { World },
        tests.monster_gait_tests { World, Player },
        tests.monster_sequence_tests { World, Player },
        tests.monster_skin_tests { Player },
        tests.monster_tactics_tests { World, Player },
        tests.movement_profile_tests { Player },
        tests.mover_push_tests { World, Player },
        tests.mover_ramp_tests { Player },
        tests.navigation_budget_tests { World, Player },
        tests.navigation_save_tests { World, Player },
        tests.ogre_attack_tests { World, Player },
        tests.particle_field_tests { World, Player },
        tests.passion_arsenal_tests { Player },
        tests.patch_collision_tests { Player },
        tests.patrol_tests { World, Player },
        tests.phase1_tests {
            World,
            Area,
            Portal,
            In,
            Player,
            Entity,
            ThinkPass,
            VisPass,
            portal_visible,
            area_containing,
            area_of,
            move_to_area,
        },
        tests.phase2_level_tests { World },
        tests.phase3_formats_tests { World },
        tests.pickup_tests { World, Player },
        tests.platform_tests { World, Player },
        tests.player_death_tests { World, Player, Area, move_to_area },
        tests.player_feedback_tests { World, Player },
        tests.player_rig_tests { World, Area, Player, move_to_area },
        tests.podium_tests { World, Player },
        tests.portal_tests { World, Player },
        tests.powerup_tests { World, Player, Area, move_to_area },
        tests.progress_tests { World, Player },
        tests.q1_roster_tests { World, Player },
        tests.q2_attack_tests { World, Player },
        tests.q2_presentation_tests { World, Player },
        tests.q2_roster_expansion_tests { World, Player },
        tests.q2_roster_tests { World, Player },
        tests.render_interpolation_tests { World, Area, Entity, Player, Occupied, move_to_area },
        tests.rotation_tests { World, Player },
        tests.rune_tests { World, Player },
        tests.savegame_tags_tests { World, Player },
        tests.savegame_tests { World, Player },
        tests.secret_door_tests { World, Player },
        tests.shadow_tests { World, Player },
        tests.shoot_button_tests { Player },
        tests.shoot_door_tests { Player, World },
        tests.signal_tests { World, Player },
        tests.spawn_filter_tests { World },
        tests.speaker_tests { World, Player },
        tests.step_view_tests { Player },
        tests.studio_bake_tests { World },
        tests.studio_compile_tests { World },
        tests.studio_liveroll_tests { World },
        tests.telefrag_tests { Player, World },
        tests.trail_tests { World, Player },
        tests.train_tests { Player },
        tests.travel_table_tests { World },
        tests.traversal_tests { World, Player },
        tests.turret_tests { World, Player },
        tests.view_sway_tests { Player },
        tests.viewweapon_tests { Player },
        tests.visual_tests { World, Area, Actor, move_to_area },
        tests.weapon_tests { World, Player },
    ]
    games.arena_character ++> [
        editor.studio { character_rig, animation_settings },
        scripts.model_gpu_smoke { player_part },
        scripts.model_shader_smoke { player_part },
        tests.format_compat_tests { player_part },
        tests.player_rig_tests { animation_settings },
    ]
    games.arenas ++> [
        engine.core.app {
            ArenaProgress,
            AwardLog,
            load_arenas,
            next_arena,
            postgame_medals,
            tier_completed,
            last_tier,
            tier_video_due,
            postgame_film,
            info_with,
            find_arena,
            arena_loading_lines,
        },
        engine.core.menu { ArenaProgress, parse_arenas, ladder },
        scripts.arena_ladder_walkthrough { load_arenas, ladder },
        scripts.bot_files_smoke { load_bots },
        tests.arena_match_tests {
            parse_arenas,
            parse_bots,
            ladder,
            next_arena,
            find_arena,
            find_bot,
            postgame_medals,
        },
        tests.cinematic_tests {
            parse_arenas,
            tier_completed,
            last_tier,
            postgame_film,
            tier_video_due,
            info_value,
            info_with,
        },
        tests.loading_screen_tests { parse_arenas, find_arena, arena_loading_lines },
    ]
    games.botfiles ++> [
        scripts.aas_smoke { BotFiles },
        scripts.bot_files_smoke { BotFiles, load_bot_character },
        tests.bot_script_tests { BotFiles, character_from },
        tests.bot_tactics_tests { skill_blocks, values_at, character_from },
    ]
    games.controls ++> [
        engine.core.app { binding_layer, control_actions },
        tests.console_bindings_tests { control_actions, binding_layer },
    ]
    games.deaths ++> [
        engine.core.app { prepare_death },
        tests.player_death_tests { prepare_death },
    ]
    games.dev.arena ++> launch { build_arena }
    games.enemies ++> [
        editor.studio { enemy_rule },
        scripts.attack_timing_smoke { enemy_rule },
        scripts.berserker_render_smoke { enemy_rule },
        scripts.chick_render_smoke { enemy_rule },
        scripts.enemy_roster_smoke { enemy_rule },
        scripts.gladiator_render_smoke { enemy_rule },
        scripts.hell_knight_render_smoke { enemy_rule },
        scripts.infantry_render_smoke { enemy_rule },
        scripts.ogre_render_smoke { enemy_rule },
        scripts.pain_render_smoke { enemy_rule },
        scripts.q2_attack_smoke { enemy_rule },
        scripts.roster_smoke { enemy_rule },
        tests.attack_timing_tests { enemy_rule },
        tests.chick_tests { enemy_rule },
        tests.chthon_tests { enemy_rule },
        tests.dodge_tests { enemy_rule },
        tests.enemy_aim_tests { enemy_rule },
        tests.enemy_attack_tests { enemy_rule },
        tests.enemy_pain_tests { enemy_rule },
        tests.enemy_sound_tests { enemy_rule },
        tests.finale_tests { enemy_rule },
        tests.gib_tests { enemy_rule },
        tests.hell_knight_tests { enemy_rule },
        tests.infantry_melee_tests { enemy_rule },
        tests.infighting_tests { enemy_rule },
        tests.map_mechanics_tests { enemy_rule },
        tests.monster_chase_tests { enemy_rule },
        tests.monster_count_tests { enemy_rule },
        tests.monster_gait_tests { enemy_rule },
        tests.monster_sequence_tests { enemy_rule },
        tests.monster_skin_tests { enemy_rule },
        tests.monster_tactics_tests { enemy_rule },
        tests.ogre_attack_tests { enemy_rule },
        tests.patrol_tests { enemy_rule },
        tests.player_death_tests { enemy_rule },
        tests.q1_roster_tests { enemy_rule },
        tests.q2_attack_tests { enemy_rule },
        tests.q2_roster_expansion_tests { enemy_rule },
        tests.q2_roster_tests { enemy_rule },
        tests.turret_tests { enemy_rule },
    ]
    games.fixtures ++> [
        editor.studio { fixture_rule },
        engine.core.app { populate_fixtures },
        scripts.mechanics_smoke { populate_fixtures },
        tests.map_mechanics_tests { fixture_rule },
        tests.speaker_tests { fixture_rule },
    ]
    games.gibs ++> [
        tests.finale_tests { gib_rule },
        tests.gib_tests { gib_rule },
    ]
    games.hud_art ++> [
        engine.core.app { load_hud_art, load_q3_models, load_character_icons, load_levelshot },
        scripts.hud_icons_smoke { load_hud_art, load_q3_models },
        scripts.presentation_smoke { load_hud_art },
    ]
    games.items ++> [
        editor.studio { pickup_rule },
        engine.core.app { populate_pickups },
        scripts.aas_smoke { populate_pickups },
        scripts.area_portal_smoke { populate_pickups },
        scripts.arena_match_smoke { populate_pickups },
        scripts.arena_screens_smoke { populate_pickups },
        scripts.bot_bodies_smoke { populate_pickups },
        scripts.bot_combat_smoke { populate_pickups },
        scripts.bot_fire_probe { populate_pickups },
        scripts.bot_frag_run { populate_pickups },
        scripts.bot_jump_smoke { populate_pickups },
        scripts.bot_obstacle_smoke { populate_pickups },
        scripts.bot_rocket_jump_smoke { populate_pickups },
        scripts.bot_think_profile { populate_pickups },
        scripts.bot_travel_smoke { populate_pickups },
        scripts.bot_travel_types_smoke { populate_pickups },
        scripts.chthon_smoke { populate_pickups },
        scripts.combat_smoke { populate_pickups },
        scripts.mechanics_smoke { populate_pickups },
        scripts.pickups_smoke { populate_pickups },
        scripts.powerups_smoke { populate_pickups },
        scripts.q3dm12_live_player_crash_repro { populate_pickups },
        scripts.rune_smoke { populate_pickups },
        scripts.validate_item_clip { populate_pickups, pickup_rule },
        scripts.weapon_smoke { pickup_rule },
        tests.campaign_tests { pickup_rule },
        tests.monster_tactics_tests { monster_drop },
        tests.passion_arsenal_tests { pickup_rule, passion_pickup },
        tests.player_feedback_tests { pickup_rule },
        tests.powerup_tests { pickup_rule, item_spin },
        tests.rune_tests { pickup_rule },
        tests.weapon_tests { pickup_rule },
    ]
    games.levels ++> [
        editor.studio { override_path, override_folder },
        engine.core.app { open_level },
        launch { open_level, saved_entities, override_path },
        scripts.arena_navigation_smoke { open_level },
    ]
    games.opponents ++> [
        engine.core.app { populate_opponents, populate_finale },
        scripts.area_portal_smoke { populate_opponents },
        scripts.arena_match_smoke { populate_opponents },
        scripts.arena_screens_smoke { populate_opponents },
        scripts.bot_bodies_smoke { populate_opponents },
        scripts.bot_combat_smoke { populate_opponents },
        scripts.bot_fire_probe { populate_opponents },
        scripts.bot_frag_run { populate_opponents },
        scripts.bot_jump_smoke { populate_opponents },
        scripts.bot_obstacle_smoke { populate_opponents },
        scripts.bot_rocket_jump_smoke { populate_opponents },
        scripts.bot_think_profile { populate_opponents },
        scripts.bot_travel_smoke { populate_opponents },
        scripts.bot_travel_types_smoke { populate_opponents },
        scripts.campaign_flow_smoke { populate_opponents },
        scripts.chthon_render_smoke { populate_opponents },
        scripts.chthon_smoke { populate_opponents },
        scripts.combat_smoke { populate_opponents },
        scripts.engagement_probe { populate_opponents },
        scripts.feedback_render_smoke { populate_opponents },
        scripts.finale_smoke { populate_opponents, populate_finale },
        scripts.mechanics_smoke { populate_opponents },
        scripts.monster_hull_smoke { populate_opponents },
        scripts.monsters_smoke { populate_opponents },
        scripts.muzzle_flash_smoke { populate_opponents },
        scripts.pain_render_smoke { link_reactions },
        scripts.q3dm12_live_player_crash_repro { populate_opponents },
        scripts.roster_smoke { frame_indices },
        scripts.turret_smoke { populate_opponents },
        tests.chthon_tests { register_speaker },
        tests.q2_roster_expansion_tests { successor_body },
    ]
    games.passion.blueprint ++> scripts.passion_blueprint {
        Region,
        Cut,
        read_blueprint,
        blueprint_regions,
        BP_AIR,
        BP_WATER,
        BP_SLIME,
        BP_LAVA,
        BP_SKY,
    }
    games.passion.brushwork ++> tests.passion_sky_tests { sky_kit }
    games.passion.derive ++> scripts.passion_blueprint { derived_library }
    games.passion.essence ++> scripts.level_proof { read_essence, save_essence, essence_clean }
    games.passion.generate ++> [
        engine.core.app { Forge },
        engine.core.menu {
            level_name,
            run_of,
            level_engine,
            VERSION,
            PREFAB_VERSION,
            HANDMADE_VERSION,
        },
        scripts.passion_forge { Forge },
        tests.passion_level_tests { Forge },
    ]
    games.passion.kits ++> tests.passion_sky_tests { ALL_KITS, level_district, kit_of }
    games.passion.massing ++> scripts.passion_forge { CELL }
    games.passion.originals ++> [
        scripts.level_proof { originals_of },
        scripts.passion_kits { all_originals },
    ]
    games.passion.random ++> tests.level_graph_tests { stream_for }
    games.passion.run ++> [
        engine.core.app { Run, run_of_level, run_title, PLAY_BUDGET, WAIT_BUDGET },
        launch { Run, run_of_level },
    ]
    games.passion.space ++> tests.passion_sky_tests { Space }
    games.passion.transform ++> tests.level_graph_tests {
        copy_graph,
        turned,
        turn_graph,
        move_tokens,
    }
    games.procgen.bake ++> [
        engine.core.app { ensure_generated },
        launch { ensure_generated },
        scripts.generated_bake { fill, BakeContext, atlas_skins },
        scripts.generated_coverage { fill, BakeContext, atlas_skins },
    ]
    games.procgen.film ++> engine.core.cinematic { is_film_recipe, open_generated_film }
    games.procgen.manifest ++> [
        scripts.generated_bake { build_manifest, slots_of },
        scripts.generated_coverage { build_manifest, slots_of },
    ]
    games.procgen.models ++> scripts.generated_bake { model_family }
    games.procgen.palette ++> [
        scripts.generated_bake { quake_palette, quake2_palette },
        scripts.generated_coverage { quake_palette, quake2_palette },
    ]
    games.procgen.sounds ++> scripts.generated_bake { sound_family }
    games.procgen.textures ++> scripts.generated_bake { texture_family }
    games.procgen.voices ++> scripts.generated_bake { spoken }
    games.procgen.writers ++> scripts.generated_bake { ArchiveWriter }
    games.q2_layouts ++> [
        engine.core.app {
            help_computer_layout,
            q2_inventory_rows,
            q2_item_hotkeys,
            q2_item_counts,
            q2_step_item,
            q2_validate_item,
            Q2_USABLE_ITEMS,
        },
        tests.q2_presentation_tests {
            help_computer_layout,
            help_tallies,
            q2_inventory_rows,
            q2_item_hotkeys,
            q2_item_counts,
            q2_step_item,
            q2_validate_item,
            q2_key_number,
            Q2_USABLE_ITEMS,
        },
    ]
    games.viewweapons ++> [
        editor.studio { view_weapons },
        engine.core.app { view_weapons },
        scripts.player_feedback_smoke { view_weapons },
        scripts.viewweapon_smoke { view_weapons },
        scripts.weapon_switch_smoke { view_weapons },
        tests.passion_arsenal_tests { view_weapons },
        tests.viewweapon_tests { view_weapons },
    ]
    games.weapons ++> [
        engine.core.app {
            equip_player,
            weapon_sounds,
            weapon_effects,
            missile_sounds,
            lead_game,
            fire_sound,
        },
        scripts.arena_match_smoke { equip_player },
        scripts.arena_screens_smoke { equip_player, weapon_effects },
        scripts.bot_bodies_smoke { equip_player, weapon_effects },
        scripts.bot_combat_smoke { equip_player },
        scripts.bot_fire_probe { equip_player },
        scripts.bot_frag_run { equip_player },
        scripts.bot_jump_smoke { equip_player },
        scripts.bot_obstacle_smoke { equip_player },
        scripts.bot_rocket_jump_smoke { equip_player },
        scripts.bot_think_profile { equip_player },
        scripts.bot_travel_smoke { equip_player },
        scripts.bot_travel_types_smoke { equip_player },
        scripts.chthon_render_smoke { weapon_effects },
        scripts.combat_smoke { equip_player, weapon_sounds, weapon_effects },
        scripts.feedback_render_smoke { equip_player },
        scripts.impact_marks_smoke { equip_player, weapon_effects },
        scripts.player_feedback_smoke { equip_player, weapon_effects },
        scripts.projectile_scene_smoke { weapon_effects },
        scripts.q3dm12_live_player_crash_repro { equip_player },
        scripts.rocket_jump_probe { equip_player },
        scripts.roster_smoke { weapon_effects },
        scripts.weapon_audio_smoke { weapon_sounds },
        scripts.weapon_smoke { equip_player, weapon_rules },
        scripts.weapon_switch_smoke { equip_player },
        tests.bot_ai_tests { weapon_rules },
        tests.bot_obstacle_tests { weapon_rules },
        tests.bot_tactics_tests { weapon_rules },
        tests.gib_tests { equip_player },
        tests.hand_grenade_tests { equip_player },
        tests.impact_tests { equip_player },
        tests.passion_arsenal_tests {
            weapon_rules,
            equip_player,
            lead_game,
            passion_start,
            fire_sound,
            weapon_effects,
            missile_sounds,
            PASSION_ROLES,
            PASSION_AMMO_CAPS,
        },
        tests.player_feedback_tests { equip_player },
        tests.powerup_tests { equip_player },
        tests.q2_presentation_tests { weapon_rules },
        tests.viewweapon_tests { equip_player },
        tests.weapon_tests { equip_player, weapon_rules },
    ]
    launch ++> [
        main { launch_app },
        webmain { launch_app },
    ]
    scripts.png_checks ++> tests.validation_images_tests {
        PngImage,
        read_png,
        check_image,
        different_pixels,
        capture_scale,
        scaled_pixels,
    }
    tests.door_support ++> scripts.enemy_mover_smoke { DoorFixture }
    tests.train_tests ++> scripts.train_smoke { train_fixture }
    webmain ++> site.web { boot, frame }
}

graph import editor {
    assets.districts ++> studio {
        DistrictTable,
        district_table,
        kept_table,
        table_text,
        districts_path,
        material_word,
        material_spec,
        SLOT_NAMES,
        load_materials,
        editor_material_names,
    }
    assets.entitylook ++> studio {
        EntityLook,
        PreviewLook,
        is_sprite,
        class_sprite,
        sprite_corners,
        stood_at,
        frame_shown,
    }
    assets.explorer ++> studio {
        AssetIndex,
        AssetLook,
        own_files,
        reel_next,
        reel_before,
        texture_rgba,
    }
    assets.finding ++> studio {
        search_of,
        name_found,
        size_fits,
        tags_from,
        tags_text,
        tags_with,
        colours_used,
    }
    assets.materials ++> [
        studio { ArchiveMaterials, small_picture },
        tools.moving { small_picture },
    ]
    assets.models ++> studio { ModelLook, load_model, is_model }
    assets.moving ++> [
        studio { warps_name },
        tools.moving { frames_rate, frame_now, warped },
    ]
    assets.needs ++> [
        studio { needed_files, missing_files, held_names, names_file, file_field, field_choices },
        tools.packer { needed_files, material_spots },
    ]
    assets.playback ++> studio {
        frame_after,
        edges_between,
        facing_edges,
        box_corners,
        box_mesh,
        box_round,
        sequence_range,
        share_stepped,
        SEQUENCES,
    }
    assets.shaders ++> studio {
        ShaderText,
        ShaderStage,
        ShaderFault,
        read_shaders,
        write_shaders,
        with_directive,
        shader_named,
        shader_faults,
    }
    assets.shadertext ++> studio { script_shown, script_faults, shader_brief }
    camera ++> studio { EditCamera, ray_enters_box, axis_camera, depth_cut }
    classes.registry ++> [
        document.scene { flag_put },
        studio {
            FieldInfo,
            class_info,
            class_names,
            class_family,
            field_of,
            flag_set,
            add_classes,
            drop_classes,
            names_offered,
        },
    ]
    compile.bake ++> studio {
        bake_cells,
        cell_sees,
        leaf_at,
        VisReport,
        cell_job,
        CellJob,
        BAKE_BY_PLANES,
        portal_file_text,
        portal_file_windings,
    }
    compile.kept ++> studio { KeptBake, keep_bake, give_bake }
    compile.leak ++> studio { find_leak }
    compile.light ++> studio { bake_light, lamp_cone, light_job, LightJob }
    compile.live ++> [
        assets.materials { Materials, swatch_texture },
        studio {
            compile_scene,
            LiveLevel,
            Materials,
            SwatchMaterials,
            swatch_texture,
            level_changes,
            take_changes,
        },
    ]
    compile.spot ++> studio { Cone, cone_rim, cone_through, square_to }
    compile.steps ++> studio { Place, recipe_steps, step_line, places_named, text_mark }
    document.chords ++> studio { chord_parts, bind_chord, chord_command, bound_chords }
    document.duplicate ++> studio { with_regenerated, regenerate }
    document.generate ++> [
        studio {
            duplicates,
            image_sets,
            DUPLICATOR_KEYS,
            with_holes,
            with_makers,
            makes,
            digs,
            DIGGER_KEY,
            with_prefabs,
            prefab_placed,
            prefab_turns,
            with_patches,
        },
        tools.makers { MAKER_KEYS, makes },
    ]
    document.liveroll ++> studio { LiveRoll, opponent_words, door_words, pickup_words }
    document.overlays ++> studio { brush_kind, kind_tint }
    document.readout ++> studio {
        resident_megabytes,
        memory_words,
        flash_level,
        graph_places,
        journal_text,
        read_journal,
    }
    document.scene ++> [
        compile.bake { Scene },
        compile.light { Scene, Item, read_vector },
        compile.live { Scene, Item, Solid },
        studio {
            Scene,
            Item,
            Solid,
            FaceEdit,
            FacePick,
            Finding,
            Step,
            FieldChange,
            read_vector,
            write_vector,
            scene_of,
            scene_map,
            scene_from_map,
            item_veil,
            item_switched,
            VIEW_KEY,
            LOCK_KEY,
            SKIP_KEY,
            TINT_KEY,
        },
        tools.camproutes { Scene, Item },
        tools.host { Scene },
        tools.makers { Scene, Item },
        tools.moving { Scene },
        tools.packer { Scene },
        tools.paths { Scene, Item },
        tools.scripts { Scene },
        tools.starter { Scene },
        tools.textures { Scene },
    ]
    document.scripting ++> tools.scripts {
        scene_json,
        launcher_text,
        read_asked,
        script_walkers,
        script_classes,
        said_faults,
        starter_script,
        library_text,
    }
    document.settingstable ++> studio {
        Setting,
        SUBJECTS,
        settings_table,
        setting_value,
        setting_order,
        colour_parts,
    }
    document.shelves ++> studio { shelf_name, shelf_moved, shelf_rows }
    document.thumbs ++> studio { sketch_edges, sketch, waveform }
    formats.archive ++> [
        assets.explorer { folder_children, file_kind, wad_member, wad_names, wad_lump },
        assets.finding { file_kind },
        studio {
            write_pak,
            write_zip,
            file_kind,
            pak_files,
            zip_files,
            files_with,
            files_without,
            lies_in,
        },
        tools.packer { write_pak, write_zip },
    ]
    formats.bspmap ++> studio { bsp_items, level_material }
    formats.image ++> assets.materials { image_size, image_kind }
    formats.map ++> [
        document.duplicate { MapItem, write_map },
        document.generate { MapItem, MapPatch },
        document.scene { MapItem, MapFile },
        studio { read_map, write_map, MapItem, MapFile, map_materials, map_renamed },
        tools.packer { read_map, MapItem, map_materials },
    ]
    formats.sound ++> studio { sound_facts, converted_sound }
    formats.texwrite ++> tools.textures {
        write_wal,
        write_miptex,
        write_wad,
        texture_refusal,
        texture_short,
    }
    formats.wal ++> studio { wal_facts, wal_with, flag_names, flag_named, quake_frames }
    geometry.adjoin ++> document.scene { outlines_adjoin, faces_beside, sides_used }
    geometry.axes ++> studio { world_axes, brush_axes, facing_axes, kept_to_axis }
    geometry.axial ++> studio { linear_about, linear_along, world_ways, point_sized }
    geometry.bits ++> studio { bit_names, bit_of, bits_named }
    geometry.brush ++> [
        compile.bake {
            Side,
            Plane3,
            brush_holds,
            brush_windings,
            clip_winding,
            clip_sides,
            box_sides,
            tidy_winding,
            winding_area,
            windings_bounds,
        },
        compile.cull { Side },
        compile.leak { Side, brush_windings, windings_bounds, ray_enters_brush, brush_holds },
        compile.light { Side, brush_windings, windings_bounds, ray_enters_brush, brush_holds },
        compile.live { Side, brush_windings },
        document.duplicate { Side },
        document.generate { Side, Plane3, brush_windings, windings_bounds, side_turned },
        document.scene {
            Side,
            Plane3,
            Mapping,
            brush_windings,
            windings_bounds,
            clip_sides,
            side_turned,
            side_on,
        },
        document.thumbs { Side, brush_windings },
        formats.bspmap { Side, Plane3, Mapping, classic_mapping, brush_windings, windings_bounds },
        formats.map { Side, Mapping, plane_through, classic_mapping, brush_windings },
        studio {
            brush_windings,
            windings_bounds,
            Side,
            Mapping,
            box_sides,
            cylinder_sides,
            wedge_sides,
            ray_enters_brush,
            Plane3,
        },
        tools.starter { box_sides },
    ]
    geometry.csg ++> [
        document.generate { carve_sides, joined_pieces, hollow_sides },
        document.scene {
            hull_sides,
            carve_sides,
            common_sides,
            hollow_sides,
            merged_sides,
            corners_moved,
            brush_corners,
            joined_pieces,
            pruned_sides,
        },
        studio { brush_corners, brush_edges },
    ]
    geometry.extrude ++> studio { profile_pieces, profile_of, sweep_brushes, PROFILE_KINDS }
    geometry.faces ++> document.scene {
        sides_dropped,
        side_flipped,
        cone_on,
        prism_on,
        walls_on,
        outline_width,
    }
    geometry.integral ++> studio { faces_astray, sides_integral, sides_angled }
    geometry.layhandle ++> studio { lay_arms, lay_dragged, swept_between }
    geometry.linear ++> [
        document.generate { Linear, linear_turn, linear_size, point_remapped, sides_remapped },
        document.scene { Linear, point_remapped, sides_remapped },
        studio {
            BoxDrag,
            along_axis,
            box_part,
            box_drag,
            point_remapped,
            linear_shear,
            linear_from,
            linear_text,
        },
    ]
    geometry.mapping ++> [
        document.generate { side_stretched, side_spun, side_like },
        document.scene {
            side_like,
            mapping_place,
            mapping_slid,
            mapping_sized,
            mapping_spun,
            mapping_flat,
            mapping_fitted,
            mapping_plain,
            mapping_same,
            side_stretched,
            side_spun,
            spun_about,
            axis_vector,
            mapping_min_fitted,
            mapping_wrapped,
            mapping_bad,
        },
        studio { spun_about, axis_vector, mapping_bad },
    ]
    geometry.patch ++> [
        document.generate { points_from, places_from },
        document.scene {
            patch_brushes,
            points_text,
            points_from,
            points_shifted,
            points_carried,
            points_reversed,
            grid_grown,
            grid_shrunk,
            places_text,
            places_from,
            patch_surface,
        },
        studio {
            patch_points,
            PATCH_KINDS,
            places_text,
            places_even,
            places_projected_from,
            places_slid,
        },
    ]
    geometry.patchpreview ++> studio { lattice_edges, render_rows, collide_rows }
    geometry.primitive ++> formats.map { mapping_of_primitive, primitive_of_mapping }
    geometry.shapes ++> [
        document.generate { arch_brushes },
        document.scene { caulked },
        studio { shape_brushes, caulked, SHAPE_KINDS },
    ]
    geometry.snapto ++> studio { loop_inside, loop_thinned, snapped_move }
    geometry.terrain ++> [
        document.scene {
            terrain_brushes,
            flat_heights,
            heights_text,
            heights_from,
            sculpted,
            lifted,
        },
        studio { heights_from, heights_image, image_heights, falloff_of },
    ]
    geometry.thick ++> studio { WIDEST_LINE, thick_shifts, line_across, pixel_reach }
    geometry.touchup ++> [
        document.scene { corner_near, kin_corners, cells_corners, corners_lifted },
        studio { cell_at, kin_cells, cells_outline },
    ]
    model.assembly ++> studio { body_model, held_model, clip_frames, rule_frames }
    model.bones ++> studio { point_swung }
    model.document ++> studio { ModelDoc, Reshape, Bone }
    model.files ++> [
        formats.texwrite { palette_indices },
        studio {
            doc_from_model,
            model_of,
            write_md3,
            md3_limits,
            write_md2,
            md2_limits,
            write_mdl,
            mdl_limits,
            palette_indices,
            grey_palette,
        },
    ]
    model.gltf ++> studio { write_glb, read_gltf }
    model.marks ++> studio {
        MARK_STYLES,
        mark_lines,
        picks_middle,
        handle_tips,
        drag_along,
        drag_kept,
        locked_axes,
        tint_word,
        word_tint,
        face_light,
    }
    model.mesh ++> [
        assets.playback { Mesh },
        studio { Mesh, mesh_volume, open_edges, face_under, point_under, mesh_found },
    ]
    model.pattern ++> studio { SKIN_PATTERNS }
    model.primitives ++> studio { primitive_mesh, PRIMITIVE_KINDS }
    model.skin ++> studio {
        Skin,
        places_box,
        places_moved,
        places_scaled,
        places_turned,
        places_flipped,
        places_projected,
        skin_filled,
        skin_dab,
        place_under,
        skin_tga,
        tga_skin,
        skin_colour,
    }
    model.skinpick ++> studio {
        skin_rect,
        skin_place,
        place_nearest,
        triangle_at,
        place_frame,
        frame_fit,
        place_pixel,
        place_at_pixel,
    }
    model.wavefront ++> studio { mesh_obj, obj_mesh }
    model.work ++> studio { work_text, doc_from_work }
    project ++> studio {
        Project,
        MANIFEST_NAME,
        read_project,
        write_project,
        addon_classes,
        addon_folders,
        addon_label,
        file_name,
    }
    tools.host ++> studio { ToolHost, StudioTool, PanelSpec }
    ui.canvas ++> [
        camera { Rect },
        studio { ScreenCanvas, Rect, Ink, ink, rects_outside, Theme, light_theme },
        tools.camproutes { ink },
        tools.host { Ink },
    ]
    ui.controls ++> studio { Combo, TextArea, DockGrip, dock_place }
    ui.input ++> studio { UiSource, UiStep, script_click, script_drag }
    ui.logview ++> studio { log_reach, log_window, log_fitted }
    ui.order ++> studio { moved_before }
    ui.passage ++> studio { passage_line, passage_of }
    ui.skinpane ++> studio { SkinPane }
    ui.widget ++> studio { Widget, Stage, UiEvent, Child }
    ui.widgets ++> studio {
        Box,
        Label,
        Header,
        Spacer,
        PushButton,
        TextField,
        Scroll,
        Splitter,
        Sash,
        TreeView,
        TreeRow,
        Tabs,
        MenuBar,
        MenuItem,
        MenuPopup,
        ViewArea,
        Floater,
        Gallery,
        Tile,
        GraphView,
        GraphNode,
        GraphLink,
        Dropdown,
        Swatch,
        Check,
        Picture,
        Palette,
        PaletteEntry,
        Slider,
        Spinner,
        Radio,
        VectorField,
        ColourBars,
    }
}

graph import editor.assets {
    districts ++> materials { Loader }
    materials ++> [
        explorer { ArchiveMaterials },
        models { ArchiveMaterials },
    ]
    shaders ++> shadertext {
        ShaderText,
        ShaderFault,
        read_shaders,
        write_shaders,
        shader_faults,
        line_fault,
    }
}

graph import editor.compile {
    bake ++> kept { VisReport }
    cull ++> [
        light { material_clear },
        live { FaceCutter, material_clear },
    ]
    light ++> bake { BrushOccluder }
    live ++> [
        bake { LiveLevel, material_hidden },
        kept { LiveLevel },
        light { LiveLevel, switch_styles, brush_contents, LIQUID_BITS },
    ]
    spot ++> light { Cone, spot_cone }
}

graph import editor.document {
    generate ++> duplicate { duplicates, image_sets, with_images }
    scene ++> [
        duplicate { Scene, Item, Within, Holds },
        generate { read_vector, write_vector, side_moved, field_number },
    ]
    scriptlib ++> scripting { script_library }
}

graph import editor.formats {
    map ++> bspmap { MapItem }
}

graph import editor.geometry {
    brush ++> [
        axes { Side },
        csg { Side, Plane3, brush_windings, brush_volume, clip_sides, side_on, classic_mapping },
        extrude { Side },
        faces { Side, BRUSH_REACH, brush_windings, brush_volume },
        integral { Side, Plane3, plane_through, brush_windings, side_on },
        layhandle { Plane3, Mapping },
        linear { Side, Plane3, Mapping },
        mapping { Side, Plane3, Mapping, classic_mapping },
        patch { Side, Mapping },
        primitive { Plane3, Mapping, classic_mapping },
        shapes { Side, box_sides, brush_windings, brush_holds },
        terrain { Side },
    ]
    csg ++> [
        extrude { hull_sides, brush_corners },
        faces { hull_sides, pruned_sides },
        patch { hull_sides },
        shapes { hull_sides },
        terrain { hull_sides },
    ]
    linear ++> axial { Linear }
    mapping ++> [
        axial { spun_about },
        layhandle { mapping_through, mapping_place, mapping_slid, mapping_same },
        patch { side_like, mapping_through, mapping_place },
    ]
}

graph import editor.model {
    bones ++> document {
        points_swung,
        points_carried,
        point_swung,
        grip_with,
        grip_without,
        grip_share,
        shares_beside,
        nearest_bones,
        frames_spread,
        tint_mixed,
        BONE_TINTS,
    }
    document ++> [
        files { ModelDoc, Part, Pose, Tag, HasPart, HasPose, HasTag },
        work { ModelDoc, Part, Pose, Tag, HasPart, HasPose, HasTag },
    ]
    marks ++> document { tints_carried, tint_word, word_tint }
    mesh ++> [
        document {
            Mesh,
            mesh_moved,
            mesh_turned,
            mesh_scaled,
            mesh_mirrored,
            mesh_flipped,
            mesh_subdivided,
            mesh_cut,
            mesh_extruded,
            mesh_faults,
            points_of_faces,
            faces_toward,
        },
        files { Mesh },
        gltf { Mesh },
        primitives { Mesh },
        skin { Mesh, ray_meets },
        wavefront { Mesh },
    ]
    pattern ++> skin { pattern_covers }
}

graph import editor.tools {
    camproutes ++> install { CampRoutes }
    host ++> [
        camproutes { ToolHost, StudioTool },
        install { StudioTool },
        makers { ToolHost, StudioTool },
        moving { ToolHost, StudioTool },
        packer { ToolHost, StudioTool },
        paths { ToolHost, StudioTool },
        scripts { ToolHost, StudioTool, PanelSpec },
        starter { ToolHost, StudioTool },
        textures { ToolHost, StudioTool },
    ]
    makers ++> install { Makers }
    moving ++> install { MovingPictures }
    packer ++> install { Packer }
    paths ++> install { Paths }
    scripts ++> install { Scripts }
    starter ++> install { Starter }
    textures ++> install { TextureWriter }
}

graph import editor.ui {
    canvas ++> [
        controls { Canvas, Rect },
        widget { Canvas, Rect },
        widgets { Canvas, Rect, Ink, rects_outside },
    ]
    input ++> widget { UiInput }
    passage ++> controls {
        row_starts,
        row_of,
        row_span,
        row_line,
        passage_line,
        passage_of,
        combo_matches,
        list_first,
    }
    widget ++> [
        controls { Widget, Stage, UiEvent },
        skinpane { Stage, UiEvent },
        widgets { Widget, Stage, UiEvent },
    ]
    widgets ++> [
        controls { TextField, draw_glyph },
        skinpane { Picture },
    ]
}

graph import engine {
    assets.catalog ++> [
        audio.feedback { AssetCatalog },
        render.effects { AssetCatalog },
        render.viewweapon { AssetCatalog },
    ]
    assets.content ++> [
        core.app { play_pack, loose_file, search_folders },
        core.menu {
            ContentPack,
            shelf,
            game_packs,
            playing,
            pack_folder,
            archive_paths,
            game_directory as content_directory,
        },
        core.savegame { playing },
        world.level { archive_paths, loose_file },
    ]
    assets.generated ++> [
        core.app { set_generated, is_generated_folder },
        world.level { generated_miptex },
    ]
    assets.library ++> [
        audio.feedback { AssetLibrary },
        audio.streams { AssetLibrary },
        core.app { AssetLibrary },
        render.effects { AssetLibrary },
    ]
    assets.pak ++> [
        core.menu { open_pak },
        world.level { open_pak, PakArchive },
    ]
    assets.pk3 ++> world.level { Pk3Assets }
    audio.feedback ++> [
        core.app { Feedback, sound_falloff, q2_client_sound },
        core.cinematic { Feedback },
    ]
    audio.streams ++> core.app { level_music }
    console.cvar ++> [
        audio.feedback { Cvar, CVAR_ARCHIVE },
        core.app { Cvar, CVAR_ARCHIVE },
        core.console { Cvar, CVAR_ARCHIVE },
        input.input { Cvar, CVAR_ARCHIVE },
        render.effects { Cvar, CVAR_ARCHIVE },
        render.flares { Cvar, CVAR_ARCHIVE },
        render.hud { Cvar, CVAR_ARCHIVE },
        render.renderer { Cvar, CVAR_ARCHIVE },
    ]
    console.shell ++> [
        audio.feedback { Shell },
        core.app { Shell, ResetCvars },
        core.console { Shell, ConsoleLog },
        core.workbench { Shell },
        input.input { Shell },
        input.keys { Shell, quote_command_word },
        render.effects { Shell },
        render.flares { Shell },
        render.hud { Shell },
        render.renderer { Shell },
    ]
    formats.aas ++> [
        level.extract {
            Aas,
            TRAVEL_WALK,
            TRAVEL_JUMP,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_SWIM,
            TRAVEL_ELEVATOR,
            TRAVEL_TELEPORT,
            TRAVEL_JUMPPAD,
            AREACONTENTS_LAVA,
            AREACONTENTS_SLIME,
            AREACONTENTS_DONOTENTER,
            AREACONTENTS_MOVER,
            AREACONTENTS_MODELNUMSHIFT,
            AREA_GROUNDED,
        },
        level.plan_player {
            TFL_DEFAULT,
            TRAVEL_WALK,
            TRAVEL_JUMP,
            TRAVEL_BARRIERJUMP,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_ELEVATOR,
            TRAVEL_TELEPORT,
            TRAVEL_JUMPPAD,
            TRAVEL_ROCKETJUMP,
            TRAVEL_BFGJUMP,
            TRAVEL_LADDER,
            TRAVEL_WATERJUMP,
            TRAVEL_FUNCBOB,
        },
        level.prove { TRAVEL_ELEVATOR },
        level.routes {
            Aas,
            AasArea,
            AasReach,
            PRESENCE_NORMAL,
            AREACONTENTS_MOVER,
            AREACONTENTS_MODELNUMSHIFT,
            TRAVEL_ELEVATOR,
            TRAVEL_WALK,
            TRAVEL_BARRIERJUMP,
            TRAVEL_WALKOFFLEDGE,
            TFL_DEFAULT,
        },
        nav.compile {
            Aas,
            AasArea,
            AasReach,
            TRAVEL_WALK,
            TRAVEL_BARRIERJUMP,
            TRAVEL_WATERJUMP,
            TRAVEL_JUMP,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_TELEPORT,
            TRAVEL_ELEVATOR,
            TRAVEL_JUMPPAD,
            TRAVEL_SWIM,
            TRAVEL_LADDER,
            AREA_GROUNDED,
            AREA_LIQUID,
            AREACONTENTS_WATER,
            AREACONTENTS_SLIME,
            AREACONTENTS_LAVA,
            AREACONTENTS_DONOTENTER,
            AREACONTENTS_MOVER,
            AREACONTENTS_MODELNUMSHIFT,
            PRESENCE_NORMAL,
        },
        world.bot_character { TFL_DEFAULT, TFL_LAVA, TFL_SLIME, TFL_ROCKETJUMP },
        world.bot_goals { TFL_DEFAULT },
        world.bot_obstacles { AREACONTENTS_MOVER },
        world.bot_routes {
            Aas,
            AasReach,
            TRAVEL_BARRIERJUMP,
            TRAVEL_JUMP,
            TRAVEL_LADDER,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_WATERJUMP,
            TRAVEL_TELEPORT,
            TRAVEL_ELEVATOR,
            TRAVEL_ROCKETJUMP,
            TRAVEL_BFGJUMP,
            TRAVEL_JUMPPAD,
            TRAVEL_FUNCBOB,
            TFL_DEFAULT,
            travel_flag_for_type,
            area_contents_travel_flags,
            area_mover_model,
            AREA_DISABLED,
            AREA_GROUNDED,
        },
        world.bot_travel {
            TRAVEL_WALK,
            TRAVEL_CROUCH,
            TRAVEL_BARRIERJUMP,
            TRAVEL_JUMP,
            TRAVEL_LADDER,
            TRAVEL_WALKOFFLEDGE,
            TRAVEL_SWIM,
            TRAVEL_WATERJUMP,
            TRAVEL_TELEPORT,
            TRAVEL_ELEVATOR,
            TRAVEL_ROCKETJUMP,
            TRAVEL_BFGJUMP,
            TRAVEL_JUMPPAD,
            TRAVEL_FUNCBOB,
            PRESENCE_NORMAL,
        },
    ]
    formats.animated ++> [
        assets.library { AnimatedModel },
        assets.materials {
            ModelStage,
            ShaderWave,
            TexMod,
            Deform,
            SHADER_CULL_FRONT,
            SHADER_CULL_BACK,
            SHADER_CULL_NONE,
        },
        assets.pk3 { ModelStage, Deform, SHADER_CULL_BACK },
        render.effects { AnimatedModel, AnimatedSurface, ModelStage, stage_frame },
        render.models {
            AnimatedModel,
            AnimatedSurface,
            ModelStage,
            Deform,
            pose,
            stage_frame,
            frame_normals,
            SHADER_CULL_FRONT,
            SHADER_CULL_BACK,
            SHADER_CULL_NONE,
        },
        render.quake { ModelStage, Deform, TexMod, stage_frame },
        render.viewweapon { AnimatedModel, AnimatedSurface },
        world.level { ModelStage, Deform },
        world.models { AnimatedModel, ModelTag },
    ]
    formats.anorms ++> [
        render.models { quake_vertex_normal },
        world.particle_field { quake_vertex_normal },
    ]
    formats.botconfig ++> [
        world.bot_character {
            WeightConfig,
            ChatMessage,
            WeightDice,
            SynonymList,
            MatchTemplate,
            ReplyChat,
        },
        world.bot_chat {
            ChatMessage,
            WeightDice,
            SynonymList,
            MatchPiece,
            MatchTemplate,
            ReplyChat,
            RCKFL_AND,
            RCKFL_NOT,
            RCKFL_NAME,
            RCKFL_STRING,
            RCKFL_VARIABLES,
            RCKFL_BOTNAMES,
            RCKFL_GENDERFEMALE,
            RCKFL_GENDERMALE,
            RCKFL_GENDERLESS,
        },
        world.bot_goals { ItemInfo, WeightConfig, WeightDice },
        world.bot_travel { WeightDice },
        world.bot_weights { WeightConfig },
    ]
    formats.brush_collision ++> [
        world.hazards { build_brush_collision },
        world.level { build_brush_collision },
        world.traversal { build_brush_collision },
        world.triggers { build_brush_collision },
    ]
    formats.bsp ++> [
        assets.generated { Texture, i32_at },
        assets.library { Texture },
        assets.materials { Texture },
        assets.pk3 { Texture },
        audio.streams { Bsp },
        core.menu { i32_at, require_range, parse_entities },
        core.workbench { Bsp },
        render.arena_screens { Texture },
        render.effects { Texture },
        render.hud { Texture, sniffed_extension },
        render.models { Texture, FogVolume },
        render.quake { Face, Texture, FogVolume, sniffed_extension },
        render.world_mesh { Face },
        world.area_portals { Bsp, model_bounds, mover_origin },
        world.body_queue { Bsp },
        world.bot_ai { Bsp },
        world.bot_goals { MapEntity },
        world.bot_obstacles { Bsp },
        world.bot_routes { Bsp },
        world.brushes { Bsp, model_bounds, mover_origin },
        world.chthon { Bsp },
        world.clocks { Bsp },
        world.combat { Bsp },
        world.doors { Bsp, MapEntity, model_bounds, mover_origin },
        world.exits { Bsp },
        world.falling { Bsp, model_bounds, mover_origin },
        world.finale { Bsp, MapEntity },
        world.fixtures { Bsp },
        world.flares { FlareSurface },
        world.flyers { Bsp },
        world.gates { Bsp },
        world.hazards { Bsp },
        world.level {
            Bsp,
            Face,
            Texture,
            MapEntity,
            decode_pvs,
            i32_at,
            require_range,
            current_flow,
            parse_entities,
        },
        world.lighting { Face },
        world.lightstyles { Bsp },
        world.liquids { Bsp, brush_current_bits },
        world.models { Texture },
        world.pickups { Bsp },
        world.podium { Bsp },
        world.portals { Bsp, Face },
        world.rotators { Bsp, model_bounds, mover_origin },
        world.secret_doors { Bsp, model_bounds, mover_origin },
        world.shooters { Bsp },
        world.spawns { MapEntity },
        world.speakers { Bsp },
        world.targets { Bsp },
        world.trains { Bsp, model_bounds, mover_origin },
        world.traversal { Bsp, MapEntity },
        world.triggers { Bsp },
        world.turrets { Bsp },
    ]
    formats.film ++> core.cinematic { Film, FilmPicture }
    formats.numbers ++> [
        world.area_portals { atoi },
        world.bot_goals { atof },
        world.bot_obstacles { atof, atoi },
        world.brushes { atoi },
        world.clocks { atof, atoi },
        world.doors { atof, atoi },
        world.exits { atoi },
        world.falling { atof, atoi },
        world.finale { atof },
        world.flyers { atof },
        world.gates { atoi },
        world.hazards { atoi },
        world.level { atof },
        world.lightstyles { atof, atoi },
        world.mover_ramp { atof },
        world.podium { atof },
        world.portals { atof },
        world.rotators { atof, atoi },
        world.secret_doors { atof, atoi },
        world.shooters { atof, atoi },
        world.spawns { atoi },
        world.speakers { atof, atoi },
        world.targets { atof, atoi },
        world.traversal { atof, atoi },
        world.triggers { atof, atoi },
        world.turrets { atof },
    ]
    formats.q1.bsp ++> [
        assets.library { parse_bsp },
        core.menu { is_q1_bsp },
        world.level { parse_bsp },
    ]
    formats.q1.collision ++> [
        world.exits { build_collision },
        world.hazards { build_collision },
        world.level { build_collision },
        world.traversal { build_collision },
        world.triggers { build_collision },
    ]
    formats.q1.item_model ++> assets.library { parse_item_bsp }
    formats.q1.model ++> assets.library { parse_mdl }
    formats.q1.sprite ++> render.effects { parse_spr }
    formats.q2.bsp ++> world.level { parse_q2, parse_wal, texture_names }
    formats.q2.cin ++> core.cinematic { open_cin, cinematic_rgba }
    formats.q2.model ++> [
        assets.library { parse_md2, parse_pcx },
        core.cinematic { parse_pcx },
        render.effects { parse_pcx },
    ]
    formats.q2.sprite ++> render.effects { parse_sp2 }
    formats.q3.bsp ++> world.level { parse_q3 }
    formats.q3.model ++> assets.library { parse_md3 }
    formats.q3.roq ++> core.cinematic { open_roq }
    formats.sprite ++> render.effects { SpriteFrame, EffectRule, effect_game }
    formats.wav ++> [
        audio.feedback { streamable_wav },
        audio.streams { WavPcm, parse_wav_pcm },
    ]
    input.input ++> [
        core.app {
            Intent,
            Controls,
            mouse_captured,
            IsKeyPressed,
            IsMouseButtonPressed,
            _capture,
            _release,
        },
        core.menu { IsKeyPressed, IsMouseButtonPressed, GetMouseX, GetMouseY },
        level.plan_player { Intent },
    ]
    input.keys ++> core.app { Keyboard, BoundKeys, key_event_commands }
    level.guide ++> core.app { FollowGuide, Guide, HasGuide }
    level.plan_player ++> core.app { PlanPlayer }
    math.aabb ++> [
        formats.bsp { AABB },
        formats.q1.collision { AABB },
        level.extract { AABB },
        level.graph { AABB },
        level.plan_player { AABB },
        level.routes { AABB },
        nav.compile { AABB },
        physics.collision { AABB },
        world.arena_navigation { AABB },
        world.bot_obstacles { AABB },
        world.bot_routes { AABB },
        world.bot_travel { AABB },
        world.combat { AABB },
        world.doors { AABB },
        world.falling { AABB },
        world.level { AABB },
        world.monster_move { AABB },
        world.objectives { AABB },
        world.pickups { AABB },
        world.pusher { AABB },
        world.rotators { AABB },
        world.trains { AABB },
        world.triggers { AABB },
        world.world { AABB },
    ]
    math.interpolation ++> [
        core.app { TickBlend },
        render.effects { TickBlend },
        render.models { TickBlend },
        render.portal { TickBlend },
        render.quake { TickBlend },
        render.renderer { TickBlend },
        render.world_mesh { TickPose, TickBlend },
        world.combat { TickPose },
        world.light_effects { TickBlend },
        world.missile_trails { TickBlend },
        world.models { TickBlend },
        world.shadows { TickBlend },
        world.world { TickPose },
    ]
    math.orientation ++> [
        formats.bsp { Basis },
        physics.collision { Basis },
        render.effects { Basis, model_basis },
        render.hud_models { model_basis },
        render.models { Basis, model_basis },
        render.quake { Basis },
        render.viewweapon { Basis, model_basis },
        render.world_mesh { Basis, blend_basis },
        world.chthon { change_yaw },
        world.combat { change_yaw },
        world.doors { Basis, quake_basis },
        world.models { Basis, quake_basis },
        world.player_rig { quake_basis },
        world.pusher { Basis },
        world.rotators { Basis, quake_basis },
        world.turrets { quake_basis },
    ]
    math.vec3 ++> [
        assets.materials { Vec3 },
        audio.feedback { Vec3, right_from },
        core.app { Vec3, forward_from, right_from },
        core.savegame { Vec3 },
        core.workbench { Vec3 },
        formats.aas { Vec3 },
        formats.animated { Vec3 },
        formats.anorms { Vec3 },
        formats.botconfig { Vec3 },
        formats.brush_collision { Vec3 },
        formats.bsp { Vec3 },
        formats.q1.bsp { Vec3 },
        formats.q1.collision { Vec3 },
        formats.q1.item_model { Vec3 },
        formats.q1.model { Vec3 },
        formats.q2.bsp { Vec3 },
        formats.q2.model { Vec3 },
        formats.q3.bsp { Vec3 },
        formats.q3.curve { Vec3 },
        formats.q3.model { Vec3 },
        input.input { Vec3 },
        level.budget { Vec3 },
        level.extract { Vec3 },
        level.graph { Vec3 },
        level.guide { Vec3 },
        level.plan_player { Vec3, forward_from, right_from },
        level.routes { Vec3 },
        level.solve { Vec3 },
        nav.compile { Vec3 },
        physics.collision { Vec3 },
        physics.patch_collide { Vec3 },
        render.arena_screens { Vec3 },
        render.effects { Vec3, forward_from, right_from },
        render.flares { Vec3 },
        render.gpu { Vec3 },
        render.hud_models { Vec3 },
        render.models { Vec3, forward_from, right_from },
        render.particles { forward_from, right_from },
        render.polygons { Vec3 },
        render.portal { Vec3, forward_from, right_from },
        render.quake { Vec3 },
        render.renderer { Vec3, forward_from, right_from },
        render.view_feedback { Vec3, forward_from, right_from },
        render.view_sway { Vec3, forward_from, right_from },
        render.world_mesh { Vec3 },
        world.area_portals { Vec3 },
        world.arena { Vec3 },
        world.arena_navigation { Vec3 },
        world.body_queue { Vec3 },
        world.bot_ai { Vec3 },
        world.bot_character { Vec3 },
        world.bot_goals { Vec3 },
        world.bot_obstacles { Vec3, forward_from },
        world.bot_routes { Vec3 },
        world.bot_tactics { Vec3, forward_from, right_from },
        world.bot_trace { Vec3 },
        world.bot_travel { Vec3 },
        world.brushes { Vec3 },
        world.chthon { Vec3 },
        world.combat { Vec3, forward_from, right_from },
        world.damage { Vec3 },
        world.demise { Vec3 },
        world.doors { Vec3 },
        world.drops { Vec3 },
        world.exits { Vec3 },
        world.falling { Vec3 },
        world.finale { Vec3 },
        world.flares { Vec3 },
        world.flyers { Vec3 },
        world.gibs { Vec3 },
        world.hazards { Vec3 },
        world.hearing { Vec3 },
        world.level { Vec3 },
        world.light_effects { Vec3, forward_from, right_from },
        world.lighting { Vec3 },
        world.liquids { Vec3 },
        world.map_areas { Vec3 },
        world.missile_trails { Vec3 },
        world.models { Vec3 },
        world.monster_move { Vec3 },
        world.movement { Vec3, forward_from },
        world.navigation { Vec3 },
        world.objectives { Vec3 },
        world.opponent_rule { Vec3 },
        world.particle_field { Vec3 },
        world.particles { Vec3 },
        world.patrols { Vec3 },
        world.pickups { Vec3 },
        world.player_rig { Vec3 },
        world.podium { Vec3 },
        world.portals { Vec3, forward_from },
        world.powerups { Vec3, forward_from },
        world.pusher { Vec3 },
        world.reflection { Vec3 },
        world.rotators { Vec3 },
        world.secret_doors { Vec3, right_from },
        world.shadows { Vec3 },
        world.shooters { Vec3, forward_from, right_from },
        world.speakers { Vec3 },
        world.targets { Vec3 },
        world.trail { Vec3 },
        world.trains { Vec3 },
        world.traversal { Vec3, forward_from },
        world.triggers { Vec3, forward_from },
        world.turrets { Vec3 },
        world.weapons { Vec3 },
        world.world { Vec3 },
    ]
    nav.compile ++> [
        level.extract { NavBuild, compile_navigation, nav_shut_shift },
        level.routes { NavTree },
    ]
    physics.collision ++> [
        formats.brush_collision { CollisionMap },
        formats.q1.collision { CollisionMap, HullCell, HullFront, HullBack },
        level.budget { CollisionMap },
        level.extract { CollisionMap },
        nav.compile { CollisionMap, Trace },
        render.effects { CollisionMap },
        render.view_feedback { CollisionMap },
        world.arena_navigation { CollisionMap },
        world.body_queue { CollisionMap },
        world.bot_ai { CollisionMap },
        world.bot_character { CollisionMap },
        world.bot_goals { CollisionMap },
        world.bot_obstacles { CollisionMap },
        world.bot_tactics { CollisionMap },
        world.bot_travel { CollisionMap },
        world.brushes { CollisionMap, Sweep },
        world.combat { CollisionMap, Trace },
        world.demise { CollisionMap },
        world.doors { CollisionMap, Sweep },
        world.drops { CollisionMap, Trace },
        world.exits { CollisionMap },
        world.falling { CollisionMap },
        world.flyers { CollisionMap },
        world.gates { CollisionMap },
        world.gibs { CollisionMap },
        world.hazards { CollisionMap },
        world.level { CollisionMap },
        world.lighting { CollisionMap },
        world.liquids { CollisionMap, Trace },
        world.monster_move { CollisionMap, Trace },
        world.movement { CollisionMap },
        world.navigation { CollisionMap },
        world.pickups { CollisionMap },
        world.pusher { CollisionMap, Trace, hull_sweep },
        world.rotators { CollisionMap, hull_sweep },
        world.secret_doors { CollisionMap },
        world.shadows { CollisionMap },
        world.targets { CollisionMap },
        world.teardown { CollisionMap },
        world.trail { CollisionMap },
        world.trains { CollisionMap },
        world.traversal { CollisionMap },
        world.triggers { CollisionMap },
        world.turrets { CollisionMap },
    ]
    physics.patch_collide ++> formats.brush_collision { generate_patch_collide }
    render.arena_screens ++> core.app {
        Postgame,
        BoardLine,
        draw_scoreboard,
        draw_postgame,
        draw_loading_info,
        postgame_score_line,
    }
    render.effects ++> core.app { EffectScene }
    render.flares ++> core.app { FlareRenderer }
    render.hud ++> [
        core.app { HudRenderer, HudStatus },
        core.console { HudRenderer },
    ]
    render.hud_models ++> core.app { HudModels, head_view }
    render.models ++> core.app { ModelScene }
    render.portal ++> core.app { PortalTarget, draw_portal_view }
    render.quake ++> core.app { QuakeRenderer }
    render.renderer ++> [
        core.app { Renderer, RenderPass, SMOKE_VIDEO },
        core.console { Color, DrawRectangle, DrawText },
        core.menu { Color },
    ]
    render.view_feedback ++> core.app { ViewFeedback }
    render.viewweapon ++> core.app { ViewWeapon }
    world.area_portals ++> [
        core.app { AreaPortalTick },
        core.savegame { HasAreaPortal, AreaPortalTick },
    ]
    world.arena ++> [
        core.app {
            ArenaMatch,
            MatchTick,
            ChooseSpawn,
            SpawnPoint,
            HasSpawn,
            match_of,
            join_match,
            standings,
            credit_impressive,
            competitor_name,
            score_rows,
            ordinal,
        },
        core.menu { ordinal },
        core.savegame { Competes, match_of },
        render.effects { ArenaMatch, HasMatch, Competes },
    ]
    world.arena_navigation ++> core.app {
        ArenaNavigationTick,
        ArenaContactIndex,
        prepare_arena_links,
    }
    world.body_queue ++> core.app { leave_corpse, in_no_drop }
    world.bot_ai ++> core.app { BotTactics }
    world.bot_character ++> core.app { Q3_SKILL_NAMES }
    world.bot_routes ++> [
        level.extract { NavMesh, build_navmesh },
        level.plan_player {
            NavMesh,
            HasNavMesh,
            BotRoute,
            Passage,
            Exits,
            plan_route,
            build_navmesh,
            jump_launch,
            jump_run_start,
        },
        level.routes { NavMesh, NavArea, Passage, Exits, Enters, UNREACHED },
    ]
    world.bot_trace ++> level.plan_player { BotTrace, trace_text, trace_point }
    world.bot_travel ++> level.plan_player { FollowRoute, TravelResult, set_travel_gravity }
    world.brushes ++> [
        core.app { BrushTick, ShootBrush, BlastBrush },
        core.savegame { BrushObject, HasBrush, show_brush },
    ]
    world.chthon ++> [
        core.app { ChthonTick },
        core.savegame { LightningEvent, HasLightning, boss_pose, BOSS_DORMANT, BOSS_GONE },
    ]
    world.clocks ++> core.app { ClockTick, HasClock }
    world.combat ++> [
        audio.feedback {
            CombatState,
            Projectile,
            HasProjectile,
            selected_weapon,
            shot_game,
            weapon_cue,
        },
        core.app {
            set_instagib,
            CombatState,
            CombatTick,
            Opponent,
            HasOpponent,
            ProjectileTick,
            weapon_input,
            select_weapon,
            change_weapon,
            cycle_weapon,
            pickup_switch,
            selected_weapon,
            owns_weapon,
            KillBox,
            ClearActors,
        },
        core.savegame {
            attack_duration,
            attack_event_count,
            current_profile,
            ensure_profiles,
            pain_length,
            reaction_length,
            select_death,
            select_profile,
            leaving_of,
            place_leaving,
            CombatState,
            Opponent,
            HasOpponent,
            Drops,
            show_wounds,
            Projectile,
            HasProjectile,
        },
        level.plan_player {
            Opponent,
            HasOpponent,
            CombatState,
            owns_weapon,
            has_ammo_for,
            weapon_rule,
        },
        nav.compile { Opponent, HasOpponent },
        render.effects { Projectile, HasProjectile, Opponent, HasOpponent },
        render.renderer {
            CombatState,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            selected_weapon,
        },
        render.viewweapon { CombatState },
    ]
    world.damage ++> core.app { Damage }
    world.demise ++> core.app { LieDead, mortality_of, in_touch, stand_again }
    world.doors ++> [
        core.app { DoorTick },
        core.savegame { Door, HasDoor, DoorMember, apply_pose },
        level.extract { door_parts, door_starts_open },
        level.guide { door_parts },
        level.plan_player { Door },
        nav.compile { Door, door_parts, door_starts_open },
    ]
    world.drops ++> [
        core.app { toss_items, TossTick },
        core.savegame {
            Flight,
            HasFlight,
            Carries,
            let_fall,
            end_flight,
            in_flight,
            drop_kind,
            dropped_items,
            flight_of,
            restore_drop,
        },
    ]
    world.environment ++> core.app { EnvironmentTick }
    world.exits ++> [
        core.app { ExitTick, exit_map, exit_spawn, exit_cinematic },
        level.extract { LevelExit, HasExit, exit_map },
        level.plan_player { LevelExit, HasExit, exit_map },
    ]
    world.falling ++> core.app { FallingTick, HasFallingObject }
    world.finale ++> [
        core.app { FinaleTick, Finale, HasFinale, intermission_camera, episode_text, RUNES_TEXT },
        core.savegame {
            TeleportTrain,
            HasTeleportTrain,
            Finale,
            HasFinale,
            SHUB_TEXT,
            settle_finale,
        },
    ]
    world.fixtures ++> core.app { FixtureTick }
    world.flares ++> render.flares { WatchFlares, FlareLens, FlarePlace }
    world.flyers ++> core.app { FlyerTick, HasFlyer, HasBomb }
    world.gates ++> [
        core.app { ApplyGates, rune_summary },
        core.savegame { ApplyGates },
    ]
    world.gibs ++> [
        core.app { GibTick },
        core.savegame { Gib, HasGib },
    ]
    world.hazards ++> [
        core.app { HazardTick },
        core.savegame { Hazard, HasHazard },
        nav.compile { Hazard, HasHazard },
    ]
    world.hearing ++> core.app { SoundReach, hearing_rule }
    world.inventory ++> [
        core.app { Inventory, quantity, CopyInventory, key_summary, AdjustInventory },
        core.savegame { Inventory, ItemStack, InventorySlot, AdjustInventory },
        level.guide { quantity },
        level.plan_player { quantity },
    ]
    world.level ++> [
        core.app { Level, spawn_player, Q1_SERVER_START },
        core.savegame { Level },
        level.extract { Level },
        level.plan_player { Level },
        level.routes { Level },
        nav.compile { Level },
        render.flares { Level },
        render.portal { Level },
        render.quake { Level },
    ]
    world.light_effects ++> core.app { combat_lights }
    world.lighting ++> [
        render.effects { Lighting },
        render.models { Lighting, Illumination },
        render.quake { Lighting, shift_light },
        render.viewweapon { Lighting, ModelLight, MODEL_LIGHT_VIEW },
        render.world_mesh { shift_light },
    ]
    world.lightstyles ++> core.app { LightStyles, HasLightStyles, LightStyleTick }
    world.map_areas ++> core.savegame { AreaPortal }
    world.missile_trails ++> render.effects { EmitTrails }
    world.models ++> [
        core.app { PlayerRig, ModelResource, Wears },
        render.effects { PLAYER_COLOR1, PLAYER_COLOR2 },
        render.models { ModelResource, HasModelResource, GatherModels, ModelDraw },
        render.viewweapon { powerup_shaders, POWERUP_INVISIBLE, PLAYER_COLOR1, lerp_tag },
    ]
    world.monster_count ++> core.app { monster_total }
    world.motion ++> core.app { CaptureMotion }
    world.movement ++> [
        core.app { MovePlayer, SetStance },
        level.extract { MovePlayer, MovementProfile },
    ]
    world.mover_ramp ++> core.savegame { ramp_rest }
    world.objectives ++> [
        level.extract {
            Objective,
            mover_objectives,
            mover_blocked,
            exit_objectives,
            train_objectives,
        },
        level.guide { mover_blocked, objective_mover },
        level.plan_player { objective_mover, mover_objectives, exit_objectives },
    ]
    world.particle_field ++> [
        level.guide { Particle, particle_field, PARTICLE_GLOW },
        render.effects { ParticleField, HasParticles, puff_state },
        render.particles {
            Particle,
            ParticleField,
            PARTICLE_LIMIT,
            QUAKE_RAMP1,
            QUAKE_RAMP2,
            QUAKE_RAMP3,
        },
    ]
    world.particles ++> [
        core.app { Explosion, HasExplosion, ImpactSound, HasImpactSound, spawn_effect },
        render.effects {
            Explosion,
            HasExplosion,
            ShotTrail,
            HasTrail,
            ImpactMark,
            HasMark,
            mark_axes,
            MARK_TOTAL_TIME,
            MARK_FADE_TIME,
        },
        render.renderer { HasTrail, ShotTrail },
    ]
    world.patrols ++> [
        core.app { PatrolTick },
        core.savegame { Patrols, Holds },
    ]
    world.pickups ++> [
        core.app { PickupTick },
        core.savegame { Pickup, HasPickup, remove_pickup },
        level.plan_player { Pickup, HasPickup },
        nav.compile { Pickup, HasPickup },
    ]
    world.podium ++> core.app { PodiumTick, arena_intermission, raise_podium }
    world.portals ++> [
        render.effects { perpendicular, rotate_about },
        render.portal { portal_view, surface_plane },
        render.quake { surface_plane },
    ]
    world.powerups ++> [
        core.app {
            PowerupTick,
            UseItem,
            Powerup,
            Empowered,
            empowered,
            powerup_left,
            powerup_rule,
            owned_items,
            stored_kinds,
            item_label,
            effect,
        },
        core.savegame { Powerup, Empowered },
        render.viewweapon { Empowered, Powerup },
    ]
    world.reflection ++> core.app { PlayerBody, HasBody, show_body, follow_body }
    world.rotators ++> [
        core.app { RotatorTick },
        core.savegame { Rotator, HasRotator, place },
    ]
    world.shadows ++> render.effects {
        CastShadows,
        ShadowCut,
        ShadowSight,
        shadow_caster,
        SHADOW_MARK,
    }
    world.shooters ++> [
        core.app { ShooterTick },
        core.savegame { Shooter, HasShooter },
    ]
    world.signals ++> [
        core.app { SignalTick, progress_summary, progress_for },
        core.savegame { Signal, HasSignal, DelayedUse, HasProgress, Progress },
        level.extract { Signal },
    ]
    world.speakers ++> [
        audio.feedback { Speaker, HasSpeaker },
        core.app { SpeakerTick },
        core.savegame { Speaker, HasSpeaker },
    ]
    world.targets ++> [
        core.app { TargetTick, HasHelp, HelpComputer, carry_help },
        core.savegame { HelpComputer, HasHelp, help_for, help_field, help_text },
    ]
    world.teardown ++> core.app { destroy_graph, level_roots }
    world.trail ++> core.app { TrailTick, PlayerTrail, trail_of }
    world.trains ++> [
        core.app { TrainTick, ShootMover, BlastMover },
        core.savegame { Train, HasTrain, TrackPoint, HasTrack, train_position },
        level.extract { Train, HasTrain, TrackPoint, TrackNext, TrainRoute },
        nav.compile { Train, HasTrain, secret_open_motion },
    ]
    world.traversal ++> [
        core.app { TraversalTick, TeleportMonsters },
        core.savegame { Traversal, HasTraversal },
        nav.compile {
            Traversal,
            HasTraversal,
            Destination,
            ArrivesAt,
            touches_volume,
            sweeps_volume,
        },
    ]
    world.triggers ++> [
        core.app { TriggerTick, ShootTrigger, MonsterJumpTick },
        core.savegame { TouchTrigger, HasTrigger },
        level.guide { TouchTrigger, HasTrigger },
    ]
    world.turrets ++> [
        core.app { TurretTick, HasTurret },
        core.savegame { Turret, HasTurret, Mans, pose_turret },
    ]
    world.vitals ++> core.app { CrashLand, VoiceTick, voice_of }
    world.wading ++> core.app { ImmerseBots }
    world.weapons ++> [
        core.app { owned_kind },
        render.viewweapon { ViewWeaponRule, GunAnimation, grenade_frame, switch_frame },
    ]
    world.world ++> [
        audio.feedback { World, Player },
        core.app {
            World,
            Area,
            Player,
            ThinkPass,
            VisPass,
            area_containing,
            area_of,
            move_to_area,
        },
        core.savegame { World, Player, In, move_to_area },
        level.extract { World, Player },
        level.guide { World, Player },
        level.plan_player { World, Player },
        nav.compile { World },
        render.effects { World, Player },
        render.flares { World },
        render.models { World },
        render.portal { World },
        render.renderer { World, Area },
        render.view_feedback { Player },
        render.view_sway { Player },
        render.viewweapon { Player },
    ]
}

graph import engine.assets {
    content ++> [
        library { archive_paths, loose_file },
        pk3 { archive_paths },
    ]
    generated ++> [
        catalog { with_generated },
        content { with_generated },
        library { generated_on, generated_miptex },
    ]
    library ++> catalog { AssetLibrary, ModelAsset }
    materials ++> pk3 { ModelMaterial, model_materials, material_name }
    pak ++> [
        generated { PakArchive },
        library { PakArchive, open_pak },
    ]
    pk3 ++> library { Pk3Assets, default_texture }
}

graph import engine.audio {
    streams ++> feedback { RawStream, BackgroundTrack, cd_track_names }
}

graph import engine.console {
    cvar ++> shell { ConsoleName, Cvar, CVAR_ARCHIVE, CVAR_ROM, CVAR_USER_CREATED }
}

graph import engine.core {
    campaign ++> app { Campaign, Remember, Recall, pack_campaign, unpack_campaign }
    cinematic ++> app { CinematicPlayer }
    clock ++> app { Clock }
    console ++> app { Console }
    framelog ++> app { FrameLog }
    menu ++> app { LevelMenu, game_directory }
    preferences ++> app { Preferences }
    save_format ++> [
        app { SNAPSHOT_HEADER },
        campaign { SNAPSHOT_HEADER },
        savegame { SNAPSHOT_HEADER },
    ]
    savegame ++> [
        app { snapshot, restore, write_save, read_save },
        preferences { read_save, write_save, values },
    ]
    workbench ++> app { Workbench, NoWorkbench }
}

graph import engine.formats {
    animated ++> [
        q1.item_model { AnimatedModel, AnimatedSurface, AnimationFrame },
        q1.model {
            AnimatedModel,
            AnimatedSurface,
            AnimationFrame,
            AnimationGroup,
            model_count,
            model_name,
        },
        q2.model { AnimatedModel, AnimatedSurface, AnimationFrame, model_name, model_count },
        q2.sprite { model_count, model_name },
        q3.model {
            AnimatedModel,
            AnimatedSurface,
            AnimationFrame,
            ModelTag,
            TagFrame,
            model_name,
            model_count,
        },
    ]
    anorms ++> animated { quake_vertex_normal }
    botscript ++> botconfig { ScriptToken, TT_STRING, TT_NUMBER, TT_NAME, TT_PUNCTUATION }
    bsp ++> [
        aas { i32_at, u16_at, f32_at, vec_at, require_range },
        animated { Texture, require_range },
        brush_collision { Bsp, brush_climbable, brush_current_bits, current_flow },
        q1.bsp {
            Bsp,
            Texture,
            TexInfo,
            Face,
            Plane,
            Branch,
            Leaf,
            Model,
            require_range,
            i32_at,
            u16_at,
            f32_at,
            vec_at,
            bounds_at,
            records,
            check_index,
            parse_entities,
        },
        q1.collision { Bsp },
        q1.item_model { Bsp, Face, Texture },
        q1.model { Texture, require_range, i32_at, f32_at, vec_at },
        q1.sprite { Texture, require_range, i32_at },
        q1.wad { Texture, i32_at, require_range },
        q2.bsp {
            Brush,
            AreaLink,
            Bsp,
            Texture,
            TexInfo,
            Face,
            Plane,
            Branch,
            Leaf,
            Model,
            require_range,
            i32_at,
            u16_at,
            s16_at,
            f32_at,
            vec_at,
            bounds_at,
            records,
            check_index,
            parse_entities,
        },
        q2.model { Texture, require_range, i32_at, u16_at, s16_at, vec_at },
        q2.sprite { require_range, i32_at },
        q3.bsp {
            FogVolume,
            FlareSurface,
            Brush,
            Bsp,
            Texture,
            Face,
            Plane,
            Branch,
            Leaf,
            Model,
            require_range,
            i32_at,
            f32_at,
            vec_at,
            records,
            check_index,
            parse_entities,
        },
        q3.model { require_range, i32_at, s16_at, f32_at, vec_at },
    ]
    film ++> [
        q2.cin { Film, FilmPicture },
        q3.roq { Film, FilmPicture },
    ]
    sprite ++> [
        q1.sprite { SpriteFrame },
        q2.sprite { SpriteFrame },
    ]
}

graph import engine.formats.q1 {
    bsp ++> item_model { parse_bsp }
    wad ++> sprite { indexed_rgba }
}

graph import engine.formats.q3 {
    curve ++> bsp {
        Vertex,
        CurveGrid,
        subdivide_patch,
        stitch_all_patches,
        fix_all_shared_lod_errors,
        CURVE_SUBDIVISIONS,
    }
}

graph import engine.level {
    graph ++> [
        budget { LevelGraph, Place, graph_places, graph_things, thing_place },
        extract {
            LevelGraph,
            Place,
            Move,
            Gate,
            Opener,
            Thing,
            Holds,
            Guards,
            Bars,
            Offers,
            DoneFrom,
            Contains,
            StandsIn,
        },
        guide { LevelGraph, Place, graph_places, graph_gates },
        prove {
            LevelGraph,
            Place,
            Move,
            Gate,
            Bars,
            Holds,
            graph_places,
            graph_gates,
            graph_openers,
            graph_tokens,
            opener_places,
            barred_places,
        },
        routes { LevelGraph, Place, Move, Holds, graph_places },
        solve { LevelGraph, Place, Move, Opener, graph_places, graph_openers, opener_places },
    ]
    guide ++> plan_player { Guide, HasGuide }
    prove ++> solve { Search, search_of }
    routes ++> plan_player { graph_aas }
    solve ++> [
        guide { Solver, SolveJob, Plan, MoveStep, DoStep },
        plan_player { Solver, Plan, Step, MoveStep, DoStep, Bans },
    ]
}

graph import engine.math {
    vec3 ++> [
        aabb { Vec3 },
        interpolation { Vec3 },
        orientation { Vec3, forward_from, right_from },
    ]
}

graph import engine.physics {
    patch_collide ++> collision { PatchCollide }
}

graph import engine.render {
    cubes ++> renderer { CubeBatch }
    effects ++> [
        flares { EffectQuads, EFFECT_BLEND_ADD, effect_byte },
        portal { EffectScene },
    ]
    flares ++> portal { FlareRenderer }
    gpu ++> [
        cubes {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
            pack_floats,
        },
        effects {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
            projection_matrix,
            pack_floats,
        },
        flares { Matrix, view_projection, view_matrix, projection_matrix, read_depth },
        models {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
            depth_equal,
            upload_float_texture,
        },
        particles { GpuMesh, GpuProgram, VertexAttribute, GL_FLOAT, view_projection, pack_floats },
        polygons {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
        },
        quake {
            GpuMesh,
            GpuProgram,
            VertexAttribute,
            Matrix,
            GL_FLOAT,
            GL_UNSIGNED_BYTE,
            view_projection,
            depth_equal,
            pack_floats,
        },
        renderer { Matrix, shader_text },
        world_mesh { MESH_VERTEX_LIMIT },
    ]
    hud ++> [
        arena_screens { HudRenderer },
        hud_models { HudRenderer, HudPic, HudStatus, StatusHead },
    ]
    hud_models ++> arena_screens { HudModels }
    models ++> [
        arena_screens { ModelRenderer },
        effects { ModelRenderer, upload_skin },
        flares { upload_skin },
        hud_models { ModelRenderer },
        portal { ModelScene },
        viewweapon { ModelRenderer, open_model_pass, end_model_pass, MODEL_ENTITY_COLOR },
    ]
    particles ++> effects { ParticleRing }
    polygons ++> effects { ScenePolygons, POLYGON_BLEND_ALPHA, POLYGON_BLEND_DARKEN }
    portal ++> hud_models {
        PortalTarget,
        rlEnableFramebuffer,
        rlDisableFramebuffer,
        rlClearColor,
        rlClearScreenBuffers,
        rlViewport,
        GetRenderWidth,
        GetRenderHeight,
    }
    quake ++> [
        effects { QuakeRenderer, stage_color },
        flares { rlUnloadTexture, rlTextureParameters, fog_coords, fog_density },
        hud_models { rlDrawRenderBatchActive },
        models {
            QuakeRenderer,
            rlLoadTexture,
            rlUnloadTexture,
            rlTextureParameters,
            rlDrawRenderBatchActive,
            BeginBlendMode,
            EndBlendMode,
            rlDisableDepthMask,
            rlEnableDepthMask,
            rlDisableBackfaceCulling,
            rlEnableBackfaceCulling,
            fog_coords,
            packed_tcmods,
            apply_tcmods,
            stage_color,
            stage_blend,
            packed_deforms,
        },
        portal {
            rlDrawRenderBatchActive,
            rlLoadTexture,
            rlTextureParameters,
            rlUnloadTexture,
            QuakeRenderer,
        },
        viewweapon { rlDrawRenderBatchActive },
    ]
    renderer ++> [
        hud_models { Camera3D, Vector3, BeginMode3D, EndMode3D },
        portal { Camera3D, Vector3, BeginMode3D, EndMode3D, rlSetClipPlanes },
    ]
    view_sway ++> [
        view_feedback { ViewSway, ViewBase, ViewPlacement, view_sway_for },
        viewweapon { ViewPlacement },
    ]
    viewweapon ++> [
        hud_models { Matrix, rlSetMatrixProjection },
        portal { Matrix, rlGetMatrixProjection, rlSetMatrixProjection },
    ]
    world_mesh ++> [
        models { WORLD_WAVE_GLSL, SHADER_DEFORM_GLSL, SpriteQuad, sprite_quad },
        quake {
            IndexLists,
            IndexSpan,
            SurfaceBatch,
            VisibleIndices,
            ChunkIndices,
            BrushGroup,
            BrushModel,
            WORLD_VERTEX_STRIDE,
            WORLD_FOG_LIMIT,
            fit_light_atlas,
            SURFACE_LIGHTMAP,
            SURFACE_ALPHA_SHIFT,
            SURFACE_EMISSION,
            SURFACE_VERTEX_COLOR,
            SURFACE_STYLED,
            PASS_LIT,
            PASS_SKY,
            PASS_LIQUID,
            PASS_TRANSLUCENT,
            PASS_BASE,
            PASS_ADDITIVE,
            PASS_LAYERED,
            PASS_FOG,
            PASS_FOG_TWO_SIDED,
            LIT_VS,
            LIT_FS,
            WARP_VS,
            WARP_FS,
            SKY_VS,
            SKY_FS,
            OPEN_SKY_VS,
            OPEN_SKY_FS,
            SKY_BOX_VS,
            SKY_BOX_FS,
            SKY_BOX_STRIDE,
            BACKDROP_VS,
            BACKDROP_FS,
            BACKDROP_VERTICES,
            CURVE_LOD_ERROR,
            lod_error_for_volume,
            grid_lines,
            grid_steps,
            grid_level,
            grid_index_bytes,
            sky_box_vertices,
            triangle_points,
            face_triangles,
            BASE_VS,
            BASE_FS,
            STAGE_VS,
            STAGE_FS,
            FOG_VS,
            FOG_FS,
            batch_key,
            assign_chunks,
            face_index_bytes,
            SPRITE_STAMP_CORNERS,
            gather_indices,
            pack_world_face,
            wave_code,
        },
    ]
}

graph import engine.world {
    area_portals ++> level { load_area_portals, chart_areas, HasAreaPortal }
    arena ++> [
        bot_ai { ArenaMatch, Competes, match_of, competitor_name },
        combat { ChooseSpawn },
        podium { ArenaMatch, ChooseSpawn, standings },
    ]
    body_queue ++> [
        bot_tactics { Corpse, damage_corpse },
        combat {
            Corpse,
            HasCorpse,
            CorpseTick,
            leave_corpse,
            damage_corpse,
            shootable,
            in_no_drop,
        },
        demise { in_no_drop },
        level { load_no_drop },
        shadows { Corpse, HasCorpse },
    ]
    bot_character ++> [
        bot_ai {
            BotCharacter,
            BotState,
            ActivateGoal,
            entity_visible,
            bot_travel_flags,
            bot_aggression,
            wants_to_retreat,
            wants_to_chase,
        },
        bot_obstacles { ActivateGoal, MAX_ACTIVATEAREAS },
        bot_tactics { BotCharacter, BotState },
        combat { BotCharacter, BotState, entity_visible, enemy_view },
    ]
    bot_chat ++> [
        bot_ai {
            BotChatState,
            ConsoleMessage,
            TIME_BETWEENCHATTING,
            CHAT_EC,
            CONTEXT_NORMAL,
            CONTEXT_NEARBYITEM,
            CONTEXT_NAMES,
            CONTEXT_REPLY,
            MTCONTEXT_MISC,
            MTCONTEXT_INITIALTEAMCHAT,
            MTCONTEXT_REPLYCHAT,
            MTCONTEXT_CTF,
            MATCH_NETNAME,
            MATCH_MESSAGE,
            ST_TEAM,
            find_match,
            reply_chat,
            replace_synonyms,
            unify_white_spaces,
            initial_chat,
            enter_chat,
            chat_time,
            easy_client_name,
            weapon_name_for_means,
            random_weapon_name,
        },
        bot_character { BotChatState },
    ]
    bot_goals ++> [
        arena_navigation {
            LevelItem,
            HasLevelItem,
            CampSpot,
            HasCampSpot,
            bot_items,
            add_level_item,
            floating_item,
            jump_pad_area,
        },
        bot_ai {
            BotItems,
            BotGoal,
            UpdateLevelItems,
            NearestCampSpot,
            bot_items,
            choose_item_goal,
            reached_goal,
            touching_goal,
            air_goal,
        },
        bot_character { GoalState, BotGoal },
        bot_obstacles { BotGoal },
    ]
    bot_obstacles ++> bot_ai { FindActivator, activate_weapon, mover_offset }
    bot_routes ++> [
        arena_navigation { NavMesh, HasNavMesh },
        bot_ai { NavMesh, HasNavMesh, AvoidSpot, AVOID_ALWAYS, predict_mover },
        bot_character { BotRoute, NavMesh, AvoidReach, AvoidSpot },
        bot_goals { NavMesh, Passage, Exits, area_travel_time, exits_travel_time },
        bot_obstacles { NavMesh, area_travel_time },
        bot_travel { NavMesh, Passage, BotRoute, AvoidReach, jump_launch },
        combat { NavMesh, HasNavMesh, plan_route },
    ]
    bot_tactics ++> bot_ai {
        aim_point,
        attack_move,
        choose_weapon,
        rule_for,
        foe_height,
        armed_with,
        act_bot,
        can_step,
    }
    bot_travel ++> [
        bot_character { TravelResult },
        bot_tactics { gap_distance, predict_jump },
        combat { FollowRoute, TravelResult, TRAVEL_JUMP_SPEED },
        objectives { BODY_REACH_BELOW, BODY_REACH_ABOVE },
    ]
    bot_weights ++> [
        bot_ai {
            bot_inventory,
            battle_inventory,
            INVENTORY_HEALTH,
            INVENTORY_ROCKETLAUNCHER,
            INVENTORY_RAILGUN,
            INVENTORY_SLUGS,
            INVENTORY_BFG10K,
            INVENTORY_BFGAMMO,
        },
        bot_character {
            INVENTORY_QUAD,
            INVENTORY_HEALTH,
            INVENTORY_ARMOR,
            INVENTORY_BFG10K,
            INVENTORY_BFGAMMO,
            INVENTORY_RAILGUN,
            INVENTORY_SLUGS,
            INVENTORY_LIGHTNING,
            INVENTORY_LIGHTNINGAMMO,
            INVENTORY_ROCKETLAUNCHER,
            INVENTORY_ROCKETS,
            INVENTORY_PLASMAGUN,
            INVENTORY_CELLS,
            INVENTORY_GRENADELAUNCHER,
            INVENTORY_GRENADES,
            INVENTORY_SHOTGUN,
            INVENTORY_SHELLS,
            ENEMY_HEIGHT,
            ENEMY_HORIZONTAL_DIST,
        },
        bot_tactics { best_fight_weapon },
    ]
    brushes ++> level { load_brushes }
    chthon ++> level { load_lightning, connect_electrodes }
    clocks ++> level { load_clocks }
    combat ++> [
        arena_navigation { Opponent, HasOpponent },
        bot_ai { Opponent, HasOpponent, CombatState, Projectile, HasProjectile },
        bot_tactics {
            Opponent,
            CombatState,
            Projectile,
            HasProjectile,
            WeaponImpact,
            line_of_fire,
            strike,
            request_sound,
            WEAPON_SWITCH_TIME,
        },
        brushes { Opponent, HasOpponent, CombatState, damage_opponent },
        chthon { Opponent, HasOpponent, Projectile, HasProjectile, CombatState, request_sound },
        doors { Opponent, HasOpponent, damage_opponent },
        falling { Opponent, HasOpponent, CombatState, damage_opponent },
        finale { Opponent, HasOpponent, CombatState, request_sound },
        flyers { CombatState, WeaponImpact, blast_actors },
        hazards { Opponent, HasOpponent, damage_opponent },
        hearing { Projectile, HasProjectile },
        level { load_opponent_signals },
        light_effects {
            Opponent,
            HasOpponent,
            CombatState,
            Projectile,
            HasProjectile,
            muzzle_flash_age,
            selected_weapon,
            shot_game,
        },
        missile_trails { Projectile, HasProjectile },
        monster_count { Opponent, HasOpponent },
        motion { Projectile, HasProjectile },
        objectives { Opponent, HasOpponent },
        patrols { Opponent, HasOpponent },
        podium { Opponent },
        pusher { Opponent, HasOpponent, Drops, monster_collision, monster_body_key },
        rotators { Opponent, damage_opponent },
        shadows { Opponent, HasOpponent },
        shooters { Projectile, HasProjectile },
        targets {
            Opponent,
            HasOpponent,
            CombatState,
            WeaponImpact,
            blast_actors,
            damage_opponent,
            actor_fraction,
            opponent_fraction,
        },
        trains { Opponent, damage_opponent },
        traversal {
            KillBox,
            CombatState,
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            damage_opponent,
        },
        triggers { Opponent, HasOpponent },
        turrets {
            Opponent,
            HasOpponent,
            Projectile,
            HasProjectile,
            notices,
            request_sound,
            damage_opponent,
        },
        wading { Opponent, HasOpponent },
    ]
    damage ++> [
        brushes { Damage, blast_strength },
        combat { Damage, blast_strength },
        doors { Damage },
        environment { Damage },
        falling { Damage },
        hazards { Damage },
        pickups { Heal },
        rotators { Damage },
        targets { Damage },
        trains { Damage, blast_strength },
        traversal { Damage },
        turrets { Damage },
        vitals { Damage },
    ]
    demise ++> [
        combat { body_struck },
        damage { body_struck },
        reflection { death_pending },
        vitals { Mortality, HasMortality },
    ]
    doors ++> [
        area_portals { Door, HasDoor, DoorMember },
        bot_obstacles { Door, HasDoor, DoorMember },
        chthon { Door, HasDoor },
        level { load_doors, connect_targets, pose_doors, flood_doors },
        objectives { Door, HasDoor, DoorMember, door_parts, door_starts_open },
        secret_doors { door_direction, mover_voices },
        trains { Door, HasDoor, DoorMember, damage_mover, mover_voices, mover_voice },
        traversal { door_direction },
        triggers { Door, resolve_targets, authored_cue },
    ]
    drops ++> [
        bot_goals { in_flight },
        combat { toss_items },
        pusher { in_flight },
    ]
    environment ++> wading { EnvironmentTick }
    exits ++> [
        level { load_exits },
        objectives { LevelExit },
    ]
    falling ++> level { load_falling_objects }
    finale ++> [
        level { load_finale },
        traversal { TeleportTrain, teleport_train_at, telefrag },
    ]
    fixtures ++> [
        combat { Fixture, Hums },
        finale { Fixture },
        level { load_fixture_uses },
        missile_trails { Fixture, HasFixture },
    ]
    flares ++> level { seed_flares }
    flyers ++> level { load_flyers }
    gates ++> level { load_gates }
    gibs ++> [
        body_queue { GibRule, GibsInto, throw_gibs, gibs_at },
        combat { GibRule, gibs_at, throw_gibs },
        demise { GibRule, GibDice, gibs_at, gib_velocity, throw_gibs },
        finale { GibsInto, GibDice, launch_gib },
        missile_trails { Gib, HasGib },
    ]
    hazards ++> level { load_hazards }
    inventory ++> [
        bot_character { quantity },
        bot_tactics { quantity, AdjustInventory },
        bot_weights { quantity },
        combat { Inventory, quantity, AdjustInventory },
        doors { quantity, AdjustInventory },
        drops { quantity },
        exits { Inventory },
        gates { Inventory, quantity },
        objectives { quantity },
        pickups { Inventory, AdjustInventory, InventorySlot, ItemStack, quantity },
        powerups { Inventory, AdjustInventory, quantity },
        signals { Inventory, quantity, AdjustInventory },
        world { Inventory },
    ]
    level ++> [
        bot_ai { Level },
        hearing { Level },
        podium { Level },
        teardown { Level },
        wading { Level },
    ]
    lighting ++> [
        level { Lighting, LightPointSource, LightSpot, load_light_grid },
        light_effects { Lighting, FlashLight },
        models { ModelLight },
    ]
    lightstyles ++> [
        finale { LightStyles, HasLightStyles },
        level { load_light_styles },
        lighting { LightStyles },
    ]
    liquids ++> [
        bot_goals { LiquidSpace, TraceLiquid },
        bot_tactics { LiquidProbe },
        bot_travel { LiquidProbe },
        combat { LiquidProbe },
        doors { LiquidSpace, LiquidVolume, HasLiquid },
        level {
            LiquidSpace,
            SampleLiquid,
            LiquidSample,
            LiquidProbe,
            BrushLiquids,
            Immersion,
            liquid_kind,
            load_liquids,
        },
        monster_move { LiquidProbe },
        world { Immersion },
    ]
    map_areas ++> [
        area_portals {
            AreaMap,
            MapArea,
            AreaPortal,
            AreaProbe,
            HasAreaMap,
            Within,
            Joins,
            FloodAreaConnections,
        },
        level { AreaMap, MapArea, AreaProbe, Within },
        models { MapArea, Within },
    ]
    models ++> [
        body_queue { PlayerRig, LerpFrame, ModelResource, Wears, HasVisual },
        bot_tactics { PlayerRig, WeaponKit },
        chthon { ModelResource, UsesModel },
        combat { Visual, ModelResource, UsesModel, PlayerRig },
        drops { ModelResource, UsesModel, attach_model },
        finale { Visual, ModelResource },
        fixtures { Visual },
        flyers { Visual },
        gibs { ModelResource, Visual, attach_model },
        light_effects { PlayerRig, WeaponKit, Holds, RIG_FLASH_TIME },
        missile_trails { ModelResource, UsesModel },
        pickups { Visual },
        player_rig { PlayerRig, AnimationClip, LerpFrame, ModelResource, WeaponKit, Wears, Holds },
        podium { Visual, HasVisual, PlayerRig, WeaponKit, Holds },
        reflection { HasVisual, PlayerRig, WeaponKit },
        shadows { Visual, PlayerRig },
    ]
    monster_move ++> combat {
        MonsterBody,
        StepSpace,
        WalkMove,
        MoveToGoal,
        SlideMove,
        anglemod,
        vectoyaw,
        sweep_entry,
        sweep_normal,
        touching_face,
    }
    movement ++> [
        combat { MovePlayer, MovementProfile, movement_profile, slide },
        demise { MovementProfile, MovePlayer },
        level { MovementProfile, movement_profile, unstick },
        navigation { step_slide },
    ]
    mover_ramp ++> doors { MoverRamp, q2_mover_ramp, ramp_step, ramp_rest }
    navigation ++> [
        bot_travel { waypoint_reached },
        combat { RouteSearch, RouteQueue, walk_edge, waypoint_reached },
    ]
    opponent_rule ++> [
        combat { AttackProfile, Gait, Reaction, FrameEvent, Leaving, rule_profiles },
        monster_move { OpponentRule },
    ]
    particle_field ++> [
        level { particle_field },
        missile_trails {
            ParticleField,
            HasParticles,
            quake_rocket_trail,
            quake_trail_kind,
            quake2_rocket_trail,
            quake2_blaster_trail,
            quake2_diminishing_trail,
            quake3_smoke_trail,
            quake3_blood_trail,
            quake2_teleporter_particles,
            quake2_bfg_particles,
        },
        particles {
            ParticleField,
            HasParticles,
            particle_field,
            quake_particle_explosion,
            quake_particle_effect,
            quake_lava_splash,
            quake_teleport_splash,
            quake2_particle_effect,
            quake2_explosion_particles,
            quake2_blaster_particles,
            quake2_teleport_particles,
            quake2_rail_trail,
            spark_spray,
        },
    ]
    particles ++> [
        bot_tactics { rail_trail, beam_trail, impact_spray, wall_impact },
        chthon { beam_trail, explode },
        combat {
            impact_spray,
            wall_impact,
            ParticleTick,
            rail_trail,
            beam_trail,
            explode,
            blast_kind,
            missile_hit_flesh,
            spawn_effect,
        },
        finale { teleport_splash },
        flyers { explode },
        hearing { Explosion, HasExplosion, ImpactSound, HasImpactSound },
        level { MarkSurfaces, HasMarkSurfaces },
        light_effects { Explosion, HasExplosion, impact_roll },
        pusher { explode },
        shadows { ImpactMark, mark_fragments },
        targets { impact_spray, beam_trail, explode, blast_kind },
        traversal { teleport_splash, spawn_effect },
    ]
    pickups ++> [
        arena_navigation { Pickup, HasPickup, PickupTick, touch_reach },
        bot_goals { Pickup, HasPickup },
        combat { Pickup },
        doors { Pickup },
        drops { Pickup, PickupRule, HasPickup },
        level { load_pickup_signals },
        objectives { Pickup, HasPickup },
        pusher { Pickup, HasPickup, remove_pickup, item_view, item_lift },
        targets { Pickup, HasPickup, PickupTick },
        trains { Pickup },
    ]
    player_rig ++> [
        body_queue { PoseRig },
        bot_tactics { hold_kit },
        combat { PoseRig, rig_sound, reset_rig },
        podium { PoseRig, hold_kit, reset_rig },
        reflection { PoseRig, hold_kit, rig_sound },
    ]
    portals ++> level { load_portals }
    powerups ++> [
        bot_ai { empowered },
        bot_character { empowered },
        bot_tactics { damage_scale, fire_interval_scale },
        bot_weights { empowered },
        combat { damage_scale, fire_interval_scale, empowered },
        damage { effect, power_armor_save },
        drops { Empowered, Powerup },
        environment { empowered },
        light_effects { Empowered, Powerup },
        models { Empowered, Powerup },
        movement { empowered, speed_scale },
        pickups { GrantPowerup, Powerup, Empowered, effect, stored_kinds },
        shadows { Empowered, Powerup },
        targets { Powerup, Empowered },
        vitals { empowered },
    ]
    pusher ++> [
        doors { Pushable, HullStep, GatherPushables, push_move, riders_of, clear_item },
        rotators { Pushable, HullStep, GatherPushables, push_move },
        trains { Pushable, HullStep, GatherPushables, push_move, clear_item },
        turrets { Pushable, HullStep, GatherPushables, push_move },
    ]
    rotators ++> level { load_rotators }
    secret_doors ++> level { load_secret_doors }
    shooters ++> [
        level { load_shooters },
        targets { move_direction },
    ]
    signals ++> [
        area_portals { Signal, HasSignal },
        bot_obstacles { Signal, Targets },
        brushes { Signal, HasSignal, Fire },
        chthon { Signal, HasSignal, Fire },
        clocks { Signal, HasSignal, Fire },
        combat { Signal, HasSignal, Fire },
        doors { Signal, Fire, Targets, Kills, HasSignal, DelayedUse, progress_for, note_chain },
        exits { Signal, HasSignal, Fire, note_chain },
        falling { Signal, HasSignal },
        finale { Signal, HasSignal, Fire },
        fixtures { Signal, HasSignal },
        flyers { Signal, HasSignal, Fire },
        hazards { Signal, HasSignal, note_chain },
        level { Signal },
        lightstyles { Signal, HasSignal },
        map_areas { Signal },
        objectives { Signal, Targets },
        patrols { Fire },
        pickups { Signal, HasSignal, Fire },
        rotators { Signal, HasSignal },
        secret_doors { Signal },
        shooters { Signal, HasSignal },
        speakers { Signal, HasSignal },
        targets { Signal, HasSignal },
        trains { Signal, HasSignal, Fire, note_chain },
        traversal { Signal, HasSignal, note_chain },
        triggers { Signal, Fire, HasSignal, Targets },
    ]
    spawns ++> level { active_entities }
    speakers ++> [
        body_queue { Speaker },
        chthon { Speaker, HasSpeaker },
        combat { Speaker },
        doors { Speaker, HasSpeaker },
        fixtures { Speaker },
        hearing { Speaker, HasSpeaker },
        level { load_speakers },
        shooters { Speaker, HasSpeaker },
        targets { Speaker, HasSpeaker },
        trains { Speaker },
        traversal { Speaker, HasSpeaker },
    ]
    targets ++> level { load_targets }
    trail ++> combat { TrailMark, first_crumb, next_crumb, trail_clock }
    trains ++> [
        finale { TrackPoint, HasTrack, TrackNext },
        flyers { TrackPoint, TrackNext, HasTrack },
        level { load_trains },
        objectives { Train, HasTrain, secret_open_motion },
        patrols { TrackPoint, TrackNext },
        secret_doors { Train, TrackPoint, TrackNext, HasTrack, attach_train, voice_train },
    ]
    traversal ++> [
        arena_navigation { Traversal, HasTraversal, TraversalTick },
        level { load_traversal },
    ]
    triggers ++> [
        exits { trigger_volume },
        hazards { trigger_volume },
        level { load_triggers, load_monster_jumps },
        objectives { TouchTrigger, HasTrigger, Activates },
        traversal { trigger_volume },
    ]
    turrets ++> level { load_turrets }
    vitals ++> reflection { q3_gibbed }
    weapons ++> [
        bot_ai { WeaponRule },
        bot_tactics { WeaponRule },
        combat { WeaponRule, owned_kind },
    ]
    world ++> [
        area_portals { World, BspArea },
        arena { World, Actor },
        arena_navigation { World, Player },
        body_queue { World, Entity, Area, In, move_to_area },
        bot_ai { World, Player, Actor },
        bot_character { Actor, Player },
        bot_goals { World },
        bot_obstacles { World },
        bot_routes { World },
        bot_tactics { World, Player },
        bot_travel { Player },
        bot_weights { Actor },
        brushes { World, Player },
        chthon { World, Player },
        clocks { World },
        combat { World, Player, area_of, move_to_area },
        damage { Actor, Player },
        demise { World, Player },
        doors { World, Player },
        drops { World, Player, Area, In, move_to_area },
        environment { Player },
        exits { World },
        falling { World, Player },
        finale { World, Entity, Player },
        fixtures { World, Entity },
        flares { World },
        flyers { World, Entity, Player },
        gates { World },
        gibs { World, Entity, In, area_of, move_to_area },
        hazards { World, Player },
        hearing { World },
        level { World, BspArea, Player, move_to_area },
        light_effects { World, Player },
        lightstyles { World },
        map_areas { World, Area },
        missile_trails { World },
        models { World, Area, Entity, In, Actor, Occupied, index_occupancy },
        monster_count { World },
        monster_move { Player },
        motion { World, Area, Entity, In, Occupied },
        movement { Player },
        objectives { World, Player },
        particle_field { World },
        particles { World },
        patrols { World },
        pickups { World, Entity, Player, In },
        podium { World, Entity, move_to_area },
        portals { World, Entity },
        powerups { Actor },
        pusher { World, Entity, Player },
        reflection { World, Entity, Player, Area, move_to_area },
        rotators { World, Player },
        secret_doors { World },
        shadows { World, Entity, Actor, Player },
        shooters { World },
        signals { World },
        speakers { World },
        targets { World, Player },
        trail { World, Player },
        trains { World, Player },
        traversal { World, Player },
        triggers { World, Player },
        turrets { World, Player },
        vitals { Player },
        wading { World },
    ]
}

graph import games {
    arena_character ++> [
        hud_art { player_part, animation_settings },
        opponents { character_rig, CharacterRig, character_body, weapon_kits, powerup_shells },
    ]
    arenas ++> opponents { BotInfo, load_arenas, load_bots, find_arena, find_bot }
    botfiles ++> opponents { BotFiles, load_bot_character }
    enemies ++> opponents { enemy_rule }
    gibs ++> [
        deaths { gib_rule, link_gibs },
        opponents { gib_rule, link_gibs },
    ]
    items ++> [
        hud_art { Q2_PICKUPS, Q3_PICKUPS },
        opponents { monster_drop, item_spin, item_light_flags },
        passion.essence { populate_pickups },
        passion.generate { populate_pickups },
        q2_layouts { Q2_PICKUPS },
    ]
    opponents ++> [
        passion.essence { populate_opponents },
        passion.generate { populate_opponents },
    ]
    passion.essence ++> levels { essence_path }
    passion.generate ++> levels { generate, Forge }
    passion.random ++> [
        procgen.art2d { hash_label, mix32 },
        procgen.characters { hash_label, mix32 },
        procgen.field { mix32 },
        procgen.film { hash_label, mix32 },
        procgen.graph { mix32 },
        procgen.models { hash_label, mix32 },
        procgen.music { hash_label, mix32 },
        procgen.skies { hash_label, mix32 },
        procgen.sounds { hash_label, mix32 },
        procgen.sprites { hash_label },
        procgen.synth { mix32 },
        procgen.textures { hash_label, mix32 },
        procgen.voices { hash_label, mix32 },
    ]
    passion.sky ++> levels { raise_sky }
    weapons ++> [
        items { weapon_rules, PASSION_AMMO_CAPS },
        viewweapons { weapon_rules },
    ]
}

graph import games.passion {
    assemble ++> generate { Assembly, assemble_prefabs }
    blueprint ++> derive {
        Blueprint,
        Cut,
        Thing,
        read_blueprint,
        blueprint_regions,
        bp_thing_cells,
        BP_WATER,
        BP_SLIME,
        BP_LAVA,
    }
    brushwork ++> generate { map_item_steps }
    cast ++> [
        assemble { Casting },
        derive { BUTTON_MATERIAL, origin_text },
        generate { Casting, cast_level },
        prefab { Casting, origin_text, TELEPORT_MATERIAL, BUTTON_MATERIAL },
        prefabs.e2m7 { BUTTON_MATERIAL },
        prefabs.e3m1 { origin_text },
        prefabs.minefact { origin_text },
        prefabs.q3vista_parts { origin_text },
        prefabs.warejail_parts { origin_text },
    ]
    derive ++> assemble { Piece, Derived, derived_library }
    dress ++> [
        assemble { Dressing, dress, dark_floor_lamps },
        brushwork { Dressing, Lamp3, box_brush },
        cast { plain_box },
        prefab { plain_box },
        sculpt { Dressing, Lamp3, dress_steps, box_brush, lamp_strength },
    ]
    embed ++> generate { reembed, splice }
    essence ++> [
        blueprint { named_essence },
        generate { pick_essence, named_essence, kept_donor },
    ]
    generate ++> run { Forge, run_of, next_level, traced_essence, level_engine, VERSION }
    kits ++> [
        brushwork { Kit, kit_of, kit_surfaces, kit_water },
        cast { kit_of },
        derive { KITS, kit_of },
        dress { Kit, kit_of },
        generate { kit_of },
        prefab { kit_of },
        prefabs.base1 { level_district, kit_of },
        prefabs.base2 { level_district, kit_of },
        prefabs.base3 { level_district, kit_of },
        prefabs.biggun { level_district },
        prefabs.boss1 { level_district },
        prefabs.boss2 { level_district },
        prefabs.bunk1 { level_district, kit_of },
        prefabs.city1 { level_district },
        prefabs.city2 { level_district },
        prefabs.city3 { level_district },
        prefabs.command { level_district },
        prefabs.common { kit_of },
        prefabs.cool1 { level_district },
        prefabs.e1m1 { kit_of },
        prefabs.e1m2 { level_district },
        prefabs.e1m3 { level_district },
        prefabs.e1m4 { level_district },
        prefabs.e1m5 { level_district, kit_of },
        prefabs.e1m6 { level_district, kit_of },
        prefabs.e1m7 { level_district },
        prefabs.e1m8 { level_district, kit_of },
        prefabs.e2m1 { level_district },
        prefabs.e2m2 { level_district, kit_of },
        prefabs.e2m3 { level_district, kit_of },
        prefabs.e2m4 { level_district, kit_of },
        prefabs.e2m5 { level_district },
        prefabs.e2m6 { level_district },
        prefabs.e2m7 { level_district },
        prefabs.e3m1 { level_district, kit_of },
        prefabs.e3m2 { level_district, kit_of },
        prefabs.e3m3 { level_district, kit_of },
        prefabs.e3m4 { level_district },
        prefabs.e3m5 { level_district },
        prefabs.e3m6 { level_district },
        prefabs.e3m7 { level_district, kit_of },
        prefabs.e4m1 { level_district },
        prefabs.e4m2 { level_district, kit_of },
        prefabs.e4m3 { level_district, kit_of },
        prefabs.e4m4 { level_district },
        prefabs.e4m5 { level_district },
        prefabs.e4m6 { level_district, kit_of },
        prefabs.e4m7 { level_district, kit_of },
        prefabs.e4m8 { level_district, kit_of },
        prefabs.end { level_district },
        prefabs.fact1 { level_district },
        prefabs.fact2 { level_district },
        prefabs.fact3 { level_district },
        prefabs.hangar1 { level_district, kit_of },
        prefabs.hangar2 { level_district },
        prefabs.jail1 { level_district },
        prefabs.jail2 { level_district },
        prefabs.jail3 { level_district },
        prefabs.jail4 { level_district },
        prefabs.jail5 { level_district },
        prefabs.lab { level_district },
        prefabs.mine1 { level_district, kit_of },
        prefabs.mine2 { level_district },
        prefabs.mine3 { level_district, kit_of },
        prefabs.mine4 { level_district },
        prefabs.minefact { kit_of },
        prefabs.mintro { level_district, kit_of },
        prefabs.plant_parts { kit_of },
        prefabs.power1 { level_district },
        prefabs.power2 { level_district },
        prefabs.q3arena { level_district },
        prefabs.q3dm0 { level_district },
        prefabs.q3dm1 { level_district },
        prefabs.q3dm10 { level_district },
        prefabs.q3dm11 { level_district },
        prefabs.q3dm12 { level_district },
        prefabs.q3dm13 { level_district },
        prefabs.q3dm14 { level_district },
        prefabs.q3dm15 { level_district },
        prefabs.q3dm16 { level_district },
        prefabs.q3dm17 { level_district },
        prefabs.q3dm18 { level_district },
        prefabs.q3dm19 { level_district },
        prefabs.q3dm2 { level_district },
        prefabs.q3dm3 { level_district },
        prefabs.q3dm4 { level_district },
        prefabs.q3dm5 { level_district },
        prefabs.q3dm6 { level_district },
        prefabs.q3dm7 { level_district },
        prefabs.q3dm8 { level_district },
        prefabs.q3dm9 { level_district },
        prefabs.q3late_parts { kit_of },
        prefabs.q3low_parts { kit_of },
        prefabs.q3tiers { kit_of },
        prefabs.q3tourney1 { level_district },
        prefabs.q3tourney2 { level_district },
        prefabs.q3tourney3 { level_district },
        prefabs.q3tourney4 { level_district },
        prefabs.q3tourney5 { level_district },
        prefabs.q3tourney6 { level_district, kit_of },
        prefabs.security { level_district },
        prefabs.space { level_district },
        prefabs.strike { level_district },
        prefabs.train { level_district, kit_of },
        prefabs.ware1 { level_district },
        prefabs.ware2 { level_district },
        prefabs.warejail_parts { kit_of },
        prefabs.waste1 { level_district },
        prefabs.waste2 { level_district },
        prefabs.waste3 { level_district },
        sculpt { KITS, Kit, kit_of, kit_water },
    ]
    level_kits ++> kits { LEVEL_KITS }
    massing ++> [
        assemble { Massing },
        blueprint { CELL, LIFT },
        brushwork { Massing, CellBox, CELL, LIFT, shell_steps },
        cast { CELL, LIFT },
        derive { CELL, LIFT },
        dress { Massing, CELL, LIFT },
        generate { Massing },
        prefab { Massing, CELL, LIFT },
        sculpt { Massing, CELL, LIFT },
    ]
    measures ++> prefab { original_measures }
    originals ++> [
        essence { all_originals },
        generate { all_originals },
    ]
    prefab ++> [
        assemble {
            Prefab,
            Next,
            Lay,
            Raise,
            Pace,
            Raising,
            prefab_box,
            passage_box,
            prefab_direction,
            prefab_point,
            port_middle,
            loop_boxes,
            PREFAB_MARGIN,
            VAULT_ROOM,
        },
        derive { Prefab, Port, Lay, Raise, Raising },
        prefabs.base1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.base2 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.base3 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.biggun { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.boss1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.boss2 { Prefab, Port, Lay, Raise, Fires },
        prefabs.bunk1 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.city1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.city2 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.city3 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.command { Prefab, Port, Lay, Raise, Fires },
        prefabs.common { Raising, Port },
        prefabs.cool1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e1m1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e1m1_parts { Raising, Cue, Fires, Port },
        prefabs.e1m2 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e1m2_parts { Raising, Cue, Fires },
        prefabs.e1m3 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.e1m4 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e1m5 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e1m6 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e1m7 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e1m8 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e2m1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e2m2 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e2m3 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e2m4 { Prefab, Port, Lay, Raise, Raising, Cue, Fires, RockWant },
        prefabs.e2m5 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e2m6 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e2m7 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e3_parts { Raising },
        prefabs.e3m1 { Prefab, Port, Lay, Raise, Raising, Fires, RockWant },
        prefabs.e3m2 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e3m3 { Prefab, Port, Lay, Raise, Raising, Cue, Fires, RockWant },
        prefabs.e3m4 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e3m5 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e3m6 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e3m7 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e4m1 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e4m2 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.e4m3 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e4m4 { Prefab, Port, Lay, Raise, Fires },
        prefabs.e4m5 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e4m6 { Prefab, Port, Lay, Raise, Raising, Cue, Fires, Next },
        prefabs.e4m7 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.e4m8 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.end { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.fact1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.fact2 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.fact3 { Prefab, Port, Lay, Raise, Fires },
        prefabs.hangar1 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.hangar2 { Prefab, Port, Lay, Raise, Fires },
        prefabs.jail1 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.jail2 { Prefab, Port, Lay, Raise, Fires },
        prefabs.jail3 { Prefab, Port, Lay, Raise, Fires },
        prefabs.jail4 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.jail5 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.lab { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.library { Prefab },
        prefabs.mine1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.mine2 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.mine3 { Prefab, Port, Lay, Raise, Fires },
        prefabs.mine4 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.minefact { Raising, Cue, Fires, Port },
        prefabs.mintro { Prefab, Port, Lay, Raise, Fires },
        prefabs.plant_parts { Prefab, Port, Raising, Cue, Fires },
        prefabs.power1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.power2 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q2_flood { Raising },
        prefabs.q2_works { Prefab, Port, Raising, Cue, Fires },
        prefabs.q2d_parts { Prefab, Port, Raising },
        prefabs.q2floors_parts { Raising },
        prefabs.q2walls_parts { Raising, Port },
        prefabs.q3arena { Prefab, Port, Lay, Raise },
        prefabs.q3dm0 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3dm1 { Prefab, Port, Lay, Raise },
        prefabs.q3dm10 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q3dm11 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.q3dm12 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q3dm13 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q3dm14 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q3dm15 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.q3dm16 { Prefab, Port, Lay, Raise, Cue, Fires },
        prefabs.q3dm17 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3dm18 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3dm19 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.q3dm2 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3dm3 { Prefab, Port, Lay, Raise },
        prefabs.q3dm4 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3dm5 { Prefab, Port, Lay, Raise },
        prefabs.q3dm6 { Prefab, Port, Lay, Raise },
        prefabs.q3dm7 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.q3dm8 { Prefab, Port, Lay, Raise },
        prefabs.q3dm9 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3late_parts { Raising, Cue, Fires },
        prefabs.q3low_parts { Raising, Cue, Fires },
        prefabs.q3open_parts { Raising },
        prefabs.q3tiers { Raising, Cue, Fires },
        prefabs.q3tourney1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.q3tourney2 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.q3tourney3 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.q3tourney4 { Prefab, Port, Lay, Raise, Raising, Fires },
        prefabs.q3tourney5 { Prefab, Port, Lay, Raise },
        prefabs.q3tourney6 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.q3vista_parts { Raising, Port },
        prefabs.security { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.space { Prefab, Port, Lay, Raise, Fires },
        prefabs.strike { Prefab, Port, Lay, Raise, Fires },
        prefabs.testbed { Prefab, Port, Lay, Raise },
        prefabs.train { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.ware1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.ware2 { Prefab, Port, Lay, Raise, Raising, Cue, Fires },
        prefabs.warejail_parts { Prefab, Port, Raising, Cue, Fires },
        prefabs.waste1 { Prefab, Port, Lay, Raise, Fires },
        prefabs.waste2 { Prefab, Port, Lay, Raise, Fires },
        prefabs.waste3 { Prefab, Port, Lay, Raise, Fires },
    ]
    prefabs.library ++> assemble { library_stretches, make_stretch, FAMILIES }
    prefabs.testbed ++> assemble { TestStart, TestKey, TestEnd }
    random ++> [
        assemble { Stream, stream_for },
        cast { Stream },
        dress { Stream },
        embed { Stream },
        essence { Stream, stream_for },
        generate { stream_for, mix32, hash_label },
        prefab { Stream },
        prefabs.base1 { Stream },
        prefabs.base2 { Stream },
        prefabs.base3 { Stream },
        prefabs.bunk1 { Stream },
        prefabs.common { Stream },
        prefabs.e1m1 { Stream },
        prefabs.e1m2 { Stream },
        prefabs.e1m2_parts { Stream },
        prefabs.e1m3 { Stream },
        prefabs.e1m5 { Stream },
        prefabs.e1m7 { Stream },
        prefabs.e1m8 { Stream },
        prefabs.e2m2 { Stream },
        prefabs.e3m7 { Stream },
        prefabs.e4m6 { Stream },
        prefabs.e4m8 { Stream },
        prefabs.fact1 { Stream },
        prefabs.jail4 { Stream },
        prefabs.jail5 { Stream },
        prefabs.mintro { Stream },
        prefabs.q2_works { Stream },
        prefabs.q2walls_parts { Stream },
        prefabs.q3arena { Stream },
        prefabs.q3dm10 { Stream },
        prefabs.q3dm13 { Stream },
        prefabs.q3dm5 { Stream },
        prefabs.roster { Stream },
        prefabs.security { Stream },
        prefabs.warejail_parts { Stream },
        sculpt { Stream },
        transform { Stream },
    ]
    sculpt ++> [
        cast { Sculpting, Ground, box_cells, lift_levels, sculpture_grounds },
        generate { Sculpting, sculpt_steps },
        verify { Sculpting },
    ]
    space ++> [
        assemble { Space },
        brushwork { Space },
        derive { Space },
        dress { Space },
        prefab { Space },
        prefabs.city2 { Space },
        prefabs.common { Space },
        prefabs.e1m1_parts { Space },
        prefabs.e1m2_parts { Space },
        prefabs.e1m3 { Space },
        prefabs.e1m6 { Space },
        prefabs.e1m8 { Space },
        prefabs.e2m4 { Space },
        prefabs.e3_parts { Space },
        prefabs.e3m5 { Space },
        prefabs.e4m3 { Space },
        prefabs.minefact { Space },
        prefabs.plant_parts { Space },
        prefabs.q2_flood { Space },
        prefabs.q2_works { Space },
        prefabs.q2d_parts { Space },
        prefabs.q2floors_parts { Space },
        prefabs.q2walls_parts { Space },
        prefabs.q3dm19 { Space },
        prefabs.q3late_parts { Space },
        prefabs.q3low_parts { Space },
        prefabs.q3open_parts { Space },
        prefabs.q3tiers { Space },
        prefabs.q3tourney4 { Space },
        prefabs.train { Space },
        prefabs.warejail_parts { Space },
        sculpt { Space },
    ]
    transform ++> [
        embed { copy_graph, turned, turned_yaw },
        generate { transform_essence },
    ]
    verify ++> generate { lost_moves }
}

graph import games.passion.prefabs {
    base1 ++> library { BASE1_STRETCHES, make_base1 }
    base2 ++> [
        base3 { spark_timer, blast_chain, spawn_in, panel_stash },
        bunk1 { spark_timer, blast_chain, spawn_in, panel_stash, guard_closet },
        library { BASE2_STRETCHES, make_base2 },
        train { spark_timer, blast_chain, spawn_in, panel_stash },
    ]
    base3 ++> library { BASE3_STRETCHES, make_base3 }
    biggun ++> library { BIGGUN_STRETCHES, make_biggun }
    boss1 ++> library { BOSS1_STRETCHES, make_boss1 }
    boss2 ++> library { BOSS2_STRETCHES, make_boss2 }
    bunk1 ++> [
        fact1 { crates },
        library { BUNK1_STRETCHES, make_bunk1 },
    ]
    city1 ++> library { CITY1_STRETCHES, make_city1 }
    city2 ++> [
        boss1 { random_sparks },
        boss2 { random_sparks },
        city3 { laser_fence, random_sparks },
        library { CITY2_STRETCHES, make_city2 },
    ]
    city3 ++> library { CITY3_STRETCHES, make_city3 }
    command ++> library { COMMAND_STRETCHES, make_command }
    common ++> [
        base1 { stair, key_item, lift },
        base2 { stair, pillars, key_ambush },
        base3 { stair, pillars, key_ambush },
        biggun { stair, key_ambush },
        boss1 { stair, pillars, gate_into, lift },
        boss2 { stair, gate_into, lift, spiral, ring_landing, pillars },
        bunk1 { stair, key_ambush, gate_into },
        city1 { stair, gate_into, lift },
        city2 { stair, gate_into },
        city3 { stair, gate_into, lift },
        command { stair, gate_into, lift },
        cool1 { stair, key_ambush, spiral, ring_path, ring_landing },
        e1m1 { stair, key_ambush, lift, apart },
        e1m2 { stair, lift, apart },
        e1m2_parts { key_item, apart },
        e1m3 { stair, pillars, apart, niches, spiral, ring_path, lift },
        e1m4 { stair, boulders, stalactites, lift },
        e1m5 { stair, lift },
        e1m6 { stair, pillars, lift },
        e1m7 { stalactites, lift, spiral, ring_landing, ring_path },
        e1m8 { lift },
        e2m1 { stair, pillars, lift },
        e2m2 { stair, pillars, key_ambush, ring_path, spiral, lift },
        e2m3 { stair, pillars, lift },
        e2m4 { stair, key_item, lift },
        e2m5 { stair, pillars, spiral, ring_landing, lift },
        e2m6 { stair, spiral, ring_path, ring_landing, lift },
        e2m7 { stair, stalactites, lift, ring_path },
        e3m1 { stair, lift },
        e3m2 { stair, pillars, lift },
        e3m3 { stair, pillars, lift },
        e3m4 { pillars, lift, ring_path },
        e3m5 { stair, lift, key_item },
        e3m6 { stair, pillars, key_ambush, lift },
        e3m7 { stair, pillars, lift, key_item, apart },
        e4m1 { stair, lift, key_item },
        e4m2 { stair, key_ambush, spiral, ring_landing, lift },
        e4m3 { stair, lift, key_item },
        e4m4 { stair, pillars, lift, key_item },
        e4m5 { stair, pillars, key_ambush, lift },
        e4m6 { stair, key_item, ring_path, spiral },
        e4m7 { stair, key_ambush },
        e4m8 { stair, pillars, key_ambush, key_item, spiral, ring_landing },
        end { stair, key_ambush, spiral, ring_path, ring_landing },
        fact1 { stair, key_ambush, gate_into, lift },
        fact2 { stair, key_ambush, gate_into, lift },
        fact3 { stair, key_ambush, gate_into, lift },
        hangar1 { stair, key_ambush },
        hangar2 { stair, key_ambush, gate_into, lift, spiral, ring_path },
        jail1 { stair, apart },
        jail2 { stair },
        jail3 { stair, spiral, ring_landing },
        jail4 { stair, spiral, ring_path, ring_landing },
        jail5 { stair, spiral, apart },
        lab { stair, gate_into, lift },
        mine1 { stair, stalactites, key_ambush, gate_into, lift },
        mine2 { stair, key_ambush, gate_into, lift },
        mine3 { stair, key_ambush, gate_into, lift },
        mine4 { stair, stalactites, key_ambush, gate_into, lift },
        mintro { stair, boulders, key_ambush, gate_into, lift, spiral, ring_path },
        power1 { stair, key_ambush },
        power2 { stair, key_ambush },
        q2_works { key_item },
        q2walls_parts { apart },
        q3arena { stair, pillars, key_ambush, gate_into },
        q3dm0 { stair, key_ambush, gate_into, lift },
        q3dm1 { stair, key_ambush, gate_into, lift },
        q3dm10 { stair, pillars, gate_into, lift, spiral, ring_landing, ring_path },
        q3dm11 { stair, gate_into, lift },
        q3dm12 { stair, gate_into, lift },
        q3dm13 { stair, gate_into, lift },
        q3dm14 { stair, gate_into, lift },
        q3dm15 { stair, gate_into, lift },
        q3dm16 { gate_into },
        q3dm17 { stair, key_ambush, lift },
        q3dm18 { stair, key_ambush, lift },
        q3dm19 { stair, key_ambush, spiral, ring_path },
        q3dm2 { stair, pillars, key_item, gate_into, lift },
        q3dm3 { stair, key_ambush, gate_into, lift },
        q3dm4 { stair, key_ambush, gate_into, lift },
        q3dm5 { stair, key_ambush, gate_into },
        q3dm6 { stair, gate_into, spiral, ring_landing, ring_path },
        q3dm7 { stair, key_ambush, gate_into, lift, spiral, ring_landing, ring_path },
        q3dm8 { stair, key_ambush, gate_into, lift, spiral, ring_landing },
        q3dm9 { stair, gate_into, lift },
        q3tiers { key_item },
        q3tourney1 { stair, key_ambush, lift },
        q3tourney2 { stair, key_ambush },
        q3tourney3 { stair, key_ambush },
        q3tourney4 { stair, key_ambush, lift },
        q3tourney5 { stair, key_ambush },
        q3tourney6 { stair, key_ambush },
        security { stair, lift },
        space { stair, gate_into, lift, spiral },
        strike { stair, gate_into, lift, boulders },
        train { stair, key_ambush, lift },
        ware1 { stair, lift },
        ware2 { stair, lift },
        warejail_parts { key_item },
        waste1 { stair, key_ambush },
        waste2 { stair, key_ambush },
        waste3 { stair, key_ambush },
    ]
    cool1 ++> library { COOL1_STRETCHES, make_cool1 }
    e1m1 ++> library { E1M1_STRETCHES, make_e1m1 }
    e1m1_parts ++> [
        base1 { deck, stash },
        e1m1 { deck, stash, bars },
        e1m3 { deck, stash, bars },
        e2m2 { deck, stash, bars },
        q3dm6 { deck, bars },
    ]
    e1m2 ++> [
        e1m6 { port_gate },
        e1m7 { port_gate },
        e1m8 { port_gate },
        e2m1 { port_gate },
        e2m3 { port_gate },
        library { E1M2_STRETCHES, make_e1m2 },
    ]
    e1m2_parts ++> [
        e1m1 { keep_box },
        e1m2 { slab, keep_box, arcade, stash, closets, spike_wall, key_cue, sump },
        e1m4 { slab, keep_box, keep_ring, arcade, closets, key_cue, ramp, flood, low_rocks, sump },
        e1m5 {
            slab,
            keep_box,
            keep_ring,
            arcade,
            stash,
            closets,
            spike_wall,
            key_cue,
            flood,
            sump,
            low_rocks,
        },
        e1m6 { slab, keep_box, arcade, stash, closets, spike_wall, key_cue },
        e1m7 { slab, keep_box, keep_ring, arcade, closets, key_cue, ramp, low_rocks },
        e1m8 { slab, keep_box, arcade, closets, key_cue },
        e2m1 { slab, keep_box, arcade, closets, key_cue, flood, sump },
        e2m2 { keep_box },
        e2m3 { slab, keep_box, arcade, stash, closets, key_cue, flood, sump },
        e2m7 { low_rocks },
    ]
    e1m3 ++> library { E1M3_STRETCHES, make_e1m3 }
    e1m4 ++> library { E1M4_STRETCHES, make_e1m4 }
    e1m5 ++> [
        e1m2 { crenels },
        library { E1M5_STRETCHES, make_e1m5 },
    ]
    e1m6 ++> library { E1M6_STRETCHES, make_e1m6 }
    e1m7 ++> library { E1M7_STRETCHES, make_e1m7 }
    e1m8 ++> library { E1M8_STRETCHES, make_e1m8 }
    e2m1 ++> library { E2M1_STRETCHES, make_e2m1 }
    e2m2 ++> [
        library { E2M2_STRETCHES, make_e2m2 },
        q3dm6 { foot_clear },
    ]
    e2m3 ++> library { E2M3_STRETCHES, make_e2m3 }
    e2m4 ++> [
        e2m5 { e2m4_bars, e2m4_key, e2m4_moat, e2m4_stash },
        e2m6 { e2m4_bars, e2m4_key, e2m4_moat, e2m4_stash },
        e2m7 { e2m4_bars, e2m4_key, e2m4_moat, e2m4_stash },
        e3m1 { e2m4_bars, e2m4_key, e2m4_stash, e2m4_wall_opens },
        e3m2 { e2m4_bars, e2m4_key, e2m4_closets, e2m4_stash },
        e3m3 { e2m4_bars, e2m4_key, e2m4_stash, e2m4_closets },
        e3m4 { e2m4_bars, e2m4_key, e2m4_moat, e2m4_stash, e2m4_closets },
        library { E2M4_STRETCHES, make_e2m4 },
    ]
    e2m5 ++> library { E2M5_STRETCHES, make_e2m5 }
    e2m6 ++> library { E2M6_STRETCHES, make_e2m6 }
    e2m7 ++> [
        e3m2 { e2m7_plate },
        e3m3 { e2m7_plate },
        library { E2M7_STRETCHES, make_e2m7 },
    ]
    e3_parts ++> [
        e3m1 { flooded_way },
        e3m3 { ridged_bed },
        e3m6 { cross_wall, sunken },
        e3m7 { long_wall, sunken, ridged_bed },
    ]
    e3m1 ++> library { E3M1_STRETCHES, make_e3m1 }
    e3m2 ++> library { E3M2_STRETCHES, make_e3m2 }
    e3m3 ++> library { E3M3_STRETCHES, make_e3m3 }
    e3m4 ++> library { E3M4_STRETCHES, make_e3m4 }
    e3m5 ++> [
        e3m6 { keep_run, sealed_way, bursting },
        e3m7 { keep_run, sealed_way, bursting },
        e4m1 { keep_run, bursting },
        e4m2 { keep_run, sealed_way },
        e4m3 { keep_run, sealed_way, bursting },
        e4m4 { keep_run, bursting },
        e4m5 { keep_run, sealed_way, bursting },
        library { E3M5_STRETCHES, make_e3m5 },
    ]
    e3m6 ++> [
        e3m7 { rounds },
        e4m1 { rounds },
        e4m2 { rounds },
        e4m3 { rounds },
        e4m4 { rounds },
        e4m5 { rounds },
        library { E3M6_STRETCHES, make_e3m6 },
    ]
    e3m7 ++> [
        e4m2 { relayed, held_lift },
        e4m3 { relayed },
        e4m4 { relayed },
        e4m5 { relayed },
        library { E3M7_STRETCHES, make_e3m7 },
    ]
    e4m1 ++> library { E4M1_STRETCHES, make_e4m1 }
    e4m2 ++> library { E4M2_STRETCHES, make_e4m2 }
    e4m3 ++> library { E4M3_STRETCHES, make_e4m3 }
    e4m4 ++> library { E4M4_STRETCHES, make_e4m4 }
    e4m5 ++> library { E4M5_STRETCHES, make_e4m5 }
    e4m6 ++> [
        base2 { flood, onward_ports, port_door, pool_steps, told },
        base3 { flood, onward_ports, port_door, pool_steps, told },
        bunk1 { flood, onward_ports, port_door, told },
        e4m3 { flood },
        e4m7 { flood, onward_ports, port_door, fired_secret_door, pool_steps },
        e4m8 { flood, onward_ports, port_door },
        end { flood, pool_steps },
        jail4 { flood },
        library { E4M6_STRETCHES, make_e4m6 },
        train { flood, onward_ports, port_door },
    ]
    e4m7 ++> [
        e4m8 { counted_foe },
        end { counted_foe },
        library { E4M7_STRETCHES, make_e4m7 },
    ]
    e4m8 ++> library { E4M8_STRETCHES, make_e4m8 }
    end ++> library { END_STRETCHES, make_end }
    fact1 ++> library { FACT1_STRETCHES, make_fact1 }
    fact2 ++> library { FACT2_STRETCHES, make_fact2 }
    fact3 ++> library { FACT3_STRETCHES, make_fact3 }
    hangar1 ++> library { HANGAR1_STRETCHES, make_hangar1 }
    hangar2 ++> library { HANGAR2_STRETCHES, make_hangar2 }
    jail1 ++> library { JAIL1_STRETCHES, make_jail1 }
    jail2 ++> library { JAIL2_STRETCHES, make_jail2 }
    jail3 ++> library { JAIL3_STRETCHES, make_jail3 }
    jail4 ++> library { JAIL4_STRETCHES, make_jail4 }
    jail5 ++> library { JAIL5_STRETCHES, make_jail5 }
    lab ++> library { LAB_STRETCHES, make_lab }
    mine1 ++> library { MINE1_STRETCHES, make_mine1 }
    mine2 ++> library { MINE2_STRETCHES, make_mine2 }
    mine3 ++> library { MINE3_STRETCHES, make_mine3 }
    mine4 ++> library { MINE4_STRETCHES, make_mine4 }
    minefact ++> [
        fact1 { slab, burning, sparking, stash, port_door, crusher },
        fact2 { slab, hurt, burning, sparking, stash, port_door, crusher },
        fact3 { slab, burning, sparking, stash, port_door, crusher },
        mine1 { slab, burning, sparking, stash, timer_off, port_door, sealed },
        mine2 { slab, burning, sparking, stash, charges, port_door },
        mine3 { slab, burning, sparking, stash, charges, port_door, sealed, press, cart },
        mine4 { slab, hurt, burning, sparking, stash, charges, cart, crusher, quake },
        mintro { slab, burning, sparking, stash, charges },
    ]
    mintro ++> library { MINTRO_STRETCHES, make_mintro }
    plant_parts ++> [
        biggun {
            key_doors,
            open_ways,
            charges,
            sparking,
            shelling,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
            port_door,
            laser,
            quake,
        },
        cool1 {
            key_doors,
            open_ways,
            charges,
            sparking,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
            port_door,
            hurting,
            quake,
        },
        hangar1 {
            key_doors,
            open_ways,
            charges,
            sparking,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
            laser,
            quake,
            port_door,
            hurting,
        },
        power1 {
            key_doors,
            open_ways,
            charges,
            sparking,
            shelling,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
        },
        power2 {
            key_doors,
            open_ways,
            charges,
            sparking,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
            port_door,
            hurting,
            laser,
            quake,
        },
        waste1 {
            key_doors,
            open_ways,
            charges,
            sparking,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
        },
        waste2 { key_doors, open_ways, charges, sparking, stash, squad, keep_box, plat, port_door },
        waste3 {
            key_doors,
            open_ways,
            charges,
            sparking,
            stash,
            crate_pile,
            squad,
            keep_box,
            plat,
            hurting,
        },
    ]
    power1 ++> library { POWER1_STRETCHES, make_power1 }
    power2 ++> library { POWER2_STRETCHES, make_power2 }
    q2_flood ++> [
        command { shelving },
        hangar1 { office },
        hangar2 { shelving },
        train { office },
    ]
    q2_works ++> [
        boss1 {
            deck,
            keep_box,
            blast_chain,
            stash,
            hidden_closet,
            squad,
            rounds,
            beamed,
            key_taken,
            closets,
            pad_to,
            laser_burst,
            barrels,
        },
        boss2 {
            deck,
            keep_box,
            blast_chain,
            stash,
            squad,
            rounds,
            beamed,
            held_door,
            key_taken,
            closets,
            hurting,
            barrels,
        },
        city1 {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            hidden_closet,
            squad,
            rounds,
            beamed,
            held_door,
            key_taken,
            closets,
            pad_to,
            splashing,
            barrels,
        },
        city2 {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            hidden_closet,
            squad,
            rounds,
            beamed,
            held_door,
            key_taken,
            closets,
            barrels,
        },
        city3 {
            deck,
            keep_box,
            blast_chain,
            stash,
            hidden_closet,
            squad,
            rounds,
            beamed,
            key_taken,
            closets,
            barrels,
            pad_to,
            hurting,
        },
        command {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            squad,
            rounds,
            beamed,
            held_door,
            key_taken,
            closets,
            barrels,
            hurting,
        },
        hangar2 {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            hidden_closet,
            squad,
            held_door,
            rounds,
            beamed,
        },
        lab {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            squad,
            rounds,
            beamed,
            shatter_row,
            laser_burst,
            key_taken,
            closets,
            held_door,
        },
        space {
            deck,
            keep_box,
            sparking,
            blast_chain,
            squad,
            rounds,
            beamed,
            held_door,
            key_taken,
            closets,
            pad_to,
            hurting,
        },
        strike {
            deck,
            keep_box,
            sparking,
            blast_chain,
            stash,
            squad,
            rounds,
            beamed,
            key_taken,
            closets,
            splashing,
            barrels,
        },
    ]
    q2d_parts ++> [
        boss1 { wall_x, step_ways },
        city1 { wall_x, step_ways, chamber },
        city2 { wall_x, wall_y, step_ways, chamber },
        city3 { wall_x, wall_y, step_ways },
        cool1 { wall_x, step_ways },
        waste3 { wall_x, wall_y, step_ways },
    ]
    q2floors_parts ++> [
        biggun { sunken },
        fact1 { sunken },
        fact2 { sunken },
        fact3 { sunken },
        mine3 { sunken },
        mine4 { sunken, stepped_bed },
        power2 { sunken },
    ]
    q2walls_parts ++> [
        base1 { partition, spaced_boulders },
        bunk1 { partition, side_rooms },
        jail1 { spaced_boulders },
        jail2 { partition },
        jail3 { partition, gate_yard },
        jail5 { partition, gate_yard, spaced_boulders },
        ware2 { gate_yard },
    ]
    q3arena ++> [
        q3dm0 { Q3_HEALTH, Q3_ARMOR },
        q3dm1 { Q3_HEALTH, Q3_ARMOR },
        q3dm10 { arena_foe, Q3_HEALTH, Q3_ARMOR },
        q3dm11 { Q3_HEALTH, Q3_ARMOR },
        q3dm12 { Q3_HEALTH, Q3_ARMOR },
        q3dm13 { arena_foe, Q3_HEALTH, Q3_ARMOR },
        q3dm14 { Q3_HEALTH, Q3_ARMOR },
        q3dm15 { Q3_HEALTH, Q3_ARMOR },
        q3dm16 { Q3_HEALTH, Q3_ARMOR },
        q3dm17 { Q3_HEALTH, Q3_ARMOR },
        q3dm18 { Q3_HEALTH, Q3_ARMOR },
        q3dm19 { Q3_HEALTH, Q3_ARMOR },
        q3dm2 { Q3_HEALTH, Q3_ARMOR },
        q3dm3 { Q3_HEALTH, Q3_ARMOR },
        q3dm4 { Q3_HEALTH, Q3_ARMOR },
        q3dm5 { Q3_HEALTH, Q3_ARMOR },
        q3dm6 { arena_foe, Q3_HEALTH, Q3_ARMOR },
        q3dm7 { Q3_HEALTH, Q3_ARMOR },
        q3dm8 { Q3_HEALTH, Q3_ARMOR },
        q3dm9 { Q3_HEALTH, Q3_ARMOR },
        q3tourney1 { Q3_HEALTH, Q3_ARMOR },
        q3tourney2 { Q3_HEALTH, Q3_ARMOR },
        q3tourney3 { Q3_HEALTH },
        q3tourney4 { Q3_HEALTH, Q3_ARMOR },
        q3tourney5 { Q3_HEALTH, Q3_ARMOR },
        q3tourney6 { Q3_HEALTH, Q3_ARMOR },
    ]
    q3dm0 ++> library { Q3DM0_STRETCHES, make_q3dm0 }
    q3dm1 ++> library { Q3DM1_STRETCHES, make_q3dm1 }
    q3dm10 ++> library { Q3DM10_STRETCHES, make_q3dm10 }
    q3dm11 ++> library { Q3DM11_STRETCHES, make_q3dm11 }
    q3dm12 ++> library { Q3DM12_STRETCHES, make_q3dm12 }
    q3dm13 ++> library { Q3DM13_STRETCHES, make_q3dm13 }
    q3dm14 ++> library { Q3DM14_STRETCHES, make_q3dm14 }
    q3dm15 ++> library { Q3DM15_STRETCHES, make_q3dm15 }
    q3dm16 ++> library { Q3DM16_STRETCHES, make_q3dm16 }
    q3dm17 ++> library { Q3DM17_STRETCHES, make_q3dm17 }
    q3dm18 ++> library { Q3DM18_STRETCHES, make_q3dm18 }
    q3dm19 ++> library { Q3DM19_STRETCHES, make_q3dm19 }
    q3dm2 ++> library { Q3DM2_STRETCHES, make_q3dm2 }
    q3dm3 ++> library { Q3DM3_STRETCHES, make_q3dm3 }
    q3dm4 ++> library { Q3DM4_STRETCHES, make_q3dm4 }
    q3dm5 ++> library { Q3DM5_STRETCHES, make_q3dm5 }
    q3dm6 ++> library { Q3DM6_STRETCHES, make_q3dm6 }
    q3dm7 ++> library { Q3DM7_STRETCHES, make_q3dm7 }
    q3dm8 ++> library { Q3DM8_STRETCHES, make_q3dm8 }
    q3dm9 ++> library { Q3DM9_STRETCHES, make_q3dm9 }
    q3late_parts ++> [
        q3dm17 { deck, keep_box, void_floor, throw, wake_later },
        q3dm18 { deck, keep_box, void_floor, throw, wake_later, columns },
        q3dm19 { deck, keep_box, throw, wake_later, void_pads },
        q3open_parts { deck, keep_box, throw },
        q3tourney1 { deck, keep_box, hurt, wake_later, columns },
        q3tourney2 { deck, keep_box, hurt, throw, wake_later, flying_stair, columns },
        q3tourney3 {
            deck,
            keep_box,
            void_floor,
            void_pads,
            throw,
            wake_later,
            flying_stair,
            columns,
        },
        q3tourney4 { deck, keep_box, throw, wake_later, floor_slab, slide_door, columns },
        q3tourney5 { deck, keep_box, wake_later, flying_stair, columns, floor_slab },
        q3tourney6 { deck, keep_box, void_pads, throw, wake_later, columns },
    ]
    q3low_parts ++> [
        q3dm0 { slab, keep_box, hint, wake_later, pad, flying_stair, sliding_pair, columns },
        q3dm1 { slab, slab_except, keep_box, hint, wake_later, pad, flying_stair },
        q3dm2 { slab, keep_box, hint, wake_later, pad_to, flying_stair, sliding_pair },
        q3dm3 { slab, keep_box, keep_frame, hint, wake_later, flying_stair },
        q3dm4 { slab, keep_box, hint, wake_later, lava, lava_stones, flying_stair, pad_to },
        q3dm5 { slab, keep_box, hint, wake_later, pad_to, flying_stair, lava },
        q3dm6 { keep_box, hint, wake_later, pad_to, flying_stair },
        q3dm7 { slab, keep_box, hint, wake_later, pad_to, flying_stair },
        q3dm8 { slab, keep_box, hint, wake_later, pad_to, flying_stair, sliding_pair },
    ]
    q3open_parts ++> [
        q3dm17 { OPEN_AIR, VOID_DROP },
        q3dm18 { OPEN_AIR, VOID_DROP, chambers, chambers_across },
        q3dm19 { OPEN_AIR, VOID_DROP, foot_shelf },
        q3tourney3 { OPEN_AIR, VOID_DROP, foot_shelf },
        q3tourney6 { OPEN_AIR, VOID_DROP },
    ]
    q3tiers ++> [
        q3dm10 { keep_box, deck, key_taken, closets, wake_on },
        q3dm11 { keep_box, deck, hurt, key_taken, pit_fall, pad_to, closets, wake_on },
        q3dm12 { keep_box, deck, hurt, key_taken, pad_to, closets, wake_on, sliding_pair },
        q3dm13 { keep_box, deck, key_taken, pad_to, closets, wake_on },
        q3dm14 { keep_box, deck, hurt, key_taken, pad_to, closets, wake_on, sliding_pair },
        q3dm15 { keep_box, deck, key_taken, pit_fall, pad_to, closets, wake_on },
        q3dm16 { keep_box, deck, hurt, key_taken, pit_fall, pad_to, closets, wake_on },
        q3dm6 { key_taken, closets },
        q3dm9 { keep_box, deck, hurt, key_taken, pit_fall, pad_to },
    ]
    q3tourney1 ++> library { Q3TOURNEY1_STRETCHES, make_q3tourney1 }
    q3tourney2 ++> library { Q3TOURNEY2_STRETCHES, make_q3tourney2 }
    q3tourney3 ++> library { Q3TOURNEY3_STRETCHES, make_q3tourney3 }
    q3tourney4 ++> library { Q3TOURNEY4_STRETCHES, make_q3tourney4 }
    q3tourney5 ++> library { Q3TOURNEY5_STRETCHES, make_q3tourney5 }
    q3tourney6 ++> library { Q3TOURNEY6_STRETCHES, make_q3tourney6 }
    q3vista_parts ++> [
        q3dm11 { vista, daylight },
        q3dm12 { vista, daylight },
        q3dm13 { vista, daylight },
        q3dm14 { daylight },
        q3dm15 { vista, daylight },
        q3dm16 { vista, daylight },
        q3dm9 { vista, rising_bays, bay_floor, daylight },
    ]
    roster ++> [
        base1 { q2_foe, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        base2 { q2_foe, Q2_HEALTH, Q2_ARMOR },
        base3 { q2_foe, Q2_HEALTH, Q2_ARMOR },
        biggun { FoeMix, Q2_HEALTH, Q2_ARMOR },
        boss1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        boss2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        bunk1 { FoeMix, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        city1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        city2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        city3 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        command { FoeMix, Q2_HEALTH, Q2_ARMOR },
        cool1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        e1m2 { q1_foe, q1_palette },
        e1m3 { FoeMix },
        e1m4 { FoeMix },
        e1m5 { FoeMix, q1_foe, q1_palette },
        e1m6 { FoeMix },
        e1m7 { q1_foe, q1_palette },
        e1m8 { FoeMix },
        e2m1 { FoeMix },
        e2m2 { FoeMix },
        e2m3 { FoeMix },
        e2m4 { FoeMix },
        e2m5 { FoeMix },
        e2m6 { FoeMix },
        e2m7 { FoeMix },
        e3m1 { FoeMix },
        e3m2 { FoeMix },
        e3m3 { FoeMix },
        e3m4 { FoeMix },
        e3m5 { FoeMix },
        e3m6 { FoeMix },
        e3m7 { FoeMix },
        e4m1 { FoeMix },
        e4m2 { FoeMix },
        e4m3 { FoeMix },
        e4m4 { FoeMix },
        e4m5 { FoeMix },
        e4m6 { FoeMix },
        e4m7 { FoeMix },
        e4m8 { FoeMix },
        end { FoeMix },
        fact1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        fact2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        fact3 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        hangar1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        hangar2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        jail1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        jail2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        jail3 { FoeMix, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        jail4 { FoeMix, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        jail5 { FoeMix, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        lab { FoeMix, Q2_HEALTH, Q2_ARMOR },
        mine1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        mine2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        mine3 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        mine4 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        mintro { q1_foe, q1_palette, Q2_HEALTH, Q2_ARMOR },
        power1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        power2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        q3arena { q1_foe, q1_palette },
        q3dm0 { FoeMix },
        q3dm1 { FoeMix },
        q3dm11 { FoeMix },
        q3dm12 { FoeMix },
        q3dm14 { FoeMix },
        q3dm15 { FoeMix },
        q3dm16 { FoeMix },
        q3dm17 { FoeMix },
        q3dm18 { FoeMix },
        q3dm19 { FoeMix },
        q3dm2 { FoeMix },
        q3dm3 { FoeMix },
        q3dm4 { FoeMix },
        q3dm5 { q1_foe, q1_palette },
        q3dm6 { FoeMix },
        q3dm7 { FoeMix },
        q3dm8 { FoeMix },
        q3dm9 { FoeMix },
        q3tourney1 { FoeMix },
        q3tourney2 { FoeMix },
        q3tourney3 { FoeMix },
        q3tourney4 { FoeMix },
        q3tourney5 { FoeMix },
        q3tourney6 { FoeMix },
        security { FoeMix, Q2_HEALTH, Q2_ARMOR },
        space { FoeMix, Q2_HEALTH, Q2_ARMOR },
        strike { FoeMix, Q2_HEALTH, Q2_ARMOR },
        train { q2_foe, Q2_HEALTH, Q2_ARMOR },
        ware1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        ware2 { FoeMix, Q2_HEALTH, Q2_AMMO, Q2_ARMOR },
        waste1 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        waste2 { FoeMix, Q2_HEALTH, Q2_ARMOR },
        waste3 { FoeMix, Q2_HEALTH, Q2_ARMOR },
    ]
    security ++> library { SECURITY_STRETCHES, make_security }
    space ++> library { SPACE_STRETCHES, make_space }
    strike ++> library { STRIKE_STRETCHES, make_strike }
    train ++> library { TRAIN_STRETCHES, make_train }
    ware1 ++> library { WARE1_STRETCHES, make_ware1 }
    ware2 ++> library { WARE2_STRETCHES, make_ware2 }
    warejail_parts ++> [
        jail1 {
            shutter,
            auto_shutters,
            key_cue,
            sparking,
            guards,
            charges,
            keep_row,
            called_lift,
            closets,
            gate_pair,
            post_button,
            laser,
            laser_grid,
        },
        jail2 {
            shutter,
            auto_shutters,
            key_cue,
            sparking,
            guards,
            keep_row,
            called_lift,
            closets,
            gate_pair,
            post_button,
            laser,
            laser_grid,
            bars,
        },
        jail3 {
            shutter,
            auto_shutters,
            key_cue,
            sparking,
            guards,
            stash,
            keep_row,
            called_lift,
            closets,
            post_button,
            laser,
            drip,
        },
        jail4 {
            shutter,
            auto_shutters,
            key_cue,
            sparking,
            guards,
            keep_row,
            closets,
            gate_pair,
            post_button,
            laser,
            bars,
            drip,
        },
        jail5 {
            auto_shutters,
            key_cue,
            sparking,
            guards,
            charges,
            keep_row,
            called_lift,
            post_button,
            bars,
            drip,
            hurt,
            merlons,
        },
        security {
            shutter,
            auto_shutters,
            key_cue,
            sparking,
            guards,
            charges,
            closets,
            gate_pair,
            laser,
            laser_grid,
            drip,
            hurt,
            sweeper,
            pulse_wave,
        },
        ware1 {
            shutter,
            key_cue,
            belt_crates,
            sparking,
            guards,
            charges,
            stash,
            keep_row,
            called_lift,
            closets,
            gate_pair,
            auto_shutters,
        },
        ware2 {
            shutter,
            auto_shutters,
            key_cue,
            belt_crates,
            sparking,
            guards,
            charges,
            stash,
            keep_row,
            called_lift,
            closets,
            post_button,
            crane,
        },
    ]
    waste1 ++> library { WASTE1_STRETCHES, make_waste1 }
    waste2 ++> library { WASTE2_STRETCHES, make_waste2 }
    waste3 ++> library { WASTE3_STRETCHES, make_waste3 }
}

graph import games.procgen {
    art2d ++> bake { picture_2d, face }
    canvas ++> [
        art2d { Look, cast, laid_over, stroke, polygon, disc, box, carved },
        film { Look, cast },
        glyphs { stroke },
    ]
    characters ++> bake { character_doc, player_part_doc, animation_ranges }
    families ++> [
        sounds { Families, families_of, choose_family },
        textures { Families, families_of, choose_family },
    ]
    field ++> [
        art2d { Field, fbm, lattice },
        canvas { Field, blur, shade },
        film { fbm3 },
        glyphs { Field },
        graph {
            Field,
            flat,
            value_noise,
            fbm,
            worley,
            bricks,
            rivets,
            stripes,
            warp,
            blur,
            shade,
            creases,
            normalized,
            levels,
            combine,
            streaks,
            lattice,
        },
        image { Field },
        models { fbm, streaks, panels, rivets },
        sculpt { noise3 },
        skies { fbm3, lattice3 },
        sprites { fbm },
        textures { Field, value_noise },
    ]
    film ++> bake { film_recipe }
    glyphs ++> [
        art2d { draw_glyph, draw_text, text_mask, text_width },
        film { text_mask },
    ]
    graph ++> [
        skies { ramp_of },
        textures { Recipe, Op },
    ]
    image ++> [
        art2d { Picture, Rgb, hex_rgb, filled },
        bake { Picture, graded, glowed },
        canvas { Picture, Rgb, along },
        film { Picture, Rgb },
        graph { Picture, Rgb, ramped, masked, lit, stained, hex_rgb, filled },
        models { Picture, Rgb, hex_rgb },
        palette { Rgb, Picture, hex_rgb, channel_byte },
        skies { Picture, Rgb },
        sprites { Picture, along, hex_rgb },
        textures { Picture, Rgb, hex_rgb, along, enlarged },
        writers { Picture },
    ]
    manifest ++> bake { Manifest, AssetSlot, build_manifest, slots_of }
    models ++> [
        bake { model_doc, model_family, material_atlas, mdl_bytes, MATERIALS, release_doc },
        characters { ModelFacts, tile_of, sculpt_shaper },
        manifest { ModelFacts, read_model_facts },
    ]
    music ++> bake { make_track }
    palette ++> [
        bake { Palette, quake_palette, quake2_palette, quake_colormap },
        writers { Palette },
    ]
    sculpt ++> [
        characters { Sculpture, Prim },
        models { Sculpture, Prim, SculptMesh },
    ]
    shapes ++> [
        characters { Shaper, Frame },
        models { Shaper, Frame, Tile, grid_tile, frame_along },
    ]
    skies ++> bake { sky_side, side_of }
    sounds ++> bake { make_sound }
    sprites ++> bake { sprite_picture, spr_bytes, sp2_bytes }
    synth ++> [
        bake { made_loud },
        music { Wave, Voice, render, layered, driven, peaked, muffled },
        sounds { Wave, Voice, render, layered, echoed, driven, peaked, looped, fitted, made_loud },
        voices { Wave, peaked, echoed, fitted },
    ]
    textures ++> [
        art2d { paint_named },
        bake { paint_named, paint_role, texture_family, Paint },
        writers { Paint },
    ]
    tones ++> bake { family_tone, GLOW_TONES, SKIN_TONES }
    voices ++> bake { spoken, spoken_line }
    writers ++> bake {
        ArchiveWriter,
        miptex_bytes,
        wav_bytes,
        wal_bytes,
        pcx_bytes,
        tga_bytes,
        qpic_bytes,
        wad2_bytes,
        indexed,
    }
}

graph import scripts {
    input_events ++> [
        gameplay_smoke { event, key },
        menu_smoke { event, key, click },
        player_death_smoke { key },
    ]
    png_checks ++> [
        alias_models_smoke { check_image, different_pixels },
        flares_smoke { read_png, different_pixels },
        model_shader_smoke { read_png, different_pixels },
        patch_lod_smoke { read_png, different_pixels },
        validate_gameplay { check_image },
        validate_menu { check_image },
        validate_quake { PngImage, check_image, different_pixels, scaled_pixels },
        validate_studio { read_png },
    ]
    swim_support ++> [
        health_smoke { swim_points },
        swimming_smoke { swim_points },
        validate_swimming { swim_points },
    ]
}

graph import site {
    assets ++> web { game_files, game_file }
    host ++> web { run_game }
}

graph import tests {
    bot_ai_tests ++> bot_obstacle_tests { tester, floor_collision }
    bot_travel_tests ++> [
        arena_navigation_tests { strip_aas },
        bot_ai_tests { strip_aas },
        bot_obstacle_tests { strip_aas },
    ]
    brush_collision_tests ++> point_trace_tests { brush_map }
    door_support ++> [
        brush_object_tests { DoorFixture, pair_fixture },
        button_tests { DoorFixture, pair_fixture },
        campaign_flow_tests { DoorFixture },
        campaign_tests { DoorFixture },
        door_flag_tests { DoorFixture, pair_fixture },
        door_tests { DoorFixture, pair_fixture },
        enemy_door_tests { DoorFixture },
        enemy_stance_tests { DoorFixture },
        mover_push_tests { DoorFixture },
        mover_ramp_tests { DoorFixture },
        platform_tests { DoorFixture },
        player_death_tests { DoorFixture },
        progress_tests { DoorFixture },
        rotation_tests { DoorFixture },
        rune_tests { DoorFixture },
        secret_door_tests { DoorFixture },
        shoot_button_tests { DoorFixture },
        shoot_door_tests { DoorFixture, pair_fixture },
        signal_tests { DoorFixture },
        step_view_tests { DoorFixture },
        train_support { DoorFixture },
        trigger_support { DoorFixture },
    ]
    level_graph_support ++> level_graph_tests {
        row_graph,
        place_of,
        side_place,
        fall_to,
        add_gate,
        add_opener,
        add_thing,
    }
    navigation_jump_tests ++> arena_jump_movement_tests { jump_gap }
    train_support ++> [
        actor_body_integration_tests { train_fixture },
        idle_work_tests { train_fixture },
        train_tests { train_fixture },
    ]
    traversal_tests ++> [
        arena_navigation_tests { traversal_box },
        map_mechanics_tests { traversal_box },
    ]
    trigger_support ++> [
        campaign_flow_tests { trigger_fixture, touch },
        exit_tests { trigger_fixture },
        hazard_tests { trigger_fixture },
        map_mechanics_tests { trigger_fixture, touch },
        traversal_tests { trigger_fixture },
        trigger_tests { trigger_fixture, touch },
    ]
}
