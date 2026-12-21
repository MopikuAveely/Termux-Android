#!/data/data/com.termux/files/usr/bin/bash

echo
echo "Type command to run on X11."
echo

# Get user input
read -r -p "command / app: >> " line
cmd="${line%% *}"

if [ "$line" = "exit" ] || [[ -z "$cmd" ]] || ! command -v "$cmd" >/dev/null 2>&1; then
  echo "abort."
  exit 1
fi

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

# Prepare termux-x11 session
export XDG_RUNTIME_DIR=${TMPDIR}
termux-x11 :0 &
sleep 2

# Launch Termux X11 main activity
am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity
sleep 2

# Set audio server
export 'PULSE_SERVER=127.0.0.1'

# Start graphical server
virgl_test_server_android >/dev/null &

# Export display on port: 0 Launch DBus and WM
env GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0 DISPLAY=:0 dbus-launch --exit-with-session xfwm4 &

# Run command on port: 0
export DISPLAY=:0 >/dev/null
GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0 $line

# End script processes
pkill -f termux-x11
pkill -f virgl_test_server_android
pkill -f pulseaudio
am force-stop com.termux.x11 > /dev/null 2>&1

exit 0
