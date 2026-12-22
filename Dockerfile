FROM ghcr.io/little-sparkleeesss/win11-fonts:ltsc-zh-cn AS win11-fonts

FROM quay.io/fedora/fedora:45

USER root

COPY --from=win11-fonts /fonts/*.ttf /fonts/*.ttc /fonts/*.fon /usr/share/fonts/win11/
RUN dnf -y --setopt=install_weak_deps=False install fontconfig \
    && fc-cache -f /usr/share/fonts/win11 \
    && dnf clean all

RUN printf '%s\n' \
        '[lizardbyte-stable]' \
        'name=lizardbyte-stable' \
        'baseurl=https://dl.cloudsmith.io/public/lizardbyte/stable/rpm/fedora/44/$basearch' \
        'enabled=1' \
        'gpgcheck=1' \
        'repo_gpgcheck=1' \
        'gpgkey=https://dl.cloudsmith.io/public/lizardbyte/stable/gpg.04C871E8D308324E.key' \
        'sslverify=1' \
        > /etc/yum.repos.d/lizardbyte.repo \
    && curl -fL --retry 5 --retry-all-errors -o /tmp/rpmfusion-free-release.rpm \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
    && curl -fL --retry 5 --retry-all-errors -o /tmp/rpmfusion-nonfree-release.rpm \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm" \
    && dnf -y install /tmp/rpmfusion-free-release.rpm /tmp/rpmfusion-nonfree-release.rpm \
    && dnf clean all \
    && rm -f /tmp/rpmfusion-free-release.rpm /tmp/rpmfusion-nonfree-release.rpm

RUN dnf -y --setopt=install_weak_deps=False install \
        wine wine-mono wine-dxvk wine-desktop winetricks cabextract \
    && dnf clean all

RUN dnf -y install steam \
    && dnf clean all

RUN dnf -y --setopt=install_weak_deps=False install \
        curl \
        sway foot dejavu-sans-fonts dejavu-sans-mono-fonts \
        waybar fuzzel thunar adwaita-icon-theme xdg-user-dirs \
        dbus-daemon dbus-tools wl-clipboard \
        pipewire pipewire-pulseaudio wireplumber \
        glibc-all-langpacks \
        google-noto-sans-cjk-fonts google-noto-sans-cjk-vf-fonts \
        google-noto-sans-mono-cjk-vf-fonts \
        google-noto-serif-cjk-fonts google-noto-serif-cjk-vf-fonts \
    && dnf clean all

RUN dnf -y --setopt=install_weak_deps=False install Sunshine \
    && dnf clean all

RUN mkdir -p /usr/lib64/gbm \
    && ln -sf ../libnvidia-allocator.so.1 /usr/lib64/gbm/nvidia-drm_gbm.so

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY sway.conf /etc/sunshine/sway.conf
COPY fuzzel.ini /etc/sunshine/fuzzel.ini
COPY waybar/ /etc/sunshine/waybar/

RUN chmod 0755 /usr/local/bin/entrypoint.sh \
    && setcap -r /usr/bin/sway

RUN useradd -m -u 1000 -U -s /bin/bash user \
    && usermod -aG video,render,input user

USER user
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
