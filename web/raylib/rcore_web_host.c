/**********************************************************************************************
*
*   rcore_web_host - raylib's platform for a page that hosts it as a WebAssembly module
*
*   The window is a canvas of the page and the graphics device its WebGL 2 context, which the
*   module reaches through the OpenGL ES 3.0 calls it imports. The page gives the module the
*   few things below (web_host_*), and tells it what its user does by calling what the module
*   exports (web_key, web_mouse_move, ...) between frames. Nothing here blocks: the page calls
*   a frame, the frame returns, and the page shows what it drew.
*
*   Built by scripts/stage_raylib_web.sh, which includes this file from rcore.c under
*   PLATFORM_WEB_HOST.
*
**********************************************************************************************/

#include <time.h>

// What the page gives.
extern int web_host_open(int width, int height);    // Take the canvas and make its context: 1 when made
extern int web_host_width(void);                    // The canvas's width in pixels, as it is drawn
extern int web_host_height(void);
extern void web_host_title(const char *title);
extern void web_host_cursor(int captured);          // Ask for the pointer to be captured, or let it go
extern void web_host_cursor_shown(int shown);

//----------------------------------------------------------------------------------
// What the page calls
//----------------------------------------------------------------------------------

#define WEB_EXPORT(name) __attribute__((export_name(#name))) void name

WEB_EXPORT(web_key)(int key, int down, int repeat)
{
    if ((key <= 0) || (key >= MAX_KEYBOARD_KEYS)) return;

    if (repeat) CORE.Input.Keyboard.keyRepeatInFrame[key] = 1;
    else CORE.Input.Keyboard.currentKeyState[key] = down? 1 : 0;

    if (down && !repeat && (CORE.Input.Keyboard.keyPressedQueueCount < MAX_KEY_PRESSED_QUEUE))
    {
        CORE.Input.Keyboard.keyPressedQueue[CORE.Input.Keyboard.keyPressedQueueCount] = key;
        CORE.Input.Keyboard.keyPressedQueueCount++;
    }
}

WEB_EXPORT(web_char)(int codepoint)
{
    if (CORE.Input.Keyboard.charPressedQueueCount < MAX_CHAR_PRESSED_QUEUE)
    {
        CORE.Input.Keyboard.charPressedQueue[CORE.Input.Keyboard.charPressedQueueCount] = codepoint;
        CORE.Input.Keyboard.charPressedQueueCount++;
    }
}

// The pointer at (x, y) of the canvas, having moved by (dx, dy): a captured pointer has no
// place, so its moves are added up, as GLFW's disabled cursor does.
WEB_EXPORT(web_mouse_move)(float x, float y, float dx, float dy)
{
    if (CORE.Input.Mouse.cursorLocked)
    {
        CORE.Input.Mouse.currentPosition.x += dx;
        CORE.Input.Mouse.currentPosition.y += dy;
    }
    else
    {
        CORE.Input.Mouse.currentPosition.x = x;
        CORE.Input.Mouse.currentPosition.y = y;
    }
    CORE.Input.Touch.position[0] = CORE.Input.Mouse.currentPosition;
}

WEB_EXPORT(web_mouse_button)(int button, int down)
{
    if ((button < 0) || (button >= MAX_MOUSE_BUTTONS)) return;

    CORE.Input.Mouse.currentButtonState[button] = down? 1 : 0;
    CORE.Input.Touch.currentTouchState[button] = down? 1 : 0;
}

WEB_EXPORT(web_mouse_wheel)(float x, float y)
{
    CORE.Input.Mouse.currentWheelMove.x += x;
    CORE.Input.Mouse.currentWheelMove.y += y;
}

// The page captured the pointer, or lost it (Escape, another window).
WEB_EXPORT(web_cursor_captured)(int captured)
{
    CORE.Input.Mouse.cursorLocked = captured? true : false;
}

WEB_EXPORT(web_resized)(int width, int height)
{
    if ((width <= 0) || (height <= 0)) return;
    if ((width == CORE.Window.screen.width) && (height == CORE.Window.screen.height)) return;

    SetupViewport(width, height);
    CORE.Window.screen.width = width;
    CORE.Window.screen.height = height;
    CORE.Window.render.width = width;
    CORE.Window.render.height = height;
    CORE.Window.currentFbo.width = width;
    CORE.Window.currentFbo.height = height;
    CORE.Window.display.width = width;
    CORE.Window.display.height = height;
    CORE.Window.resizedLastFrame = true;
}

WEB_EXPORT(web_focused)(int focused)
{
    if (focused) FLAG_CLEAR(CORE.Window.flags, FLAG_WINDOW_UNFOCUSED);
    else FLAG_SET(CORE.Window.flags, FLAG_WINDOW_UNFOCUSED);
}

WEB_EXPORT(web_close)(void)
{
    CORE.Window.shouldClose = true;
}

// Room in the module's memory for what the page hands it (a string GL answers with).
__attribute__((export_name("web_alloc"))) void *web_alloc(int size)
{
    return RL_MALLOC(size);
}

//----------------------------------------------------------------------------------
// Module Internal Functions Declaration
//----------------------------------------------------------------------------------
int InitPlatform(void);          // Initialize platform (graphics, inputs and more)
void ClosePlatform(void);        // Close platform

//----------------------------------------------------------------------------------
// Module Functions Definition: Window and Graphics Device
//----------------------------------------------------------------------------------

bool WindowShouldClose(void)
{
    if (CORE.Window.ready) return CORE.Window.shouldClose;
    else return true;
}

void ToggleFullscreen(void) { }
void ToggleBorderlessWindowed(void) { }
void MaximizeWindow(void) { }
void MinimizeWindow(void) { }
void RestoreWindow(void) { }
void SetWindowState(unsigned int flags) { FLAG_SET(CORE.Window.flags, flags); }
void ClearWindowState(unsigned int flags) { FLAG_CLEAR(CORE.Window.flags, flags); }
void SetWindowIcon(Image image) { }
void SetWindowIcons(Image *images, int count) { }
void SetWindowTitle(const char *title) { CORE.Window.title = title; web_host_title(title); }
void SetWindowPosition(int x, int y) { }
void SetWindowMonitor(int monitor) { }

void SetWindowMinSize(int width, int height)
{
    CORE.Window.screenMin.width = width;
    CORE.Window.screenMin.height = height;
}

void SetWindowMaxSize(int width, int height)
{
    CORE.Window.screenMax.width = width;
    CORE.Window.screenMax.height = height;
}

// The canvas is the page's to size: the window is what the page made it.
void SetWindowSize(int width, int height) { }
void SetWindowOpacity(float opacity) { }
void SetWindowFocused(void) { }
void *GetWindowHandle(void) { return NULL; }
int GetMonitorCount(void) { return 1; }
int GetCurrentMonitor(void) { return 0; }
Vector2 GetMonitorPosition(int monitor) { return (Vector2){ 0, 0 }; }
int GetMonitorWidth(int monitor) { return CORE.Window.display.width; }
int GetMonitorHeight(int monitor) { return CORE.Window.display.height; }
int GetMonitorPhysicalWidth(int monitor) { return 0; }
int GetMonitorPhysicalHeight(int monitor) { return 0; }
int GetMonitorRefreshRate(int monitor) { return 60; }
const char *GetMonitorName(int monitor) { return "canvas"; }
Vector2 GetWindowPosition(void) { return (Vector2){ 0, 0 }; }
Vector2 GetWindowScaleDPI(void) { return (Vector2){ 1.0f, 1.0f }; }
void SetClipboardText(const char *text) { }
const char *GetClipboardText(void) { return ""; }

Image GetClipboardImage(void)
{
    Image image = { 0 };
    return image;
}

void ShowCursor(void)
{
    web_host_cursor_shown(1);
    CORE.Input.Mouse.cursorHidden = false;
}

void HideCursor(void)
{
    web_host_cursor_shown(0);
    CORE.Input.Mouse.cursorHidden = true;
}

// The page answers with web_cursor_captured: a browser grants the capture only on its
// user's click, and takes it back on Escape.
void EnableCursor(void)
{
    web_host_cursor(0);
    CORE.Input.Mouse.cursorHidden = false;
}

void DisableCursor(void)
{
    web_host_cursor(1);
    CORE.Input.Mouse.cursorHidden = true;
}

// The page shows the canvas when the frame returns to it.
void SwapScreenBuffer(void) { }

//----------------------------------------------------------------------------------
// Module Functions Definition: Misc
//----------------------------------------------------------------------------------

double GetTime(void)
{
    struct timespec ts = { 0 };
    clock_gettime(CLOCK_MONOTONIC, &ts);
    unsigned long long int nanoSeconds = (unsigned long long int)ts.tv_sec*1000000000LLU + (unsigned long long int)ts.tv_nsec;

    return (double)(nanoSeconds - CORE.Time.base)*1e-9;
}

void OpenURL(const char *url) { }

//----------------------------------------------------------------------------------
// Module Functions Definition: Inputs
//----------------------------------------------------------------------------------

int SetGamepadMappings(const char *mappings) { return 0; }
void SetGamepadVibration(int gamepad, float leftMotor, float rightMotor, float duration) { }

void SetMousePosition(int x, int y)
{
    CORE.Input.Mouse.currentPosition = (Vector2){ (float)x, (float)y };
    CORE.Input.Mouse.previousPosition = CORE.Input.Mouse.currentPosition;
}

void SetMouseCursor(int cursor) { }
const char *GetKeyName(int key) { return ""; }

// What happened since the last frame is already in place: the page tells the module as it
// happens. This closes the last frame's account.
void PollInputEvents(void)
{
#if SUPPORT_GESTURES_SYSTEM
    UpdateGestures();
#endif

    CORE.Input.Keyboard.keyPressedQueueCount = 0;
    CORE.Input.Keyboard.charPressedQueueCount = 0;
    CORE.Input.Gamepad.lastButtonPressed = 0;

    for (int i = 0; i < MAX_KEYBOARD_KEYS; i++)
    {
        CORE.Input.Keyboard.previousKeyState[i] = CORE.Input.Keyboard.currentKeyState[i];
        CORE.Input.Keyboard.keyRepeatInFrame[i] = 0;
    }

    for (int i = 0; i < MAX_MOUSE_BUTTONS; i++) CORE.Input.Mouse.previousButtonState[i] = CORE.Input.Mouse.currentButtonState[i];

    CORE.Input.Mouse.previousWheelMove = CORE.Input.Mouse.currentWheelMove;
    CORE.Input.Mouse.currentWheelMove = (Vector2){ 0.0f, 0.0f };
    CORE.Input.Mouse.previousPosition = CORE.Input.Mouse.currentPosition;

    for (int i = 0; i < MAX_TOUCH_POINTS; i++) CORE.Input.Touch.previousTouchState[i] = CORE.Input.Touch.currentTouchState[i];

    CORE.Window.resizedLastFrame = false;
    web_resized(web_host_width(), web_host_height());
}

//----------------------------------------------------------------------------------
// Module Internal Functions Definition
//----------------------------------------------------------------------------------

int InitPlatform(void)
{
    if (!web_host_open(CORE.Window.screen.width, CORE.Window.screen.height))
    {
        TRACELOG(LOG_FATAL, "PLATFORM: The page has no WebGL 2 context for its canvas");
        return -1;
    }

    // The window is the canvas as the page laid it out, whatever size was asked for.
    CORE.Window.screen.width = web_host_width();
    CORE.Window.screen.height = web_host_height();
    CORE.Window.display.width = CORE.Window.screen.width;
    CORE.Window.display.height = CORE.Window.screen.height;
    CORE.Window.render.width = CORE.Window.screen.width;
    CORE.Window.render.height = CORE.Window.screen.height;
    CORE.Window.currentFbo.width = CORE.Window.render.width;
    CORE.Window.currentFbo.height = CORE.Window.render.height;
    CORE.Window.ready = true;
    web_host_title(CORE.Window.title);

    TRACELOG(LOG_INFO, "DISPLAY: Device initialized successfully");
    TRACELOG(LOG_INFO, "    > Screen size:  %i x %i", CORE.Window.screen.width, CORE.Window.screen.height);

    // Every OpenGL ES 3.0 call is an import of the module: there is nothing to look up.
    rlLoadExtensions(NULL);

    InitTimer();
    CORE.Storage.basePath = GetWorkingDirectory();

    TRACELOG(LOG_INFO, "PLATFORM: WEB (host page): Initialized successfully");

    return 0;
}

void ClosePlatform(void) { }

// EOF
