# Limitações Conhecidas — Cloud Link

- **Área de transferência em segundo plano no Android 10+:** por restrição do próprio Android, o envio automático em segundo plano requer ativar a **Depuração sem fio** (ou permissão elevada) uma única vez no app.
- **Apps bancários durante espelhamento:** aplicativos que bloqueiam captura de tela (`FLAG_SECURE`) exibem tela preta durante o espelhamento por segurança do Android.
- **Redes públicas/corporativas:** redes com isolamento de clientes podem bloquear descoberta local (mDNS); nesses casos, use cabo USB ou ative o modo remoto em Configurações.
