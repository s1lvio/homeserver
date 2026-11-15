#!/bin/bash

# Encerra o script imediatamente se algum comando falhar
set -e

# Variáveis definidas
ADMIN_USER="admin"
SERVER_IP="192.168.1.100"

# Garante que o script está sendo executado como root ou via sudo
if [ "$EUID" -ne 0 ]; then
  echo "Erro: Execute este script utilizando sudo (ex: sudo ./instalar_nextcloud.sh)"
  exit 1
fi

echo "========================================================"
echo "  Configuração Automatizada - Nextcloud & Firewall UFW  "
echo "========================================================"

# Solicita a senha de forma oculta e exige confirmação
while true; do
    read -s -p "Digite a senha para o usuário '$ADMIN_USER': " ADMIN_PASS
    echo ""
    read -s -p "Confirme a senha: " ADMIN_PASS_CONFIRM
    echo ""
    
    if [ -z "$ADMIN_PASS" ]; then
        echo "A senha não pode ficar em branco. Tente novamente."
    elif [ "$ADMIN_PASS" = "$ADMIN_PASS_CONFIRM" ]; then
        break
    else
        echo "As senhas não coincidem. Tente novamente."
    fi
done

echo ""
echo "[1/5] Instalando o Nextcloud via Snap..."
snap install nextcloud

echo "[2/5] Configurando o usuário administrador ($ADMIN_USER)..."
nextcloud.manual-install "$ADMIN_USER" "$ADMIN_PASS"

# Limpa as variáveis de senha da memória por segurança
unset ADMIN_PASS
unset ADMIN_PASS_CONFIRM

echo "[3/5] Adicionando o IP $SERVER_IP aos domínios confiáveis..."
nextcloud.occ config:system:set trusted_domains 1 --value="$SERVER_IP"
echo "Domínios confiáveis ativos:"
nextcloud.occ config:system:get trusted_domains

echo "[4/5] Ativando criptografia HTTPS (certificado autoassinado)..."
nextcloud.enable-https self-signed

echo "[5/5] Configurando e ativando o Firewall UFW..."
ufw allow ssh
ufw allow https
ufw --force enable

echo ""
echo "========================================================"
echo "  Instalação concluída com sucesso!                     "
echo "  Acesse no navegador: https://$SERVER_IP               "
echo "========================================================"