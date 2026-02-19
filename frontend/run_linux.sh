#!/bin/bash
set -e

# Compile mock library if not exists
if [ ! -f linux/libmock_wayland.so ]; then
    echo "Compiling mock Wayland library..."
    clang -shared -fPIC -o linux/libmock_wayland.so linux/mock_wayland.c
fi

# Set LD_PRELOAD to use the mock library
export LD_PRELOAD=$(pwd)/linux/libmock_wayland.so

# Avoid "libtinfo.so.6: no version information available" noise if possible, but hard to suppress
# export TERM=xterm 

echo "Running Flutter app with mock Wayland symbols..."
flutter run -d linux
