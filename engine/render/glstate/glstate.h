/* GL state rlgl has no call for: the depth comparison, which Quake III's shader stages set
   (depthFunc equal), and a reading of the depth buffer, which its light flares are tested
   against. */

/* Set the depth comparison (GL_LEQUAL is rlgl's own; GL_EQUAL for depthFunc equal). */
void qpDepthFunc(int func);

/* The depth (0 near, 1 far) at a point of the current viewport, given in normalized device
   coordinates (-1 to 1 each way). A page's canvas gives no reading: every point is far. */
float qpReadDepth(float x, float y);
