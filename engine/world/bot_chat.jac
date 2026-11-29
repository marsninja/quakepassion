glob TIME_BETWEENCHATTING: float = 25.0,
     CHATMESSAGE_RECENTTIME: float = 20.0,
     MAX_MESSAGE_SIZE: int = 256,
     BOT_CHAT_TIME: float = 2.0;

obj BotChatState {
    has message: str = "",
        last_chat: float = -1000.0,
        entered: float = -1.0,
        entered_chat: bool = False,
        console: list[ConsoleMessage] = [],
        heard: int = 0;
}

glob CONTEXT_NORMAL: int = 1,
     CONTEXT_NEARBYITEM: int = 2,
     CONTEXT_REPLY: int = 16,
     CONTEXT_NAMES: int = 1024,
     MTCONTEXT_MISC: int = 2,
     MTCONTEXT_INITIALTEAMCHAT: int = 4,
     MTCONTEXT_REPLYCHAT: int = 128,
     MTCONTEXT_CTF: int = 256,
     MATCH_NETNAME: int = 0,
     MATCH_MESSAGE: int = 2,
     ST_TEAM: int = 32768,
     MAX_MATCHVARIABLES: int = 8;

glob CHAT_EC: str = chr(25);

obj ConsoleMessage {
    has speaker: str,
        line: str,
        time: float,
        mine: bool = False;
}

obj ChatMatch {
    has text: str = "",
        kind: int = 0,
        subtype: int = 0,
        offsets: list[int] = [0, 0, 0, 0, 0, 0, 0, 0],
        lengths: list[int] = [0, 0, 0, 0, 0, 0, 0, 0];
    def variable(number: int) -> str;
}

def unify_white_spaces(text: str) -> str;
def string_contains(text: str, part: str) -> int;
def string_contains_word(text: str, word: str) -> int;
def string_replace_words(text: str, synonym: str, replacement: str) -> str;
def replace_synonyms(text: str, synonyms: list[SynonymList], context: int) -> str;
def replace_weighted_synonyms(
    text: str, synonyms: list[SynonymList], context: int, dice: WeightDice
) -> str;
def replace_reply_synonyms(text: str, synonyms: list[SynonymList], context: int) -> str;
def strings_match(pieces: list[MatchPiece], found: ChatMatch) -> bool;
def find_match(templates: list[MatchTemplate], text: str, context: int) -> ChatMatch | None;
def reply_chat(
    replies: list[ReplyChat],
    randoms: dict[str, list[ChatMessage]],
    synonyms: list[SynonymList],
    state: BotChatState,
    message: str,
    name: str,
    gender: str,
    speaker: str,
    mcontext: int,
    vcontext: int,
    now: float,
    dice: WeightDice,
) -> bool;
def chat_time -> float;
def random_string(randoms: dict[str, list[ChatMessage]], name: str, dice: WeightDice) -> ChatMessage
    | None;
def construct_chat(
    message: ChatMessage,
    variables: list[str],
    randoms: dict[str, list[ChatMessage]],
    dice: WeightDice,
    depth: int = 0,
    synonyms: list[SynonymList] = [],
    mcontext: int = 0,
    vcontext: int = 0,
    reply: bool = False,
) -> str;
def choose_chat(
    chats: dict[str, list[ChatMessage]], kind: str, now: float, dice: WeightDice
) -> ChatMessage | None;
def initial_chat(
    chats: dict[str, list[ChatMessage]],
    randoms: dict[str, list[ChatMessage]],
    state: BotChatState,
    kind: str,
    variables: list[str],
    now: float,
    dice: WeightDice,
    synonyms: list[SynonymList] = [],
) -> bool;
def enter_chat(state: BotChatState, name: str) -> str;
def easy_client_name(name: str) -> str;
def weapon_name_for_means(means: str) -> str;
def random_weapon_name(dice: WeightDice) -> str;
