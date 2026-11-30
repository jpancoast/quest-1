#!/bin/sh

DNS_NAME="https://quest.jpancoast.dev"

for PATH in "/" "/aws" "/docker" "/loadbalanced" "/tls" "/secret_word"; do
    FULL="$DNS_NAME$PATH"
    echo "Querying $FULL ..."

    echo "RESULT:"

    /usr/bin/curl $FULL
    echo "=============================\n"
done