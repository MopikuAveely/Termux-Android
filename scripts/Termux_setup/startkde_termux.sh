#!/data/data/com.termux/files/usr/bin/bash
# Srcipt by: DroidMaster. Modified by: Mopiku.

# Kill open X11, graphical server, and PulseAudio processes
kill -9 $(pgrep -f "termux.x11") 2>/dev/null
if pgrep -f pulseaudio >/dev/null; then
  pkill -f pulseaudio
fi

if pgrep -f virgl_test_server_android >/dev/null; then
  pkill -f virgl_test_server_android
fi

# Enable PulseAudio over Network
pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1

# Starting graphical server (Vulkan)
virgl_test_server_android &

# Prepare termux-x11 session
export XDG_RUNTIME_DIR=${TMPDIR}
termux-x11 :0 >/dev/null &

# Wait a bit until termux-x11 gets started.
sleep 1

# Launch Termux X11 main activity
am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity > /dev/null 2>&1
sleep 1

# Set audio server
export 'PULSE_SERVER=127.0.0.1'

# Run KDE Plasma Desktop
env DISPLAY=:0 GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0 dbus-launch --exit-with-session startplasma-x11 > /dev/null 2>&1
sleep 2
clear

# End script processes
pkill -f termux-x11
pkill -f virgl_test_server_android
pkill -f pulseaudio
am force-stop com.termux.x11 > /dev/null 2>&1

exit 0
