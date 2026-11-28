#!/bin/bash
# Busca a branch do ambiente no GitHub e, se o código mudou, publica no Apache.
# O rodapé da página mostra AMBIENTE · ID da instância · versão (commit).
set -e
AMBIENTE=$(cat /opt/biosaude-ambiente)
cd /opt/biosaude
ANTES=$(git rev-parse HEAD)
git fetch --quiet origin "$AMBIENTE"
git reset --quiet --hard "origin/$AMBIENTE"
DEPOIS=$(git rev-parse HEAD)

if [ "$ANTES" = "$DEPOIS" ] && [ "$1" != "--forcar" ]; then
  exit 0   # nada novo
fi

TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
VERSAO=$(git rev-parse --short HEAD)
ROTULO="${AMBIENTE^^} · $IID · versão $VERSAO"

sed "s|const INSTANCE_LABEL = \"web-srv-01\";|const INSTANCE_LABEL = \"$ROTULO\";|" site/index.html > /var/www/html/index.html
git rev-parse HEAD > /var/www/html/version.txt
echo "$AMBIENTE" > /var/www/html/ambiente.txt
logger "biosaude-deploy: publicou $AMBIENTE versão $VERSAO"
