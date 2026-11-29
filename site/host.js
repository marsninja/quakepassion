// The page's side of the game's WebAssembly module: what the module imports.
//
// The game links raylib built for a page (scripts/stage_raylib_web.sh). Its window is a
// canvas, its graphics the canvas's WebGL 2 context, reached through the OpenGL ES 3.0
// calls below, and its files a Map the page fills (`files`). The page tells the module
// what its user does by calling what the module exports (web_key, web_mouse_move, ...).

const KEYS = {
    Space: 32, Quote: 39, Comma: 44, Minus: 45, Period: 46, Slash: 47, Semicolon: 59, Equal: 61,
    BracketLeft: 91, Backslash: 92, BracketRight: 93, Backquote: 96,
    Escape: 256, Enter: 257, Tab: 258, Backspace: 259, Insert: 260, Delete: 261,
    ArrowRight: 262, ArrowLeft: 263, ArrowDown: 264, ArrowUp: 265,
    PageUp: 266, PageDown: 267, Home: 268, End: 269,
    CapsLock: 280, ScrollLock: 281, NumLock: 282, PrintScreen: 283, Pause: 284,
    ShiftLeft: 340, ControlLeft: 341, AltLeft: 342, MetaLeft: 343,
    ShiftRight: 344, ControlRight: 345, AltRight: 346, MetaRight: 347, ContextMenu: 348,
    NumpadDecimal: 330, NumpadDivide: 331, NumpadMultiply: 332, NumpadSubtract: 333,
    NumpadAdd: 334, NumpadEnter: 335, NumpadEqual: 336,
};
for (let i = 0; i < 26; i++) KEYS["Key" + String.fromCharCode(65 + i)] = 65 + i;
for (let i = 0; i < 10; i++) { KEYS["Digit" + i] = 48 + i; KEYS["Numpad" + i] = 320 + i; }
for (let i = 1; i <= 12; i++) KEYS["F" + i] = 289 + i;

// raylib's mouse buttons (left, right, middle) by the DOM's (left, middle, right).
const BUTTONS = [0, 2, 1, 3, 4];

const GL_EXTENSIONS = 0x1F03, GL_VENDOR = 0x1F00, GL_RENDERER = 0x1F01, GL_VERSION = 0x1F02;
const GL_SHADING_LANGUAGE_VERSION = 0x8B8C, GL_INFO_LOG_LENGTH = 0x8B84;
const GL_COMPILE_STATUS = 0x8B81, GL_LINK_STATUS = 0x8B82, GL_DELETE_STATUS = 0x8B80;
const GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE = 0x8CD0, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME = 0x8CD1;
const GL_TEXTURE = 0x1702, GL_RENDERBUFFER = 0x8D41;

// The extensions of WebGL 2 the game's renderer uses, by the names OpenGL ES gives them. A
// context has one only once the page has asked for it, and rlgl takes OpenGL ES 3.0 to
// have some of them without asking, so the host asks for them all as it is made.
const EXTENSIONS = {
    EXT_texture_filter_anisotropic: "GL_EXT_texture_filter_anisotropic",
    EXT_color_buffer_float: "GL_EXT_color_buffer_float",
    OES_texture_float_linear: "GL_OES_texture_float_linear",
    WEBGL_compressed_texture_s3tc: "GL_EXT_texture_compression_s3tc",
    WEBGL_compressed_texture_etc: "GL_OES_compressed_ETC2_RGB8_texture",
    WEBGL_compressed_texture_astc: "GL_KHR_texture_compression_astc_hdr",
};

export function make_host(canvas, files, env) {
    const gl = canvas.getContext("webgl2", { alpha: false, antialias: false, stencil: true });
    const host = { files, env, dirs: new Set(), canvas, gl, wantsCapture: false, title: "" };
    const text = new TextDecoder(), bytes = new TextEncoder();
    const extensions = gl ? Object.keys(EXTENSIONS).filter((ours) => gl.getExtension(ours)).map((ours) => EXTENSIONS[ours]) : [];

    // The module's memory, which moves when it grows: each view is of the buffer as it is.
    let seen = null, u8 = null, u16 = null, u32 = null, i32 = null, f32 = null;
    const views = () => {
        const b = host.mem.buffer;
        if (b !== seen) {
            seen = b;
            u8 = new Uint8Array(b); u16 = new Uint16Array(b); u32 = new Uint32Array(b);
            i32 = new Int32Array(b); f32 = new Float32Array(b);
        }
    };
    const str = (p) => { views(); let e = p; while (u8[e]) e++; return text.decode(u8.subarray(p, e)); };
    const put = (s) => {
        const b = bytes.encode(s + "\0"), p = host.exports.web_alloc(b.length);
        views();
        u8.set(b, p);
        return p;
    };
    // The view a pixel type is read through, and the pointer as an index into it.
    const pixels = (type, p) => {
        views();
        if (type === 0x1401 || type === 0x1400) return [u8, p];
        if (type === 0x1406) return [f32, p >> 2];
        if (type === 0x1405 || type === 0x1404 || type === 0x84FA || type === 0x8368) return [u32, p >> 2];
        return [u16, p >> 1];
    };

    // What GL names by a number is an object here: each kind's objects by their numbers.
    const table = () => [null];
    const textures = table(), buffers = table(), arrays = table(), programs = table();
    const shaders = table(), framebuffers = table(), renderbuffers = table(), uniforms = table();
    const name = (objects, made) => { made.name = objects.length; objects.push(made); return made.name; };
    const gen = (objects, make) => (n, out) => { views(); for (let i = 0; i < n; i++) i32[(out >> 2) + i] = name(objects, make()); };
    const drop = (objects, remove) => (n, p) => {
        views();
        for (let i = 0; i < n; i++) {
            const id = i32[(p >> 2) + i];
            if (id > 0 && objects[id]) { remove(objects[id]); objects[id] = null; }
        }
    };
    const strings = {};
    const log = (out, room, len, said) => {
        const b = bytes.encode(said).subarray(0, Math.max(0, room - 1));
        views();
        if (room > 0) { u8.set(b, out); u8[out + b.length] = 0; }
        if (len) i32[len >> 2] = b.length;
    };

    Object.assign(host, {
        // raylib's platform (web/raylib/rcore_web_host.c).
        web_host_open: () => (gl ? 1 : 0),
        web_host_width: () => canvas.width,
        web_host_height: () => canvas.height,
        web_host_title: (p) => { host.title = p ? str(p) : ""; document.title = host.title; },
        web_host_cursor: (captured) => {
            host.wantsCapture = captured !== 0;
            if (!host.wantsCapture && document.pointerLockElement === canvas) document.exitPointerLock();
        },
        web_host_cursor_shown: (shown) => { canvas.classList.toggle("cursor-hidden", shown === 0); },

        // OpenGL ES 3.0, as WebGL 2 has it.
        glActiveTexture: (t) => gl.activeTexture(t),
        glAttachShader: (p, s) => gl.attachShader(programs[p], shaders[s]),
        glBindAttribLocation: (p, i, n) => gl.bindAttribLocation(programs[p], i, str(n)),
        glBindBuffer: (t, b) => gl.bindBuffer(t, buffers[b]),
        glBindFramebuffer: (t, f) => gl.bindFramebuffer(t, framebuffers[f]),
        glBindRenderbuffer: (t, r) => gl.bindRenderbuffer(t, renderbuffers[r]),
        glBindTexture: (t, x) => gl.bindTexture(t, textures[x]),
        glBindVertexArray: (a) => gl.bindVertexArray(arrays[a]),
        glBlendEquation: (m) => gl.blendEquation(m),
        glBlendEquationSeparate: (a, b) => gl.blendEquationSeparate(a, b),
        glBlendFunc: (s, d) => gl.blendFunc(s, d),
        glBlendFuncSeparate: (a, b, c, d) => gl.blendFuncSeparate(a, b, c, d),
        glBlitFramebuffer: (a, b, c, d, e, f, g, h, mask, filter) => gl.blitFramebuffer(a, b, c, d, e, f, g, h, mask, filter),
        glBufferData: (t, size, p, usage) => { views(); if (p) gl.bufferData(t, u8, usage, p, size); else gl.bufferData(t, size, usage); },
        glBufferSubData: (t, at, size, p) => { views(); gl.bufferSubData(t, at, u8, p, size); },
        glCheckFramebufferStatus: (t) => gl.checkFramebufferStatus(t),
        glClear: (m) => gl.clear(m),
        glClearColor: (r, g, b, a) => gl.clearColor(r, g, b, a),
        glClearDepthf: (d) => gl.clearDepth(d),
        glColorMask: (r, g, b, a) => gl.colorMask(!!r, !!g, !!b, !!a),
        glCompileShader: (s) => gl.compileShader(shaders[s]),
        glCompressedTexImage2D: (t, level, format, w, h, border, size, p) => { views(); gl.compressedTexImage2D(t, level, format, w, h, border, u8, p, size); },
        glCreateProgram: () => name(programs, gl.createProgram()),
        glCreateShader: (kind) => name(shaders, gl.createShader(kind)),
        glCullFace: (m) => gl.cullFace(m),
        glDeleteBuffers: drop(buffers, (o) => gl.deleteBuffer(o)),
        glDeleteFramebuffers: drop(framebuffers, (o) => gl.deleteFramebuffer(o)),
        glDeleteProgram: (p) => { if (programs[p]) { gl.deleteProgram(programs[p]); programs[p] = null; } },
        glDeleteRenderbuffers: drop(renderbuffers, (o) => gl.deleteRenderbuffer(o)),
        glDeleteShader: (s) => { if (shaders[s]) { gl.deleteShader(shaders[s]); shaders[s] = null; } },
        glDeleteTextures: drop(textures, (o) => gl.deleteTexture(o)),
        glDeleteVertexArrays: drop(arrays, (o) => gl.deleteVertexArray(o)),
        glDepthFunc: (f) => gl.depthFunc(f),
        glDepthMask: (on) => gl.depthMask(!!on),
        glDetachShader: (p, s) => gl.detachShader(programs[p], shaders[s]),
        glDisable: (c) => gl.disable(c),
        glDisableVertexAttribArray: (i) => gl.disableVertexAttribArray(i),
        glDrawArrays: (m, first, n) => gl.drawArrays(m, first, n),
        glDrawArraysInstanced: (m, first, n, instances) => gl.drawArraysInstanced(m, first, n, instances),
        glDrawBuffers: (n, p) => { views(); gl.drawBuffers(Array.from(u32.subarray(p >> 2, (p >> 2) + n))); },
        glDrawElements: (m, n, type, at) => gl.drawElements(m, n, type, at),
        glDrawElementsInstanced: (m, n, type, at, instances) => gl.drawElementsInstanced(m, n, type, at, instances),
        glEnable: (c) => gl.enable(c),
        glEnableVertexAttribArray: (i) => gl.enableVertexAttribArray(i),
        glFramebufferRenderbuffer: (t, a, rt, r) => gl.framebufferRenderbuffer(t, a, rt, renderbuffers[r]),
        glFramebufferTexture2D: (t, a, tt, x, level) => gl.framebufferTexture2D(t, a, tt, textures[x], level),
        glFrontFace: (m) => gl.frontFace(m),
        glGenBuffers: gen(buffers, () => gl.createBuffer()),
        glGenFramebuffers: gen(framebuffers, () => gl.createFramebuffer()),
        glGenRenderbuffers: gen(renderbuffers, () => gl.createRenderbuffer()),
        glGenTextures: gen(textures, () => gl.createTexture()),
        glGenVertexArrays: gen(arrays, () => gl.createVertexArray()),
        glGenerateMipmap: (t) => gl.generateMipmap(t),
        glGetAttribLocation: (p, n) => gl.getAttribLocation(programs[p], str(n)),
        glGetError: () => gl.getError(),
        glGetFloatv: (what, out) => {
            const v = gl.getParameter(what);
            views();
            if (typeof v === "number") f32[out >> 2] = v;
            else if (v && v.length !== undefined) f32.set(v, out >> 2);
        },
        glGetFramebufferAttachmentParameteriv: (t, a, what, out) => {
            const v = gl.getFramebufferAttachmentParameter(t, a, what);
            views();
            i32[out >> 2] = v && typeof v === "object" ? v.name : Number(v);
        },
        glGetIntegerv: (what, out) => {
            const v = gl.getParameter(what);
            views();
            if (v === null || v === undefined) i32[out >> 2] = 0;
            else if (typeof v === "number" || typeof v === "boolean") i32[out >> 2] = Number(v);
            else if (v.length !== undefined) i32.set(v, out >> 2);
            else i32[out >> 2] = v.name || 0;
        },
        glGetProgramInfoLog: (p, room, len, out) => log(out, room, len, gl.getProgramInfoLog(programs[p]) || ""),
        glGetProgramiv: (p, what, out) => {
            views();
            if (what === GL_INFO_LOG_LENGTH) i32[out >> 2] = (gl.getProgramInfoLog(programs[p]) || "").length + 1;
            else i32[out >> 2] = Number(gl.getProgramParameter(programs[p], what));
        },
        glGetShaderInfoLog: (s, room, len, out) => log(out, room, len, gl.getShaderInfoLog(shaders[s]) || ""),
        glGetShaderiv: (s, what, out) => {
            views();
            if (what === GL_INFO_LOG_LENGTH) i32[out >> 2] = (gl.getShaderInfoLog(shaders[s]) || "").length + 1;
            else i32[out >> 2] = Number(gl.getShaderParameter(shaders[s], what));
        },
        glGetString: (what) => {
            if (strings[what] === undefined) {
                let said = "";
                if (what === GL_EXTENSIONS) said = extensions.join(" ");
                else if (what === GL_VERSION) said = "OpenGL ES 3.0 (WebGL 2.0)";
                else if (what === GL_SHADING_LANGUAGE_VERSION) said = "OpenGL ES GLSL ES 3.00";
                else if (what === GL_VENDOR) said = "WebGL";
                else if (what === GL_RENDERER) said = "WebGL 2";
                strings[what] = put(said);
            }
            return strings[what];
        },
        glGetUniformLocation: (p, n) => {
            const at = gl.getUniformLocation(programs[p], str(n));
            return at === null ? -1 : name(uniforms, at);
        },
        glLineWidth: (w) => gl.lineWidth(w),
        glLinkProgram: (p) => gl.linkProgram(programs[p]),
        glPixelStorei: (what, v) => gl.pixelStorei(what, v),
        glReadPixels: (x, y, w, h, format, type, p) => { const [view, at] = pixels(type, p); gl.readPixels(x, y, w, h, format, type, view, at); },
        glRenderbufferStorage: (t, format, w, h) => gl.renderbufferStorage(t, format, w, h),
        glScissor: (x, y, w, h) => gl.scissor(x, y, w, h),
        glShaderSource: (s, n, list, lengths) => {
            views();
            let source = "";
            for (let i = 0; i < n; i++) {
                const p = u32[(list >> 2) + i], len = lengths ? i32[(lengths >> 2) + i] : -1;
                source += len < 0 ? str(p) : text.decode(u8.subarray(p, p + len));
            }
            gl.shaderSource(shaders[s], source);
        },
        glTexImage2D: (t, level, internal, w, h, border, format, type, p) => {
            if (!p) { gl.texImage2D(t, level, internal, w, h, border, format, type, null); return; }
            const [view, at] = pixels(type, p);
            gl.texImage2D(t, level, internal, w, h, border, format, type, view, at);
        },
        glTexParameterf: (t, what, v) => gl.texParameterf(t, what, v),
        glTexParameteri: (t, what, v) => gl.texParameteri(t, what, v),
        glTexSubImage2D: (t, level, x, y, w, h, format, type, p) => {
            const [view, at] = pixels(type, p);
            gl.texSubImage2D(t, level, x, y, w, h, format, type, view, at);
        },
        glUniform1fv: (at, n, p) => { views(); if (at >= 0) gl.uniform1fv(uniforms[at], f32, p >> 2, n); },
        glUniform1i: (at, v) => { if (at >= 0) gl.uniform1i(uniforms[at], v); },
        glUniform1iv: (at, n, p) => { views(); if (at >= 0) gl.uniform1iv(uniforms[at], i32, p >> 2, n); },
        glUniform2fv: (at, n, p) => { views(); if (at >= 0) gl.uniform2fv(uniforms[at], f32, p >> 2, n * 2); },
        glUniform2iv: (at, n, p) => { views(); if (at >= 0) gl.uniform2iv(uniforms[at], i32, p >> 2, n * 2); },
        glUniform3fv: (at, n, p) => { views(); if (at >= 0) gl.uniform3fv(uniforms[at], f32, p >> 2, n * 3); },
        glUniform3iv: (at, n, p) => { views(); if (at >= 0) gl.uniform3iv(uniforms[at], i32, p >> 2, n * 3); },
        glUniform4f: (at, a, b, c, d) => { if (at >= 0) gl.uniform4f(uniforms[at], a, b, c, d); },
        glUniform4fv: (at, n, p) => { views(); if (at >= 0) gl.uniform4fv(uniforms[at], f32, p >> 2, n * 4); },
        glUniform4iv: (at, n, p) => { views(); if (at >= 0) gl.uniform4iv(uniforms[at], i32, p >> 2, n * 4); },
        glUniformMatrix4fv: (at, n, transpose, p) => { views(); if (at >= 0) gl.uniformMatrix4fv(uniforms[at], !!transpose, f32, p >> 2, n * 16); },
        glUseProgram: (p) => gl.useProgram(programs[p]),
        glVertexAttrib1fv: (i, p) => { views(); gl.vertexAttrib1fv(i, f32.subarray(p >> 2, (p >> 2) + 1)); },
        glVertexAttrib2fv: (i, p) => { views(); gl.vertexAttrib2fv(i, f32.subarray(p >> 2, (p >> 2) + 2)); },
        glVertexAttrib3fv: (i, p) => { views(); gl.vertexAttrib3fv(i, f32.subarray(p >> 2, (p >> 2) + 3)); },
        glVertexAttrib4fv: (i, p) => { views(); gl.vertexAttrib4fv(i, f32.subarray(p >> 2, (p >> 2) + 4)); },
        glVertexAttribDivisor: (i, d) => gl.vertexAttribDivisor(i, d),
        glVertexAttribPointer: (i, size, type, normalized, stride, at) => gl.vertexAttribPointer(i, size, type, !!normalized, stride, at),
        glViewport: (x, y, w, h) => gl.viewport(x, y, w, h),
    });
    return host;
}

// Tell the module what its user does on the canvas, from now until the answer is called.
export function attach_input(host) {
    const canvas = host.canvas, heard = [];
    const on = (target, kind, said, options) => { target.addEventListener(kind, said, options); heard.push([target, kind, said, options]); };
    const tell = (f, ...args) => { if (host.exports) host.exports[f](...args); };
    const fit = () => {
        const w = Math.max(1, Math.floor(canvas.clientWidth)), h = Math.max(1, Math.floor(canvas.clientHeight));
        if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
    };
    fit();
    on(window, "resize", fit);
    on(canvas, "keydown", (e) => {
        const key = KEYS[e.code];
        if (key !== undefined) { tell("web_key", key, 1, e.repeat ? 1 : 0); e.preventDefault(); }
        if (e.key.length === 1 && !e.ctrlKey && !e.metaKey) tell("web_char", e.key.codePointAt(0));
    });
    on(canvas, "keyup", (e) => {
        const key = KEYS[e.code];
        if (key !== undefined) { tell("web_key", key, 0, 0); e.preventDefault(); }
    });
    on(canvas, "mousemove", (e) => {
        const box = canvas.getBoundingClientRect();
        const sx = canvas.width / Math.max(1, box.width), sy = canvas.height / Math.max(1, box.height);
        tell("web_mouse_move", (e.clientX - box.left) * sx, (e.clientY - box.top) * sy, e.movementX, e.movementY);
    });
    on(canvas, "mousedown", (e) => {
        canvas.focus();
        // A browser may refuse the capture (it does for a moment after Escape gave one up): the
        // next click asks again.
        if (host.wantsCapture && document.pointerLockElement !== canvas) {
            const asked = canvas.requestPointerLock();
            if (asked && asked.catch) asked.catch(() => {});
        }
        tell("web_mouse_button", BUTTONS[e.button] ?? e.button, 1);
        e.preventDefault();
    });
    on(window, "mouseup", (e) => tell("web_mouse_button", BUTTONS[e.button] ?? e.button, 0));
    on(canvas, "wheel", (e) => { tell("web_mouse_wheel", -Math.sign(e.deltaX), -Math.sign(e.deltaY)); e.preventDefault(); }, { passive: false });
    on(canvas, "contextmenu", (e) => e.preventDefault());
    on(document, "pointerlockchange", () => tell("web_cursor_captured", document.pointerLockElement === canvas ? 1 : 0));
    on(canvas, "focus", () => tell("web_focused", 1));
    on(canvas, "blur", () => tell("web_focused", 0));
    return () => { for (const [target, kind, said, options] of heard) target.removeEventListener(kind, said, options); };
}

// The page's audio thread: it plays what the page sends it, frame after frame of left and
// right, and tells the page how much it has played. With nothing left it plays silence.
const PLAYER = `registerProcessor("qp-player", class extends AudioWorkletProcessor {
    constructor() {
        super();
        this.queue = [];
        this.at = 0;
        this.played = 0;
        this.told = 0;
        this.port.onmessage = (e) => this.queue.push(e.data);
    }
    process(inputs, outputs) {
        const out = outputs[0], n = out[0].length;
        let i = 0;
        while (i < n && this.queue.length) {
            const chunk = this.queue[0], take = Math.min(chunk.length / 2 - this.at, n - i);
            for (let c = 0; c < out.length; c++) {
                const to = out[c], from = c < 2 ? c : 0;
                for (let k = 0; k < take; k++) to[i + k] = chunk[(this.at + k) * 2 + from];
            }
            i += take;
            this.at += take;
            if (this.at * 2 >= chunk.length) { this.queue.shift(); this.at = 0; }
        }
        this.played += i;
        if (i < n || this.played - this.told >= 256) { this.told = this.played; this.port.postMessage(this.played); }
        return true;
    }
});`;

const AUDIO_CHANNELS = 2, AUDIO_ROOM = 8192, AUDIO_AHEAD = 0.05;

// raylib's audio device (web/raylib/raudio_web_host.c) is the page's audio output. The
// module mixes only when it is asked to, so the page asks: as the audio thread plays, for
// enough to stay AUDIO_AHEAD seconds ahead of it. A page is not let to sound until its
// user has touched it; until then the mix is taken at the clock's pace and dropped, so
// that what is heard then is what is playing then.
export function attach_audio(host) {
    let context = null, player = null, clock = 0, room = 0, fed = 0, last = 0;
    const mix = (frames) => {
        if (!room) room = host.exports.web_alloc(AUDIO_ROOM * AUDIO_CHANNELS * 4);
        const n = Math.min(frames, AUDIO_ROOM);
        host.exports.web_audio_pull(room, n);
        return new Float32Array(host.mem.buffer, room, n * AUDIO_CHANNELS);
    };
    const sounding = () => player !== null && context.state === "running";
    const feed = (played) => {
        if (!sounding()) return;
        const ahead = Math.ceil(context.sampleRate * AUDIO_AHEAD);
        let want = ahead - (fed - played);
        while (want >= 128) {
            const chunk = mix(want).slice(), frames = chunk.length / AUDIO_CHANNELS;
            player.port.postMessage(chunk, [chunk.buffer]);
            fed += frames;
            want -= frames;
        }
    };
    const pass = () => {
        const now = performance.now(), gone = Math.min(0.25, (now - last) / 1000);
        last = now;
        if (context && !sounding()) mix(Math.floor(context.sampleRate * gone));
    };
    const wake = () => { if (context && context.state === "suspended") context.resume(); };
    const gestures = ["keydown", "mousedown", "touchstart"];
    Object.assign(host, {
        web_host_audio_open: () => {
            const made = new AudioContext({ latencyHint: "interactive" });
            context = made;
            last = performance.now();
            clock = setInterval(pass, 50);
            for (const g of gestures) window.addEventListener(g, wake, true);
            const code = URL.createObjectURL(new Blob([PLAYER], { type: "text/javascript" }));
            made.audioWorklet.addModule(code).then(() => {
                URL.revokeObjectURL(code);
                if (context !== made) return;
                const node = new AudioWorkletNode(made, "qp-player", { numberOfInputs: 0, outputChannelCount: [AUDIO_CHANNELS] });
                node.port.onmessage = (e) => feed(e.data);
                node.connect(made.destination);
                player = node;
                made.onstatechange = () => feed(fed);
                feed(fed);
            }).catch((err) => console.error("The page's audio output did not start: " + err));
            return made.sampleRate;
        },
        web_host_audio_close: () => {
            clearInterval(clock);
            for (const g of gestures) window.removeEventListener(g, wake, true);
            if (player) player.disconnect();
            if (context) context.close();
            context = null;
            player = null;
        },
    });
    return host;
}

// Fetch the game's files from the app, start the module on the canvas and call a frame of
// it for each frame the page draws, until the game ends.
export async function run_game(canvas, boot, frame, bind, game_files, game_file, game) {
    const said = document.getElementById("said");
    const say = (words) => { if (said) said.textContent = words; };
    const files = new Map();
    try {
        const names = await game_files(game);
        for (const name of names) {
            say("Loading " + name);
            const kept = await game_file(name);
            files.set("home/quake-assets/" + name, new Uint8Array(await kept.read()));
        }
        if (names.length === 0) { say("The app has no files of " + game + " (QP_ASSETS, or ~/quake-assets)."); return; }
        const host = attach_audio(make_host(canvas, files, { HOME: "/home", QP_GAME: game }));
        bind(boot, host);
        const stop = attach_input(host);
        say("Starting");
        if (!(await boot())) { say("The game did not start."); stop(); return; }
        say("");
        const tick = async () => {
            try {
                if (await frame()) requestAnimationFrame(tick);
                else { stop(); say("The game ended."); }
            } catch (err) {
                stop();
                say("The game stopped: " + err);
                console.error(err);
            }
        };
        requestAnimationFrame(tick);
    } catch (err) {
        say("The game could not start: " + err);
        console.error(err);
    }
}
