#!/bin/sh

if pstree -s $$ 2>/dev/null | grep -q 'login'; then

  # Use > /dev/null to hide output and paren to hide & output
  eval $(echo "export "$(dbus-launch | tr '\n' ' '))

  eval `ssh-agent` > /dev/null

  sleep 0.2
  
  openrc --user default
fi

command -v fastfetch > /dev/null 2>&1 && fastfetch
