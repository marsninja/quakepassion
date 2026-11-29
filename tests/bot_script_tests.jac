glob ITEM_FILES: dict[str, str] = {
    "inv.h": "#define INVENTORY_ARMOR 1\n#define INVENTORY_HEALTH 29\n#define INVENTORY_SCOUT 41\n",
    "fw_items.c": """
#define BR_ARMOR 30
#define MZ(value)				(value) < 0 ? 0 : (value)
#define ARMOR_SCALE(v)			balance($evalfloat(MZ(FS_ARMOR*v)), $evalfloat(MZ(FS_ARMOR*v-BR_ARMOR)), $evalfloat(MZ(FS_ARMOR*v+BR_ARMOR)))
#ifndef W_KAMIKAZE
#define W_KAMIKAZE			200
#endif
weight "item_armor_shard"
{
	switch(INVENTORY_SCOUT)
	{
		case 1:
		{
			switch(INVENTORY_ARMOR)
			{
				case 10: return ARMOR_SCALE(20);
				case 100: return ARMOR_SCALE(15);
				default: return ARMOR_SCALE(1);
			} //end switch
		} //end case
		default: return 0;
	} //end switch
} //end weight
weight "item_kamikaze"
{
	return W_KAMIKAZE;
}
""",
    "bots/sample_i.c": "#include \"inv.h\"\n"
        "#define FS_ARMOR 2\n"
        "#define W_KAMIKAZE 50\n"
        "#include \"fw_items.c\"\n",
};

test "the precompiler expands macros, evaluates $eval and follows includes" {
    assert script_includes(ITEM_FILES["bots/sample_i.c"]) == ["inv.h", "fw_items.c"];
    tokens = precompile("bots/sample_i.c", ITEM_FILES);
    texts = [token.text for token in tokens];
    at = texts.index("balance");
    assert [tokens[at + 2].number, tokens[at + 4].number, tokens[at + 6].number] == [
        40.0, 10.0, 70.0,
    ];
    last = len(texts) - 1 - texts[::-1].index("balance");
    assert tokens[last + 4].number == 0.0 and tokens[last + 6].number == 32.0;
    assert "50" in texts and "200" not in texts;
    lightning = precompile(
        "w.c",
        {
            "w.c": "#define W_LIGHTNING 80\n"
                "x $evalint(W_LIGHTNING*0.1) y $evalfloat(W_LIGHTNING*0.1)",
        },
    );
    assert lightning[1].whole == 0 and abs(lightning[3].number - 8.0) < 0.0001;
    lexed = lex_script("\"a\" \"b\" name 12 3.5");
    assert lexed[0].kind == TT_STRING and lexed[0].text == "ab";
    assert lexed[1].kind == TT_NAME
        and lexed[2].kind == TT_NUMBER
        and lexed[2].integer
        and not lexed[3].integer;
}

test "fuzzy weights take the case above the inventory and draw balanced weights" {
    config = read_weight_config(precompile("bots/sample_i.c", ITEM_FILES));
    shard = config.find("item_armor_shard");
    assert shard == 0 and config.find("item_kamikaze") == 1 and config.find("nothing") == -1;
    inventory = [0 for i in range(256)];
    assert config.weight(inventory, shard) == 40.0;
    inventory[1] = 50;
    assert config.weight(inventory, shard) == 30.0;
    inventory[1] = 150;
    assert config.weight(inventory, shard) == 2.0;
    inventory[1] = 50;
    dice = WeightDice(state=11);
    seen = [config.undecided(inventory, shard, dice) for i in range(40)];
    assert min(seen) >= 0.0 and max(seen) <= 60.0 and len(set(seen)) > 10;
    inventory[41] = 1;
    assert config.weight(inventory, shard) == 0.0;
    assert config.weight(inventory, 1) == 50.0;
    bare = read_weight_config(
        precompile("b.c", {"b.c": "weight \"x\" { switch(3) { case 5: return 7; } }"})
    );
    assert bare.switches[0][1].value == MAX_INVENTORYVALUE and bare.weight(inventory, 0) == 7.0;
}

test "item and weapon configs name what bots know" {
    items = read_item_config(
        precompile(
            "items.c",
            {
                "items.c": "iteminfo \"item_armor_shard\"\n"
                    "{\n"
                    "\tname \"Armor Shard\"\n"
                    "\tmodel \"models/powerups/armor/shard.md3\"\n"
                    "\tindex 1\n"
                    "\trespawntime 20\n"
                    "\tmins {-15,-15,-15}\n"
                    "\tmaxs {15,15,15}\n"
                    "}\n",
            },
        ),
    );
    assert len(items) == 1
        and items[0].classname == "item_armor_shard"
        and items[0].respawntime == 20.0;
    assert items[0].mins.x == -15.0 and items[0].maxs.z == 15.0;
    names = read_weapon_names(
        precompile(
            "weapons.c",
            {
                "weapons.c": "#define WEAPONINDEX_RAILGUN 7\n"
                    "projectileinfo { name \"slug\" damage 100 }\n"
                    "weaponinfo\n"
                    "{\n"
                    "\tname \"Railgun\"\n"
                    "\tnumber WEAPONINDEX_RAILGUN\n"
                    "\trecoil {0, 0, 0}\n"
                    "}\n",
            },
        ),
    );
    assert names == {7: "Railgun"};
}

glob CHAT_FILES: dict[str, str] = {
    "rnd.c": "TAUNT = {\n\t\"take that, \", 0, \"!\";\n}\nWORD = {\n\t\"~hey\";\n}\n",
    "bots/sample_t.c": """
chat "other" { type "kill_insult" { "no"; } }
chat "sample"
{
	type "kill_insult"
	{
		"Down you go, ", 0, ".";
		WORD, " ", TAUNT;
	} //end type
	type "game_enter" { "Hello ", 1; }
}
""",
};

test "chats fill their variables and random strings and say each line once a while" {
    chats = read_initial_chat(precompile("bots/sample_t.c", CHAT_FILES), "Sample");
    randoms = read_random_strings(precompile("rnd.c", CHAT_FILES));
    assert sorted(chats.keys()) == ["game_enter", "kill_insult"] and len(chats["kill_insult"]) == 2;
    dice = WeightDice(state=5);
    assert construct_chat(chats["kill_insult"][0], ["sarge"], randoms, dice)
        == "Down you go, sarge.";
    assert construct_chat(chats["kill_insult"][1], ["sarge"], randoms, dice)
        == "~hey take that, sarge!";
    first = choose_chat(chats, "kill_insult", 0.0, dice);
    second = choose_chat(chats, "kill_insult", 1.0, dice);
    assert first is not None and second is not None and first is not second;
    state = BotChatState();
    assert initial_chat(chats, randoms, state, "game_enter", ["", "keel"], 0.0, dice);
    assert enter_chat(state, "Sample") == "Sample^7: ^2Hello keel" and state.message == "";
    assert not initial_chat(chats, randoms, state, "death_rail", [], 0.0, dice);
    assert easy_client_name("Mr [ID] Big ^1Boss") == "bigboss";
}

test "a character loads its weights and chats from the bot files" {
    files = BotFiles(
        texts={
            "bots/sample_c.c": "skill 1\n"
                "{\n"
                "\tCHARACTERISTIC_NAME \"Sample\"\n"
                "\tCHARACTERISTIC_ITEMWEIGHTS \"bots/sample_i.c\"\n"
                "\tCHARACTERISTIC_WEAPONWEIGHTS \"bots/sample_w.c\"\n"
                "\tCHARACTERISTIC_CHAT_FILE \"bots/sample_t.c\"\n"
                "\tCHARACTERISTIC_CHAT_NAME \"sample\"\n"
                "\tCHARACTERISTIC_CHAT_KILL 0.4\n"
                "\tCHARACTERISTIC_WEAPONJUMPING 0.75\n"
                "}\n",
            "bots/sample_w.c": "weight \"Railgun\" { switch(10) { case 1: return 0; default: "
                "return 90; } }\n",
            "items.c": "iteminfo \"item_armor_shard\" { name \"Armor Shard\" respawntime 20 }\n"
                "iteminfo \"item_quad\" { name \"Quad\" }\n",
            "weapons.c": "weaponinfo { name \"Railgun\" number 7 }\n",
            "inv.h": ITEM_FILES["inv.h"],
            "fw_items.c": ITEM_FILES["fw_items.c"],
            "bots/sample_i.c": ITEM_FILES["bots/sample_i.c"],
            "bots/sample_t.c": CHAT_FILES["bots/sample_t.c"],
            "rnd.c": CHAT_FILES["rnd.c"],
        },
    );
    mind = character_from(files.text("bots/sample_c.c"), "", 1.0, files);
    assert mind.name == "Sample" and mind.chat_kill == 0.4 and mind.weapon_jumping == 0.75;
    assert mind.weapon_numbers == {7: 0}
        and mind.item_numbers == {"item_armor_shard": 0, "item_quad": -1};
    assert "kill_insult" in mind.chats and "TAUNT" in mind.random_strings;
}

glob REPLY_FILES: dict[str, str] = {
    "syn.h": "#define CONTEXT_NORMAL 1\n#define CONTEXT_NEARBYITEM 2\n#define CONTEXT_REPLY 16\n",
    "syn.c": """
#include "syn.h"
CONTEXT_NEARBYITEM
{
	[("Rocket Launcher", 1), ("rl", 0), ("rocket launcher", 0)]
}
CONTEXT_REPLY
{
	[("you", 0), ("i", 0)]
	[("your", 0), ("my", 0)]
}
""",
    "match.h": "#define EC \"\\x19\"\n"
        "#define MTCONTEXT_MISC 2\n"
        "#define MTCONTEXT_REPLYCHAT 128\n"
        "#define MSG_ENTERGAME 2\n"
        "#define MSG_CHATALL 200\n"
        "#define NETNAME 0\n"
        "#define MESSAGE 2\n",
    "match.c": """
#include "match.h"
MTCONTEXT_MISC
{
	NETNAME, " entered the game" = (MSG_ENTERGAME, 0);
}
MTCONTEXT_REPLYCHAT
{
	NETNAME, EC": ", MESSAGE = (MSG_CHATALL, 0);
}
""",
    "rchat.c": """
["weird", "odd"] = 5
{
	"How odd of you to say that.";
}
["bot", &name] = 7
{
	"Who are you calling a bot, ", 7, "?";
}
[("i am ", 0), !"not"] = 6
{
	"So ", 7, " is ", 0, ".";
}
""",
};

test "synonyms, match templates and reply chats load as botlib reads them" {
    synonyms = read_synonyms(precompile("syn.c", REPLY_FILES));
    assert [group.context for group in synonyms] == [2, 16, 16];
    assert synonyms[0].words == ["Rocket Launcher", "rl", "rocket launcher"]
        and synonyms[0].total == 1.0;
    templates = read_match_templates(precompile("match.c", REPLY_FILES));
    assert len(templates) == 2 and templates[1].context == 128 and templates[1].kind == 200;
    assert templates[1].pieces[0].variable == 0
        and templates[1].pieces[1].strings == [CHAT_EC + ": "];
    assert templates[1].pieces[2].variable == 2;
    replies = read_reply_chats(precompile("rchat.c", REPLY_FILES));
    assert [reply.priority for reply in replies] == [6.0, 7.0, 5.0];
    assert replies[0].keys[0].flags & RCKFL_NOT and replies[0].keys[0].text == "not";
    assert replies[0].keys[1].flags & RCKFL_VARIABLES
        and replies[0].keys[1].pieces[0].strings == ["i am "];
    assert replies[1].keys[0].flags & RCKFL_AND and replies[1].keys[0].flags & RCKFL_NAME;
    assert [key.text for key in replies[2].keys] == ["odd", "weird"];
}

test "chat lines are matched, their synonyms replaced, and answered by the reply chat that fits "
    "best" {
    synonyms = read_synonyms(precompile("syn.c", REPLY_FILES));
    templates = read_match_templates(precompile("match.c", REPLY_FILES));
    replies = read_reply_chats(precompile("rchat.c", REPLY_FILES));
    assert unify_white_spaces("  hi   there!!  ") == "hi there";
    assert string_contains_word("you are odd, pal", "ODD") == 8
        and string_contains_word("goddess", "odd") == -1;
    assert string_replace_words("get the rl now", "rl", "Rocket Launcher")
        == "get the Rocket Launcher now";
    assert replace_synonyms("the rocket launcher or the RL", synonyms, CONTEXT_NEARBYITEM)
        == "the rocket launcher or the Rocket Launcher";
    assert replace_reply_synonyms("better than my shadow", synonyms, CONTEXT_REPLY)
        == "better than your shadow";
    said = find_match(templates, "keel" + CHAT_EC + ": hello there", 128);
    assert said is not None
        and said.kind == 200
        and said.variable(0) == "keel"
        and said.variable(2) == "hello there";
    assert find_match(templates, "keel entered the game", 2) is not None;
    assert find_match(templates, "keel" + CHAT_EC + ": hello there", 2) is None;
    state = BotChatState();
    dice = WeightDice(state=9);
    answers: list[str] = [];
    for message in [
        "you are weird",
        "sample is a weird bot",
        "i am better than my shadow",
        "i am not weird",
        "nothing to see",
    ] {
        state.message = "";
        typed = reply_chat(
            replies,
            {},
            synonyms,
            state,
            message,
            "Sample",
            "male",
            "keel",
            1027,
            CONTEXT_REPLY,
            100.0,
            dice,
        );
        answers.append(state.message if typed else "");
    }
    assert answers == [
        "How odd of you to say that.",
        "Who are you calling a bot, keel?",
        "So keel is better than your shadow.",
        "How odd of you to say that.",
        "",
    ];
}

test "a chat its file does not hold is told apart from one it does" {
    tokens = precompile("bots/sample_t.c", CHAT_FILES);
    assert chat_in_file(tokens, "Sample") and chat_in_file(tokens, "sample");
    assert not chat_in_file(tokens, "player")
        and not chat_in_file(tokens, "game_enter")
        and not chat_in_file([], "Sample");
}
