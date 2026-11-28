#!/bin/bash
# BioSaúde Farma - bootstrap da instância (user-data, Amazon Linux 2023)
# Uso no user-data:  AMBIENTE=dev  (ou prod)  e depois este script.
# Instala Apache e Git, clona o repositório e liga o "puxador" automático:
# a cada 1 minuto a instância busca a branch do seu ambiente e publica se houver mudança.
set -e
AMBIENTE="${AMBIENTE:-dev}"
REPO="https://github.com/MateusAlcantara13/biosaude-farma-cloud.git"

dnf install -y httpd git
systemctl enable --now httpd

git clone --branch "$AMBIENTE" "$REPO" /opt/biosaude
echo "$AMBIENTE" > /opt/biosaude-ambiente

cat > /etc/systemd/system/biosaude-deploy.service <<EOF
[Unit]
Description=BioSaude - publica a branch do ambiente
[Service]
Type=oneshot
ExecStart=/bin/bash /opt/biosaude/deploy/publicar.sh
EOF
cat > /etc/systemd/system/biosaude-deploy.timer <<EOF
[Unit]
Description=BioSaude - verifica o GitHub a cada 1 minuto
[Timer]
OnBootSec=10s
OnUnitActiveSec=60s
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
/bin/bash /opt/biosaude/deploy/publicar.sh --forcar
systemctl enable --now biosaude-deploy.timer
