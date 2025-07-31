#!/bin/bash

# Vérification de la présence d'OpenSSL
if ! command -v openssl &> /dev/null; then
    echo "OpenSSL est requis mais n'est pas installé. Veuillez installer OpenSSL et réessayer."
    exit 1
fi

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

# Installation de FRP Server
FRP_VERSION="0.45.0"
FRP_ARCHIVE="frp_${FRP_VERSION}_linux_amd64.tar.gz"
FRP_URL="https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/${FRP_ARCHIVE}"
INSTALL_DIR="/usr/local/bin"

# Vérification et création de l'utilisateur FRP
if ! id -u frp &> /dev/null; then
    echo "Création de l'utilisateur système 'frp'..."
    sudo useradd -r -s /usr/sbin/nologin frp
    if [[ $? -ne 0 ]]; then
        echo "Erreur lors de la création de l'utilisateur 'frp'."
        exit 1
    fi
fi

# Télécharger et installer FRP Server
echo "Téléchargement de FRP Server depuis $FRP_URL..."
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
sudo mv frp_${FRP_VERSION}_linux_amd64/frps $INSTALL_DIR/
if [[ $? -ne 0 ]]; then
    echo "Erreur lors du déplacement du binaire FRP Server."
    exit 1
fi

echo "Création du répertoire de configuration..."
sudo mkdir -p /etc/frp
sudo mv frp_${FRP_VERSION}_linux_amd64/frps.ini /etc/frp/frps.ini.sample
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

echo "FRP Server installé avec succès."

# Générer un token sécurisé
TOKEN=$(openssl rand -hex 16)

# Demander la plage de ports
read -p "Entrez la plage de ports autorisés (par défaut : 6000-6100) : " ALLOW_PORTS
ALLOW_PORTS=${ALLOW_PORTS:-6000-6100}

# Configurer le fichier de configuration
CONFIG_PATH="/etc/frp/frps.ini"
echo "Création du fichier de configuration pour FRP Server à $CONFIG_PATH..."
sudo tee $CONFIG_PATH > /dev/null <<EOL
[common]
bind_port = 7000
token = $TOKEN
dashboard_port = 7500
dashboard_user = admin
dashboard_pwd = password
log_file = /var/log/frps.log
log_level = info
allow_ports = $ALLOW_PORTS
EOL
if [[ $? -ne 0 ]]; then
    echo "Erreur lors de la création du fichier de configuration."
    exit 1
fi

sudo chmod 600 $CONFIG_PATH
echo "Fichier de configuration généré : $CONFIG_PATH"
cat $CONFIG_PATH

# Création du fichier de log et attribution des permissions
echo "Création du fichier de log..."
sudo touch /var/log/frps.log
sudo chown frp:frp /var/log/frps.log
sudo chmod 640 /var/log/frps.log

# Créer et activer le service systemd
echo "Création du service systemd pour FRP Server..."
sudo tee /etc/systemd/system/frps.service > /dev/null <<EOL
[Unit]
Description=FRP Server
After=network.target

[Service]
ExecStart=/usr/local/bin/frps -c /etc/frp/frps.ini
Restart=always
User=frp
Group=frp

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl enable frps
if [[ $? -ne 0 ]]; then
    echo "Erreur lors de la configuration du service systemd."
    exit 1
fi

echo "Service systemd pour FRP Server créé et activé avec succès."

# Demander si l'utilisateur souhaite démarrer FRP immédiatement
if yes_or_no "Souhaitez-vous démarrer FRP Server maintenant ?"; then
    echo "Démarrage de FRP Server..."
    sudo systemctl start frps
    if [[ $? -ne 0 ]]; then
        echo "Erreur lors du démarrage de FRP Server."
        exit 1
    fi
    echo "FRP Server démarré avec succès."
else
    echo "Vous pouvez démarrer FRP Server plus tard avec : sudo systemctl start frps"
fi

# Récupérer l'IP publique
PUBLIC_IP=$(curl -s ifconfig.me)

# Afficher le token, la plage de ports et l'IP publique
echo "Configuration terminée avec succès."
echo "Token sécurisé : $TOKEN"
echo "Plage de ports autorisés : $ALLOW_PORTS"
echo "Adresse IP publique : $PUBLIC_IP"
