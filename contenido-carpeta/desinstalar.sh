#!/bin/bash
# Detiene y quita «contenido-carpeta» de esta Mac. La carpeta y todo lo que tiene se quedan (nada se borra).
# Uso: bash ~/Documents/modular-mango/tools/contenido-carpeta/desinstalar.sh
LABEL="com.modularmango.contenido-carpeta"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
# The real content folder is `files/`, inside the program's folder: only the program's own files are removed.
APP="$HOME/Library/Application Support/contenido-carpeta"
rm -f "$APP/contenido_carpeta.py" "$APP/estado.json" "$APP/pasada.lock" "$APP/token.json"
echo "Detenido. La carpeta de contenido y el registro (~/Library/Logs/contenido-carpeta.log) se quedan."
