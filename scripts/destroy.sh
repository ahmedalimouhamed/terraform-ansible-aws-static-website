#!/bin/bash
echo "=== Nettoyage de l'infrastructure ==="
cd terraform

echo "Destruction de l'infrastructure Terraform..."
terraform destroy -auto-approve

cd ..

echo "Nettoyage des fichiers locaux.."
rm -f web_key.pem
rm -f ansible/inventory.ini

echo "Nettoyage terminé"