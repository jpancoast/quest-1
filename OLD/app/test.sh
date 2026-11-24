#!/bin/sh

#
#   I'm using podman on my mac to do docker,
#       and I have to add this alias to docker
#       so this script works
#
alias docker=/opt/homebrew/bin/podman

docker run --rm --name rearc-quest -p 8978:3000 -d localhost/jpancoast/rearc-quest:latest
