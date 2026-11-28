# BioSaúde Farma · Projeto Cloud (LAB14)

One-page institucional da BioSaúde Farma (Case 3), publicada na AWS com dois ambientes e deploy automático.

| Ambiente | Branch | Servidor (EC2) | Endereço fixo (IP elástico) |
|---|---|---|---|
| Desenvolvimento | `dev` | `biosaude-dev` | http://100.60.33.138 |
| Produção | `prod` | `biosaude-prod` | http://52.200.227.65 |

## Como funciona

1. Alguém faz `push` na branch `dev` ou `prod`.
2. **CI** (GitHub Actions): valida o HTML e os scripts.
3. **CD**: cada servidor verifica o GitHub a cada 1 minuto (`deploy/publicar.sh` via systemd timer) e publica a versão nova da sua branch. O GitHub Actions confirma a publicação lendo `http://IP/version.txt` no IP elástico do ambiente.
4. O rodapé da página mostra `AMBIENTE · ID da instância · versão`.

Fluxo de trabalho: mudanças entram primeiro em `dev`; depois de conferidas, vão para `prod` por Pull Request (`dev` → `prod`).

Grupo: Jefferson José da Silva · Mateus de Alcantara Silva · Natália Bastazini Durães dos Santos · Yago Dias dos Santos.
