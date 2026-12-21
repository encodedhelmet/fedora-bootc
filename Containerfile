FROM quay.io/fedora-ostree-desktops/cosmic-atomic:45

RUN dnf remove -y \
    firefox \
    firefox-langpacks
