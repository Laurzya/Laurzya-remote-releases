# Laurzya Remote

Bureau à distance (RDP) de la gamme [Laurzya](https://laurzya.com) : connexion à tes PC Windows,
copier-coller de texte, d'images et de fichiers dans les deux sens. Debian et Fedora (X11), Windows.

Dernière version : **3.5.2** (français, English, español). L'application se met ensuite à jour toute seule.

**Debian / Laurzya Linux**
```
wget https://raw.githubusercontent.com/Laurzya/Laurzya-remote-releases/main/laurzya-remote_latest_amd64.deb
sudo apt install ./laurzya-remote_latest_amd64.deb
```

**Fedora**
```
wget https://raw.githubusercontent.com/Laurzya/Laurzya-remote-releases/main/laurzya-remote-latest.x86_64.rpm
sudo dnf install ./laurzya-remote-latest.x86_64.rpm
```

**Windows 10 et 11**
[Télécharger l'installateur](https://raw.githubusercontent.com/Laurzya/Laurzya-remote-releases/main/laurzya-remote_latest_x64-setup.exe) et l'ouvrir. Il n'est pas signé :
si Windows affiche « Windows a protégé votre ordinateur », cliquer sur « Informations complémentaires », puis « Exécuter quand même ».

Moteur de connexion : FreeRDP 3, installé automatiquement (sous Windows : Connexion Bureau à distance, déjà présente). © 2026 Laurzya.
