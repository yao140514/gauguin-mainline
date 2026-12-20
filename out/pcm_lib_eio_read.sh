#!/bin/bash
echo "=== pcm_lib.c 2010-2035 ==="
sed -n '2010,2035p' /home/yao14/gauguin/linux-7.3.7/sound/core/pcm_lib.c
echo "=== pcm_native.c 2235-2255 ==="
sed -n '2235,2255p' /home/yao14/gauguin/linux-7.3.7/sound/core/pcm_native.c
echo PCM_LIB_EIO_READ_DONE
