# Termux-Android

Termux is a Linux terminal environment, you can connect server with SSH, programing using Nano, Vim, and any terminal-based apps.

Working on desktop environment: coding with VS Code, LibreOffice for office work, and other applications (note that not all applications support Termux.)

For the desktop, i recommend you to use XFCE4, also you can choose KDE Plasma as your main desktop, but, KDE Plasma is heavier than XFCE4, or none of them.

(OPTIONAL) running Arch Linux ARM64 PRoot with KDE Plasma or XFCE4 desktop, (I only know two DE installation for Arch Linux.) or other Linux Distros on proot-distro for many apps support compared to Termux native.

This setup automatically installing some apps likes;
* Firefox: for the browser
* VLC (vlc-qt): for audio and video player
* xfce4-taskmanager: just like the name
* Vim: a terminal-based text editor

This will be installing some extra apps adapting user's choice desktop

See the script [here](scripts/Termux_setup/termux_setup.sh)

All of scripts launcher have GPU acceleration for the smooth user interface experience. you can see or modify them in "~/.scripts" directory.

### You can visit the official [DroidMaster repository](https://github.com/LinuxDroidMaster/Termux-Desktops?tab=readme-ov-file) for more installation details and information.
<br>
<br>

## Requirement:
* 5 GiB of free storage.
* Termux F-Droid or GitHub version. (not from Play Store.)
* Termux:X11 for graphical user interface.

<br>
<br>

# 📚 Index
* 🏁 [First steps](#first-steps)
* 💻 [Setup with script](#setup-termux)
* 📋 [Shortcut list](#shortcuts-menu)

<br>
<br>

---
<br>


# Termux Environment Preview

| XFCE4 | KDE Plasma |
|---------------------------------------------|---------------------------------------------|
| <img src="/Documentation/images/XFCE_Desk_Preview.jpg"/> | <img src="/Documentation/images/Plasma_Desk_Preview.jpg"/> |


---
<br>
<br>


# 🏁 First <a name=first-steps></a>
you need to install:

* [Termux F-Droid](https://f-droid.org/packages/com.termux) (not the beta version.)
* [Termux:X11](https://github.com/termux/termux-x11/releases/tag/nightly) apk.

in order for a full Linux desktop.

⚠️ Do not install Termux from Play Store!

<br>

Update package and install wget:

```
pkg update && pkg install wget
```

<br>
<br>

---
<br>

# 💻 Setup Termux and the desktop using script<a name=setup-termux></a>
Download the script, give it permission, and execute it:
```
wget https://raw.githubusercontent.com/MopikuAveely/Termux-Android/refs/heads/main/scripts/Termux_setup/termux_setup.sh && chmod +x termux_setup.sh && ./termux_setup.sh
```
If the script stop with errors, check and rerun it:
```
./termux_setup.sh
```
After finished, to apply the change, please login-out and login-in.
* press (CTRL + D) to logout.

<br>
<br>

---
<br>

# 📋 Shortcuts menu<a name=shortcuts-menu>
<table>
  <thead>
    <tr>
      <th scope="col" colspan="6">Execute it on your Termux</th>
    </tr>
    <tr>
        <th scope="col">Shortcuts:</th>
        <th scope="col">Information:</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>xfceD</td>
      <td>To start XFCE4 desktop.</td>
    </tr>
    <tr>
      <td>kdeD</td>
      <td>To start KDE Plasma desktop.</td>
    </tr>
    <tr>
      <td>Xorg11</td>
      <td>For running command or app inside X11 (no DE.)</td>
    </tr>
    <tr>
      <td>killx11</td>
      <td>To force-close X11 server. </td>
    </tr>
  </tbody>
<table>

⚠️ Shortcut 'killx11' can potentially damages your application's data if there still running on X11. If you want to exit from a desktop session, just look a logout botton from the desktop to exit instead.

Don't run multiple desktop launchers at the same time, it's just like 'killx11' that force-close X11 server to make the new one.
  
<br>
<br>

---
<br>

# 4🛠 "REPOSITORY STILL IN PROGRESS"
