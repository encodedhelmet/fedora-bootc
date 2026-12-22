ARG FEDORA_VERSION=45

FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION} AS builder

RUN dnf install -y \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

RUN dnf install -y \
        akmod-nvidia \
        kernel \
        kernel-devel && \
    kernel_version="$(rpm -q kernel-devel --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')" && \
    akmods --force --kernels "$kernel_version"

FROM quay.io/fedora-ostree-desktops/cosmic-atomic:${FEDORA_VERSION}

RUN rm /opt && mkdir /opt

COPY --from=builder /var/cache/akmods/nvidia/*.rpm /tmp/nvidia/
COPY files/00-nvidia.toml /usr/lib/bootc/kargs.d/00-nvidia.toml
COPY repos/brave-browser.repo /etc/yum.repos.d/brave-browser.repo

RUN dnf install -y \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm && \
    dnf clean all

RUN dnf install -y \
        /tmp/nvidia/*.rpm \
        xorg-x11-drv-nvidia \
        xorg-x11-drv-nvidia-cuda && \
    dnf clean all

RUN dnf swap -y --allowerasing ffmpeg-free ffmpeg && \
    dnf install -y \
        --setopt="install_weak_deps=False" \
        --exclude=PackageKit-gstreamer-plugin \
        @multimedia && \
    dnf install -y \
        intel-media-driver \
        libva-nvidia-driver && \
    dnf clean all

RUN dnf install -y \
        brave-browser && \
    dnf clean all

RUN dnf remove -y \
        firefox \
        firefox-langpacks && \
    dnf clean all

RUN rm -rf \
        /run/dnf \
        /tmp/nvidia \
        /var/cache/* \
        /var/lib/dnf/* \
        /var/log/*

RUN bootc container lint
