/**********************************************************************************************
*
*   raudio_web_host - raylib's audio device for a page that hosts it as a WebAssembly module
*
*   miniaudio's device is the page's audio output. A page has no thread to run a device
*   on, so nothing here pushes sound: the page asks the module for the next frames of the
*   mix when its output wants them (web_audio_pull), between the game's frames, and
*   miniaudio answers from raylib's mixer as it answers any backend that calls it.
*
*   Built by scripts/stage_raylib_web.sh, which includes this file from raudio.c under
*   PLATFORM_WEB_HOST, after miniaudio's implementation.
*
**********************************************************************************************/

// What the page gives.
extern int web_host_audio_open(int channels, int frames);  // Start the page's output: its sample rate, or 0 with none
extern void web_host_audio_close(void);

#define WEB_AUDIO_CHANNELS 2
#define WEB_AUDIO_PERIOD 1024

static ma_device *webAudioDevice = NULL;

static void WebHostAudioInfo(ma_device_info *info)
{
    MA_ZERO_OBJECT(info);
    ma_strncpy_s(info->name, sizeof(info->name), "The page's audio output", (size_t)-1);
    info->isDefault = MA_TRUE;
    info->nativeDataFormatCount = 1;
    info->nativeDataFormats[0].format = ma_format_f32;
    info->nativeDataFormats[0].channels = WEB_AUDIO_CHANNELS;
    info->nativeDataFormats[0].sampleRate = 0;
    info->nativeDataFormats[0].flags = 0;
}

static ma_result WebHostContextUninit(ma_context *context)
{
    (void)context;
    return MA_SUCCESS;
}

static ma_result WebHostEnumerateDevices(ma_context *context, ma_enum_devices_callback_proc callback, void *userData)
{
    ma_device_info info;
    WebHostAudioInfo(&info);
    callback(context, ma_device_type_playback, &info, userData);
    return MA_SUCCESS;
}

static ma_result WebHostDeviceInfo(ma_context *context, ma_device_type deviceType, const ma_device_id *deviceID, ma_device_info *info)
{
    (void)context;
    (void)deviceID;
    if (deviceType != ma_device_type_playback) return MA_NO_DEVICE;
    WebHostAudioInfo(info);
    return MA_SUCCESS;
}

static ma_result WebHostDeviceInit(ma_device *device, const ma_device_config *config, ma_device_descriptor *playback, ma_device_descriptor *capture)
{
    (void)capture;
    if (config->deviceType != ma_device_type_playback) return MA_DEVICE_TYPE_NOT_SUPPORTED;

    int rate = web_host_audio_open(WEB_AUDIO_CHANNELS, WEB_AUDIO_PERIOD);
    if (rate <= 0) return MA_FAILED_TO_OPEN_BACKEND_DEVICE;

    playback->format = ma_format_f32;
    playback->channels = WEB_AUDIO_CHANNELS;
    playback->sampleRate = (ma_uint32)rate;
    ma_channel_map_init_standard(ma_standard_channel_map_default, playback->channelMap, ma_countof(playback->channelMap), playback->channels);
    playback->periodSizeInFrames = WEB_AUDIO_PERIOD;
    playback->periodCount = 1;
    webAudioDevice = device;
    return MA_SUCCESS;
}

static ma_result WebHostDeviceUninit(ma_device *device)
{
    (void)device;
    web_host_audio_close();
    webAudioDevice = NULL;
    return MA_SUCCESS;
}

static ma_result WebHostDeviceStart(ma_device *device)
{
    (void)device;
    return MA_SUCCESS;
}

static ma_result WebHostDeviceStop(ma_device *device)
{
    (void)device;
    return MA_SUCCESS;
}

// With no read, write or loop of its own the backend is one that calls miniaudio for its
// data, and miniaudio makes no thread for it.
static ma_result WebHostContextInit(ma_context *context, const ma_context_config *config, ma_backend_callbacks *callbacks)
{
    (void)context;
    (void)config;
    callbacks->onContextInit = WebHostContextInit;
    callbacks->onContextUninit = WebHostContextUninit;
    callbacks->onContextEnumerateDevices = WebHostEnumerateDevices;
    callbacks->onContextGetDeviceInfo = WebHostDeviceInfo;
    callbacks->onDeviceInit = WebHostDeviceInit;
    callbacks->onDeviceUninit = WebHostDeviceUninit;
    callbacks->onDeviceStart = WebHostDeviceStart;
    callbacks->onDeviceStop = WebHostDeviceStop;
    return MA_SUCCESS;
}

// The next `frames` frames of the mix, as interleaved floats, for the page's output.
__attribute__((export_name("web_audio_pull"))) void web_audio_pull(float *out, int frames)
{
    if ((webAudioDevice != NULL) && (ma_device_get_state(webAudioDevice) == ma_device_state_started))
    {
        ma_device_handle_backend_data_callback(webAudioDevice, out, NULL, (ma_uint32)frames);
    }
    else memset(out, 0, (size_t)frames*WEB_AUDIO_CHANNELS*sizeof(float));
}

// EOF
