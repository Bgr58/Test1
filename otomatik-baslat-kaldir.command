#!/bin/bash
# Otomatik başlatmayı kaldırır ve arka plandaki aracı durdurur.
LABEL="com.mactahmin.server"
launchctl bootout "gui/$(id -u)/$LABEL" >/dev/null 2>&1 || launchctl unload "$HOME/Library/LaunchAgents/$LABEL.plist" >/dev/null 2>&1
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
echo "Otomatik başlatma kaldırıldı ve arka plandaki araç durduruldu."
read -r -p "Kapatmak için Enter'a bas..." _
