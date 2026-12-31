ARG FEDORA_VERSION=rawhide

FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION} AS builder

RUN dnf install -y \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
#        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm && \
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm \
        dnf5-plugins && \
    dnf copr enable -y bieszczaders/kernel-cachyos && \
#    kernel_version="$(rpm -q kernel --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')" && \
    dnf install -y \
        akmod-nvidia \
        kernel-cachyos \
        kernel-cachyos-devel-matched && \
#        "kernel-devel-$kernel_version" && \
    kernel_version="$(rpm -q kernel-cachyos --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}')" && \
    akmods --force --kernels "$kernel_version" && \
    mkdir /rpms && \
    cp /var/cache/akmods/nvidia/*.rpm /rpms

FROM quay.io/fedora-ostree-desktops/cosmic-atomic:${FEDORA_VERSION}

COPY files/00-nvidia.toml /usr/lib/bootc/kargs.d/00-nvidia.toml
COPY repos/brave-browser.repo /etc/yum.repos.d/brave-browser.repo
COPY repos/claude-code.repo /etc/yum.repos.d/claude-code.repo

RUN --mount=type=bind,from=builder,src=/rpms,target=/rpms,ro \
    --mount=type=tmpfs,target=/var/log \
    rm -rf /opt && mkdir /opt && \
    dnf install -y \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm && \
    dnf copr enable -y bieszczaders/kernel-cachyos && \
    dnf copr enable -y bieszczaders/kernel-cachyos-addons && \
    dnf remove -y \
        zram-generator-defaults \
        systemd-oomd-defaults && \
    dnf install -y \
        cachyos-settings && \
    dnf install -y \
        kernel-cachyos && \
    dnf remove -y \
        kernel \
        kernel-core \
        kernel-modules \
        kernel-modules-core \
        kernel-modules-extra && \
    dnf install -y \
        /rpms/*.rpm \
        xorg-x11-drv-nvidia \
        xorg-x11-drv-nvidia-cuda && \
    dnf swap -y --allowerasing ffmpeg-free ffmpeg && \
    dnf install -y \
        --setopt="install_weak_deps=False" \
        --exclude=PackageKit-gstreamer-plugin \
        @multimedia && \
    dnf install -y \
        intel-media-driver \
        libva-nvidia-driver && \
    dnf install -y \
        fzf \
        gh \
        lazygit \
        ncdu \
        tmux \
        vim \
        zoxide \
    	zsh \
    	zsh-autosuggestions \
        zsh-syntax-highlighting && \
    dnf install -y \
        @virtualization && \
    dnf install -y \
        brave-browser \
        claude-code && \
    dnf remove -y \
        firefox \
        firefox-langpacks && \
    dnf clean all

RUN rm -rf \
        /boot/* \
        /boot/.[!.]* \
        /run/dnf \
        /tmp/* \
        /var/cache/* \
        /var/lib/dnf \
        /var/lib/rpm-state

RUN bootc container lint
