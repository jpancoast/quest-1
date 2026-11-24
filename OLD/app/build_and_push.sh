#!/bin/sh

#
#   I'm using podman on my mac to do docker,
#       and I have to add this alias to docker
#       so this script works
#
alias docker=/opt/homebrew/bin/podman

docker build -t jpancoast/rearc-quest .

docker push jpancoast/rearc-quest

#
#   Improvements:
#       Version the container
#
