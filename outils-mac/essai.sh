#!/bin/bash
# Vérifie le FreeRDP compilé : deux architectures, seulement les bibliothèques de macOS, options attendues, appel d'un serveur muet.
set -euo pipefail
P="$1/sdl-freerdp"; uname -m; sw_vers -productVersion
lipo "$P" -verify_arch x86_64 arm64
if otool -L "$P" | tail -n +2 | grep -vE '^\s+(/usr/lib|/System/Library)/|architecture'; then echo "bibliothèque étrangère à macOS"; exit 1; fi
"$P" --version || true
"$P" /help > aide.txt 2>&1 || true
grep -q "args-from" aide.txt; grep -iE "files-to|floatbar|dynamic-resolution|/sound" aide.txt | head
cat > serveur.py <<'P'
import socket
s = socket.socket(); s.bind(("127.0.0.1", 33890)); s.listen(1); s.settimeout(40)
c, _ = s.accept(); print("appel recu :", c.recv(64)[:4].hex()); c.close()
P
python3 serveur.py & S=$!
sleep 1
printf '/v:127.0.0.1:33890\n/u:moi\n/p:secret\n/cert:tofu\n/size:800x600\n+clipboard\n/sound\n' | ( "$P" /args-from:stdin > journal.txt 2>&1 & F=$!; sleep 25; kill $F 2>/dev/null || true )
tail -15 journal.txt
wait $S
