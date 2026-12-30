#!/bin/sh
sleep 300
while true; do
    /usr/bin/liquidnix check --session
    sleep 86400
done
