#!/bin/sh
set -eu
/usr/bin/install -d -m 0755 -o greeter -g greeter /run/liquidnix
exec /usr/bin/greetd --config /usr/share/liquidnix/login/greetd.toml
