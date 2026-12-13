# Privacidade e Segurança — Cloud Link

O **Cloud Link** foi projetado com privacidade como regra principal:

- **Sem conta e sem nuvem:** seus arquivos, mensagens, notificações, fotos e área de transferência nunca passam por servidores de terceiros na rede local.
- **Zero telemetria:** não há analytics, rastreadores, contagem diária anônima ou envio automático de relatórios de erro para servidores externos.
- **Criptografia ponta a ponta (TLS 1.3 + QUIC):** cada dispositivo gera seu próprio par de chaves `Ed25519`. O pareamento autentica a identidade exata de cada aparelho.
- **Rede local e USB:** na mesma rede Wi-Fi ou via cabo USB, a conexão é 100% direta entre seus dispositivos.
- **Modo fora de casa (opcional):** caso você ative a conexão usando dados móveis, o túnel de relay apenas encaminha pacotes já criptografados ponta a ponta — nenhum conteúdo pode ser lido no caminho.
- **Atualizações verificadas:** cada atualização baixada de `hebergutenberg/cloud-link` tem seu hash `SHA-256` e assinatura criptográfica dupla (`Ed25519` + `ML-DSA-65`) validados antes de instalar.
