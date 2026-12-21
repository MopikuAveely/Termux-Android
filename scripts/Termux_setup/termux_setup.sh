#!/data/data/com.termux/files/usr/bin/bash
clear

# Update and install needed packages
# --- safer shell options (no -e so we can handle errors) ---
set -u
trap 'echo "Script terminated unexpectedly"; exit 1' ERR

# Helper: install with retries
install_with_retries() {
  local pkg="$1"
  local max_retries="${2:-3}"
  local attempt=1
  local sleep_secs=2

  while [ $attempt -le $max_retries ]; do
    echo -e "\e[0;32mInstalling: $pkg (attempt $attempt/$max_retries)\e[0m"
    if pkg install -y "$pkg"; then
      echo -e "\e[0;32mInstalled: $pkg\e[0m"
      return 0
    else
      echo -e "\e[0;33mFailed to install: $pkg (attempt $attempt)\e[0m"
      # try updating package lists on first failure
      if [ $attempt -eq 1 ]; then
        echo -e "\e[0;33mRunning 'pkg update' and retrying...\e[0m"
        pkg update -y || true
      fi
      sleep $sleep_secs
      sleep_secs=$((sleep_secs * 2))
      attempt=$((attempt + 1))
    fi
  done

  # If we reach here, all attempts failed
  echo "$pkg" >> ~/termux_install_failed.txt
  return 1
}

# Update once first (best-effort)
echo -e "\e[0;32mUpdating package lists...\e[0m"
pkg update && pkg upgrade -y

# Packages to install (one by one)
PACKAGES=(
  tur-repo
  x11-repo
  termux-x11-nightly
  pulseaudio
  wget
  git
  dialog
  vlc-qt
  firefox
  xfce4-taskmanager
  vim
  vulkan-loader
  mesa
  virglrenderer-android
)

echo -e "\e[0;32mInstalling required packages...\e[0m"
for p in "${PACKAGES[@]}"; do
  install_with_retries "$p" 3
done

if [ -f ~/termux_install_failed.txt ]; then
  echo
  echo -e "\e[0;31mSome packages failed to install:\e[0m"
  cat ~/termux_install_failed.txt
  echo -e "\e[0;33mYou can try to install the packages manually with 'pkg i packages_name'.\e[0m"
  echo -e "\e[0;31mStop the script because some packages fails to install.\e[0m"
  echo "Rerun the script with executing: ./termux_setup.sh"
  rm -rf ~/termux_install_failed.txt
  exit 1
fi

# Make .scripts directory in user's home directory
mkdir -p ~/.scripts/

# Desktop environment selection
desktop="true"
show_menu() {
    CHOICE=$(dialog --clear \
                --title "SELECT YOUR DESKTOP ENVIRONMENT" \
                --menu "It's touch screen, or you can use arrow bottons on your external key bar to select. Enter to confirm." \
                11 45 2 \
                1 "XFCE4" \
                2 "KDE Plasma" \
                --stdout)

    case $CHOICE in
        1)
            clear
            PACKAGES=(
              xfce4
			  ristretto
            )
            script1="https://raw.githubusercontent.com/MopikuAveely/Termux-Android/refs/heads/main/scripts/Termux_setup/startxfce4_termux.sh"
            script2="startxfce4_termux.sh"
            ln -sf ~/.scripts/startxfce4_termux.sh ~/.D
            ;;
        2)
            clear
            PACKAGES=(
              plasma-desktop
              dolphin
              konsole
              gwenview
              ark
            )
            script1="https://raw.githubusercontent.com/MopikuAveely/Termux-Android/refs/heads/main/scripts/Termux_setup/startkde_termux.sh"
            script2="startkde_termux.sh"
            ln -sf ~/.scripts/startkde_termux.sh ~/.D
            ;;
		*)
			clear
			PACKAGES=(
			  ristretto
			  xfwm4
			  thunar
			  thunar-archive-plugin
			)
			desktop="false"
    esac
}

show_menu

if [ "$desktop" = "false" ]; then
  echo -e "\e[0;33mNo desktop selected.\e[0m"
  else
    echo -e "\e[0;32mInstalling desktop environment...\e[0m"
fi

for p in "${PACKAGES[@]}"; do
  install_with_retries "$p" 3
done

if [ -f ~/termux_install_failed.txt ]; then
  echo
  echo -e "\e[0;31mSome packages failed to install:\e[0m"
  cat ~/termux_install_failed.txt
  echo -e "\e[0;33mYou can try to install the packages manually with 'pkg i packages_name'.\e[0m"
  echo -e "\e[0;31mStop the script because some packages fails to install.\e[0m"
  echo "Rerun the script with executing: ./termux_setup.sh"
  rm -rf ~/termux_install_failed.txt
  exit 1
fi

# Download script launcher from Aveely's repository
if [ ! -f ~/.scripts/$script2 ]; then
  echo -e "\e[0;32mDownloading script launcher from Aveely's repo\e[0m"
  wget -P ~/.scripts $script1
  chmod +x ~/.scripts/$script2
  if [ ! -f ~/.scripts/$script2 ]; then
    echo -e "\e[0;31mStop the script because the script launcher failed to download.\e[0m"
    echo "Rerun the script with executing: ./termux_setup.sh"
    exit 1
  fi
fi

# Backup user's files .bashrc and .bash_profile to make the new files configuration
if [ -f ~/.bashrc ] && [ ! -f ~/.bashrc_backup ]; then
  cp -p ~/.bashrc ~/.bashrc_backup
fi

if [ -f ~/.bash_profile ] && [ ! -f ~/.bash_profile_backup ]; then
  cp -p ~/.bash_profile ~/.bash_profile_backup
fi

# Make the boot dialog if user have two scripts launcher
if [ -f ~/.scripts/startxfce4_termux.sh ] && [ -f ~/.scripts/startkde_termux.sh ] && [ ! -f ~/.scripts/boot_menu.sh ]; then
  cat << 'EOF' > ~/.scripts/boot_menu.sh
  #!/data/data/com.termux/files/usr/bin/bash

  show_menu() {
      CHOICE=$(dialog --clear \
                 --title "TERMUX BOOTING MENU" \
                  --menu "Choose one of them." \
                  9 43 2 \
                  1 "Termux Plasma Desktop (native)" \
                  2 "Termux XFCE4 Desktop (Native)" \
                  --stdout)
  
      case $CHOICE in
          1)
              clear
              echo "Starting Arch KDE Plasma..."
	            echo
              ~/.scripts/startkde_termux.sh
              ;;
          2)
              clear
              echo "Starting Termux XFCE4..."
	            echo
              ~/.scripts/startxfce4_termux.sh
              ;;
          *)
              clear
              ;;
      esac
  }

  show_menu
EOF

  chmod +x ~/.scripts/boot_menu.sh
  ln -sf ~/.scripts/boot_menu.sh ~/.D
fi

# Make script for running command / app inside X11 server without DE
if [ ! -f ~/.scripts/start_x11.sh ]; then
  cat << 'EOF' > ~/.scripts/start_x11.sh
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
EOF
  chmod +x ~/.scripts/start_x11.sh
fi

# Modify .bashrc and create .bash_profile
echo
echo 'Modifying file .bashrc and creating .bash_profile...'

# .bashrc
cat << 'EOF' > ~/.bashrc
# Script shortcuts.
alias xfceD="~/.scripts/startxfce4_termux.sh &"
alias kdeD="~/.scripts/startkde_termux.sh &"
alias Xorg11="~/.scripts/start_x11.sh"

# Command shortcuts.
alias slist="du -ah --max-depth=1"
alias killx11='echo "Killing Xorg11..." && kill -9 $(pgrep -f "termux.x11") 2>/dev/null'
EOF

# .bash_profile
cat << 'EOF' > ~/.bash_profile
# Login desktop confirmation.
if [ -f ~/.D ]; then
  echo
  read -p "Login desktop? (y/N): " -n 1 -r
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    clear
    echo "Entering desktop mode..."
    ~/.D
  fi
fi
clear

# Calling .bashrc if the file exists.
if [ -f ~/.bashrc ]; then
  source ~/.bashrc
fi
EOF

# Setup storage.
if [ ! -d ~/storage ]; then
  echo
  echo -e "\e[0;33mTHIS IS OPTIONAL.\e[0m"
  echo -e "\e[0;32mIf you want to link your device storage, please give the app permission to access your file.\e[0m"
  echo -e "\e[0;32mYou can setup it anytime with executing: 'termux-setup-storage'\e[0m"
  echo
  read -p "Link your device storage? (y/N): " -n 1 -r
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo
    echo "Linking..."
    termux-setup-storage
    else
      echo
      echo "Skip."
    fi
fi

echo
echo -e "\e[0;32mSetup completed!\e[0m"
echo -e "\e[0;32mPlease login-out and login-in to apply the change.\e[0m"
echo -e "\e[0;32m(Press: CTRL + D)\e[0m"

exit 0
