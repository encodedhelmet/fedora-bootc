FROM quay.io/fedora/fedora-bootc:45 AS builder

FROM quay.io/fedora-ostree-desktops/cosmic-atomic:45

COPY repos/brave-browser.repo /etc/yum.repos.d/brave-browser.repo

RUN rm /opt && mkdir /opt

RUN dnf install -y \
    brave-browser

RUN dnf remove -y \
    firefox \
    firefox-langpacks
