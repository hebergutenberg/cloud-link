# Política de Segurança — Cloud Link

O **Cloud Link** prioriza a segurança e a privacidade local-first de ponta a ponta.

## Arquitetura de segurança
- **Criptografia ponta a ponta (TLS 1.3 + QUIC)** com chaves `Ed25519` geradas localmente em cada dispositivo.
- **Zero telemetria:** nenhum dado pessoal, arquivo ou relatório é enviado sem sua ação explícita.
- **Atualizações assinadas:** todas as atualizações automáticas são verificadas por `SHA-256`, `Ed25519` e `ML-DSA-65`.

## Como reportar vulnerabilidades
Caso encontre qualquer falha de segurança, abra um reporte privado em:
https://github.com/hebergutenberg/cloud-link/security/advisories/new
