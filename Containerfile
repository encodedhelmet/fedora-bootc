FROM quay.io/fedora/fedora-bootc:45 AS builder
RUN dnf install -y \
    https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
    https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

RUN dnf install -y \
    akmod-nvidia \
    kernel \
    kernel-devel && \
    kernel_version="$(rpm -q kernel-devel --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')" && \
    akmods --force --kernels "$kernel_version"

FROM quay.io/fedora-ostree-desktops/cosmic-atomic:45

RUN rm /opt && mkdir /opt

RUN dnf install -y \
    https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
    https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

COPY repos/brave-browser.repo /etc/yum.repos.d/brave-browser.repo

COPY --from=builder /var/cache/akmods/nvidia/*.rpm /tmp/

RUN dnf install -y \
    /tmp/*.rpm \
    xorg-x11-drv-nvidia \
    xorg-x11-drv-nvidia-cuda

COPY files/00-nvidia.toml /usr/lib/bootc/kargs.d/00-nvidia.toml

RUN dnf install -y \
    brave-browser

RUN dnf remove -y \
    firefox \
    firefox-langpacks
