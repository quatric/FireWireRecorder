/* Stand-in for decoder.c on Windows 9x, where ffmpeg cannot run: no preview, no sound, no MPEG-2 or x264, but the
 * DV stream still records to a .dv file as it comes off the tape. */
#include "decoder.h"

#include <stdio.h>

static decoder_t *none(char *err, int errlen)
{
    snprintf(err, (size_t)errlen, "ffmpeg does not run on Windows 9x");
    return NULL;
}

decoder_t *dec_start(const char *const *args, size_t chunk, dec_out_cb cb, void *user, char *err, int errlen)
{
    (void)args, (void)chunk, (void)cb, (void)user;
    return none(err, errlen);
}

decoder_t *dec_start_queue(const char *const *args, size_t chunk, dec_out_cb cb, void *user, size_t queue, char *err,
                           int errlen)
{
    (void)args, (void)chunk, (void)cb, (void)user, (void)queue;
    return none(err, errlen);
}

int dec_feed(decoder_t *d, const uint8_t *data, size_t len)
{
    (void)d, (void)data, (void)len;
    return -1;
}
uint64_t dec_dropped(decoder_t *d)
{
    (void)d;
    return 0;
}
int dec_finish(decoder_t *d)
{
    (void)d;
    return 0;
}
void dec_abort(decoder_t *d)
{
    (void)d;
}
void dec_stop(decoder_t *d)
{
    (void)d;
}
const char *dec_find_ffmpeg(void)
{
    return NULL;
}
