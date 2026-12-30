FROM python:3.12-alpine
RUN apk add --no-cache bash bash-completion vim nano kubectl curl jq yq less coreutils bind-tools helm && adduser -D -s /bin/bash candidate
COPY bridge.py /opt/bridge.py
COPY bashrc /etc/cka-bashrc
USER candidate
WORKDIR /home/candidate
ENV TERM=xterm-256color LANG=C.UTF-8 EDITOR=vim
CMD ["sleep","infinity"]
