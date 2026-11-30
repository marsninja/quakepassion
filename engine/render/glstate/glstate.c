#include "glstate.h"

#define GL_VIEWPORT 0x0BA2
#define GL_DEPTH_COMPONENT 0x1902
#define GL_FLOAT 0x1406

#if defined(__wasm__)

/* In a page OpenGL ES is what the module imports of its host. */
extern void glDepthFunc(unsigned int func);

void qpDepthFunc(int func) { glDepthFunc((unsigned int)func); }

float qpReadDepth(float x, float y)
{
    (void)x;
    (void)y;
    return 1.0f;
}

#else

/* On a desktop the window is GLFW's, inside raylib, which finds a GL function by its name in
   the context raylib opened. */
typedef void (*GLFWglproc)(void);
extern GLFWglproc glfwGetProcAddress(const char *procname);

void qpDepthFunc(int func)
{
    static void (*depthFunc)(unsigned int) = 0;
    if (!depthFunc) depthFunc = (void (*)(unsigned int))glfwGetProcAddress("glDepthFunc");
    depthFunc((unsigned int)func);
}

float qpReadDepth(float x, float y)
{
    static void (*getIntegerv)(unsigned int, int *) = 0;
    static void (*readPixels)(int, int, int, int, unsigned int, unsigned int, void *) = 0;
    if (!getIntegerv) getIntegerv = (void (*)(unsigned int, int *))glfwGetProcAddress("glGetIntegerv");
    if (!readPixels) readPixels = (void (*)(int, int, int, int, unsigned int, unsigned int, void *))glfwGetProcAddress("glReadPixels");

    int viewport[4] = { 0 };
    float depth = 1.0f;
    getIntegerv(GL_VIEWPORT, viewport);
    int column = (int)(0.5f*(1.0f + x)*(float)viewport[2]);
    int row = (int)(0.5f*(1.0f + y)*(float)viewport[3]);
    if (column < 0) column = 0;
    if (row < 0) row = 0;
    if (column >= viewport[2]) column = viewport[2] - 1;
    if (row >= viewport[3]) row = viewport[3] - 1;
    readPixels(viewport[0] + column, viewport[1] + row, 1, 1, GL_DEPTH_COMPONENT, GL_FLOAT, &depth);
    return depth;
}

#endif
