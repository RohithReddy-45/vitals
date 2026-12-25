# Everything needed to record the demo, away from any real home directory.
FROM debian:trixie-slim
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    ca-certificates curl ffmpeg fontconfig kitty libgl1-mesa-dri libglx-mesa0 procps python3 xdotool xvfb xz-utils >/dev/null \
 && mkdir -p /usr/share/fonts/nerd \
 && curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
    | tar -xJ -C /usr/share/fonts/nerd \
 && fc-cache -f
