#!/bin/bash
# Drives Cineo on a jailbroken iPhone over SSH (host alias "iphone-root", TrollStore installed).
#
#   phone.sh install <Cineo.ipa>   copy the IPA over and install it with TrollStore's helper
#   phone.sh container             print the app's data container
#   phone.sh open <tab?>           open Cineo (optionally a tab: home|charge|trips|health|remote)
#   phone.sh shot <name> [secs]    screenshot the whole screen to ./shots/<name>.png (phone unlocked)
set -u
SSH="${CINEO_SSH:-ssh -o BatchMode=yes -o ConnectTimeout=12 -o ServerAliveInterval=15 ${CINEO_PHONE:-iphone-root}}"
BID=com.cobradarsh.cineo
ROOT="${CINEO_ROOT-/rootfs}"
OUT="${CINEO_SHOTS:-./shots}"

container() {
    $SSH "grep -l -a $BID $ROOT/var/mobile/Containers/Data/Application/*/.com.apple.mobile_container_manager.metadata.plist 2>/dev/null | head -1 | sed 's#/\.com\.apple\.mobile_container_manager\.metadata\.plist##'"
}

case "${1:-}" in
    install)
        [ -f "${2:-}" ] || { echo "usage: phone.sh install <Cineo.ipa>"; exit 2; }
        $SSH "cat > $ROOT/var/tmp/Cineo.ipa" < "$2" || exit 1
        $SSH "HELPER=\$(ls -d $ROOT/var/containers/Bundle/Application/*/TrollStore.app/trollstorehelper | head -1); \
              \"\$HELPER\" install /var/tmp/Cineo.ipa 2>&1 | tail -2; echo helper-exit=\$?; \
              rm -f $ROOT/var/tmp/Cineo.ipa; ls -d $ROOT/var/containers/Bundle/Application/*/Cineo.app"
        ;;
    container) container ;;
    open)
        T="${2:-}"
        if [ -n "$T" ]; then $SSH "uiopen 'cineo://$T'; echo uiopen-exit=\$?";
        else $SSH "uiopen 'cineo://home'; echo uiopen-exit=\$?"; fi
        ;;
    shot)
        [ -n "${2:-}" ] || { echo "usage: phone.sh shot <name> [seconds]"; exit 2; }
        mkdir -p "$OUT"; sleep "${3:-2}"
        # sbscreenshot / screenshot helpers vary by jailbreak; try the common ones
        $SSH "which sbscreenshot >/dev/null 2>&1 && sbscreenshot /tmp/cineo-shot.png || screenshot /tmp/cineo-shot.png" >/dev/null 2>&1
        $SSH "cat /tmp/cineo-shot.png" > "$OUT/$2.png" 2>/dev/null
        [ -s "$OUT/$2.png" ] && ls -la "$OUT/$2.png" || echo "no screenshot tool on the phone; capture manually"
        ;;
    *) sed -n '2,8p' "$0"; exit 2 ;;
esac
