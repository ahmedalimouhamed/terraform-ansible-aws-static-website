#!/bin/bash

set -e  # Stoppe le script en cas d'erreur

echo "=== Déploiement d'un site web statique ==="

# Vérification des prérequis
echo "1️⃣ Vérification des prérequis..."
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform n'est pas installé"; exit 1; }
command -v ansible >/dev/null 2>&1 || { echo "❌ Ansible n'est pas installé"; exit 1; }

# Déploiement Terraform
echo "2️⃣ Déploiement de l'infrastructure avec Terraform..."
cd terraform || { echo "❌ Dossier 'terraform' introuvable"; exit 1; }

terraform init -input=false
terraform apply -auto-approve

echo "✅ Infrastructure déployée avec succès."

# Récupération de l'adresse IP publique
echo "3️⃣ Récupération de l'IP publique du serveur..."
SERVER_IP=$(terraform output -json server_ip || true)

if [ -z "$SERVER_IP" ]; then
  echo "❌ Impossible de récupérer l'adresse IP. Vérifie la sortie Terraform ou ton output 'server_ip'."
  exit 1
fi

cd ..

# Génération du fichier d'inventory Ansible
echo "4️⃣ Génération du fichier d'inventory Ansible..."
mkdir -p ansible

cat > ansible/inventory.ini <<EOF
[web_server]
web-server ansible_host=${SERVER_IP} ansible_user=ubuntu ansible_ssh_private_key_file=../web_key.pem

[web_server:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

# Attente du démarrage de l'instance
echo "5️⃣ Attente du démarrage du serveur (20 secondes)..."
sleep 20

# Configuration via Ansible
echo "6️⃣ Configuration du serveur avec Ansible..."
cd ansible || exit

echo "🔍 Test de la connexion SSH..."
ansible web_server -m ping -i inventory.ini

echo "🚀 Déploiement du site web..."
ansible-playbook -i inventory.ini site-playbook.yml

cd ..

# Fin
echo ""
echo "✅ Déploiement terminé avec succès !"
echo ""
echo "🌐 Votre site web est accessible à : http://${SERVER_IP}"
echo "📄 Page de contact : http://${SERVER_IP}/contact.html"
echo ""
echo "🔗 URLs importantes :"
echo "  * Site principal : http://${SERVER_IP}"
echo "  * Page contact   : http://${SERVER_IP}/contact.html"
echo ""
echo "💻 Connexion SSH : ssh -i web_key.pem ubuntu@${SERVER_IP}"
echo ""
echo "Pour vérifier le serveur :"
echo "  curl -I http://${SERVER_IP}"
