#!/bin/bash

# Fonction pour demander une réponse oui/non
yes_or_no() {
    while true; do
        read -p "$1 [y/n]: " yn
        case $yn in
            [Yy]*) return 0 ;;
            [Nn]*) return 1 ;;
            *) echo "Veuillez répondre par y ou n." ;;
        esac
    done
}

# Installation de FRP Client
FRP_VERSION="0.45.0"
FRP_ARCHIVE="frp_${FRP_VERSION}_linux_amd64.tar.gz"
FRP_URL="https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/${FRP_ARCHIVE}"
INSTALL_DIR="/usr/local/bin"

# Télécharger et installer FRP Client
echo "Téléchargement de FRP Client depuis $FRP_URL..."
curl -LO $FRP_URL
if [[ $? -ne 0 ]]; then
    echo "Erreur lors du téléchargement de l'archive FRP. Vérifiez la connectivité réseau."
    exit 1
fi

echo "Extraction de l'archive..."
tar -xvzf $FRP_ARCHIVE
if [[ $? -ne 0 ]]; then
    echo "Erreur lors de l'extraction de l'archive."
    exit 1
fi

echo "Contenu de l'archive :"
ls frp_${FRP_VERSION}_linux_amd64

# Déplacer les fichiers nécessaires
sudo mv frp_${FRP_VERSION}_linux_amd64/frpc $INSTALL_DIR/
if [[ $? -ne 0 ]]; then
    echo "Erreur lors du déplacement du binaire FRP Client."
    exit 1
fi

echo "Création du répertoire de configuration..."
sudo mkdir -p /etc/frp
sudo mv frp_${FRP_VERSION}_linux_amd64/frpc.ini /etc/frp/frpc.ini.sample
if [[ $? -ne 0 ]]; then
    echo "Erreur lors du déplacement du fichier de configuration exemple."
    exit 1
fi

# Nettoyage
echo "Nettoyage des fichiers temporaires..."
rm -rf frp_${FRP_VERSION}_linux_amd64
rm -f $FRP_ARCHIVE
if [[ $? -ne 0 ]]; then
    echo "Erreur lors du nettoyage des fichiers temporaires."
    exit 1
fi

echo "FRP Client installé avec succès."

# Demander les informations de base
echo "Configuration du client FRP"
read -p "Entrez l'adresse IP ou le domaine du serveur FRP : " SERVER_IP
read -p "Entrez le token de connexion : " TOKEN

# Début du fichier de configuration
CONF="[common]\nserver_addr = $SERVER_IP\nserver_port = 7000\ntoken = $TOKEN\n\n"

# Demander si SSH doit être exposé
if yes_or_no "Souhaitez-vous exposer le service SSH ?"; then
    read -p "Entrez le port distant pour SSH (par défaut : 6000) : " SSH_PORT
    SSH_PORT=${SSH_PORT:-6000}
    CONF+="[ssh]\ntype = tcp\nlocal_ip = 127.0.0.1\nlocal_port = 22\nremote_port = $SSH_PORT\n\n"
    echo "Service SSH configuré pour le port distant $SSH_PORT."
fi

# Demander si HTTP doit être exposé
if yes_or_no "Souhaitez-vous exposer le service HTTP ?"; then
    read -p "Entrez le port distant pour HTTP (par défaut : 6001) : " HTTP_PORT
    HTTP_PORT=${HTTP_PORT:-6001}
    CONF+="[http]\ntype = tcp\nlocal_ip = 127.0.0.1\nlocal_port = 80\nremote_port = $HTTP_PORT\n\n"
    echo "Service HTTP configuré pour le port distant $HTTP_PORT."
fi

# Demander si HTTPS doit être exposé
if yes_or_no "Souhaitez-vous exposer le service HTTPS ?"; then
    read -p "Entrez le port distant pour HTTPS (par défaut : 6002) : " HTTPS_PORT
    HTTPS_PORT=${HTTPS_PORT:-6002}
    CONF+="[https]\ntype = tcp\nlocal_ip = 127.0.0.1\nlocal_port = 443\nremote_port = $HTTPS_PORT\n\n"
    echo "Service HTTPS configuré pour le port distant $HTTPS_PORT."
fi

# Écrire le fichier de configuration
CONFIG_PATH="/etc/frp/frpc.ini"
echo "Écriture de la configuration dans $CONFIG_PATH..."
echo -e "$CONF" | sudo tee $CONFIG_PATH > /dev/null
if [[ $? -ne 0 ]]; then
    echo "Erreur lors de l'écriture du fichier de configuration."
    exit 1
fi

echo "Fichier de configuration généré : $CONFIG_PATH"
cat $CONFIG_PATH

# Créer et activer le service systemd
echo "Création du service systemd pour FRP Client..."
sudo tee /etc/systemd/system/frpc.service > /dev/null <<EOL
[Unit]
Description=FRP Client
After=network.target

[Service]
ExecStart=/usr/local/bin/frpc -c /etc/frp/frpc.ini
Restart=always
User=nobody
Group=nogroup

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl enable frpc
if [[ $? -ne 0 ]]; then
    echo "Erreur lors de la configuration du service systemd."
    exit 1
fi

echo "Service systemd pour FRP Client créé et activé avec succès."

# Demander si l'utilisateur souhaite démarrer FRP immédiatement
if yes_or_no "Souhaitez-vous démarrer FRP Client maintenant ?"; then
    echo "Redémarrage de FRP Client..."
    sudo systemctl restart frpc
    if [[ $? -ne 0 ]]; then
        echo "Erreur lors du redémarrage de FRP Client."
        exit 1
    fi
    echo "FRP Client redémarré avec succès."
else
    echo "Vous pouvez démarrer FRP Client plus tard avec : sudo systemctl restart frpc"
fi
