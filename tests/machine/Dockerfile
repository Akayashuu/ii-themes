FROM archlinux:latest

RUN pacman -Syu --noconfirm --needed \
        dbus diffutils fakeroot fontconfig git jq mesa procps-ng python python-dbus python-gobject rsync sway ttf-dejavu \
        kirigami qt6-5compat qt6-imageformats qt6-multimedia qt6-positioning \
        qt6-quicktimeline qt6-sensors qt6-svg qt6-virtualkeyboard qt6-wayland quickshell syntax-highlighting \
    && pacman -Scc --noconfirm \
    && printf 'en_US.UTF-8 UTF-8\nfr_FR.UTF-8 UTF-8\n' >/etc/locale.gen \
    && locale-gen \
    && setcap -r /usr/bin/sway \
    && git config --system --add safe.directory '*' \
    && useradd --create-home guest

USER guest
WORKDIR /home/guest
ARG SHELL_REVISION=main
RUN git clone --quiet https://github.com/end-4/dots-hyprland dots \
    && git -C dots checkout --quiet "$SHELL_REVISION" \
    && git -C dots submodule --quiet update --init --recursive \
    && mkdir -p .config/quickshell \
    && mv dots/dots/.config/quickshell/ii .config/quickshell/ii \
    && rm -rf dots
ENV LANG=en_US.UTF-8 LIBGL_ALWAYS_SOFTWARE=1 XDG_RUNTIME_DIR=/tmp
