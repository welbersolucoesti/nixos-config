# COSMIC

[Projeto](../../README.md) · [Índice dos perfis](../README.md#ambientes-gráficos)

O perfil `"desktop": "cosmic"` usa o módulo nativo do NixOS 26.11. A sessão `cosmic` roda com COSMIC Compositor em Wayland e usa XWayland para aplicativos X11. O COSMIC Greeter inicia a sessão por meio do greetd. O painel, o dock, os applets, o mosaico e a disposição inicial das janelas seguem os padrões da COSMIC. O tema escuro usa a paleta nativa em uma conta nova. Os ícones e o cursor vêm dos pacotes e padrões escolhidos pelo módulo NixOS da COSMIC. [Módulo do Noir](../../core/desktops/cosmic.nix)

## Aplicativos e preferências

COSMIC Files, Terminal, Edit, Settings, Screenshot e os demais utilitários do módulo nativo complementam os [aplicativos comuns](../applications.md). O perfil também inclui COSMIC Ext Calculator, COSMIC Ext Tweaks e Enroll, empacotados no Nixpkgs. A COSMIC Store usa Flatpak no Nixpkgs e fica excluída do perfil. Os aplicativos do Noir são instalados via módulos Nix e seguem o fluxo de publicação do projeto.

| Preferência | Comportamento |
| --- | --- |
| Papel de parede | `settings.json` seleciona a imagem para todos os monitores. O início da sessão reaplica as chaves RON `all` e `same-on-all` de `com.system76.CosmicBackground/v1`. A escolha individual de cada monitor continua gravada na conta. |
| Modo escuro | A sessão reaplica `is_dark` e `auto_switch` de `com.system76.CosmicTheme.Mode/v1`. A paleta e as outras opções pessoais permanecem editáveis. |
| Dock | A sessão reaplica `OnOverlap` em `autohide` de `com.system76.CosmicPanel.Dock/v1`. O dock se oculta quando uma janela o sobrepõe. |
| Energia | A sessão reaplica `None` em `suspend_on_ac_time` de `com.system76.CosmicIdle/v1`. A suspensão manual e o comportamento em bateria seguem as configurações da COSMIC. |
| NumLock | A sessão Wayland reaplica `BootOn` em `keyboard_config` de `com.system76.CosmicComp/v1` antes de iniciar o compositor. Layout, variantes, opções e repetição ficam na chave separada `xkb_config`. |
| Noir | `Super+N` abre o Noir no COSMIC Terminal. O atalho faz parte dos padrões de `com.system76.CosmicSettings.Shortcuts/v1`. A sessão combina esses padrões com os atalhos da conta, que têm precedência quando usam a mesma combinação. O lançador **Noir** também aparece na biblioteca de aplicativos. |
| Favoritos | O padrão de `com.system76.CosmicAppList/v1` inclui Chrome, Files, Edit, Terminal, Settings, IntelliJ IDEA, VS Code, DBeaver, Postman e Noir. Uma lista pessoal já gravada tem precedência. |
| Navegador e arquivos | `cosmic-mimeapps.list` oferece Chrome para HTTP, HTTPS e HTML e COSMIC Files para diretórios. As associações pessoais seguem a precedência do XDG. |
| Bitwarden | A entrada XDG de início automático segue o mesmo modelo dos outros perfis. Uma entrada pessoal de mesmo nome pode substituí-la ou ocultá-la. |

As chaves reaplicadas são substituídas individualmente no diretório de configuração da conta antes de iniciar o compositor. Mudanças nessas chaves feitas durante a sessão duram até o próximo login. O formato nativo da COSMIC oferece padrões de sistema com precedência da conta e carece de bloqueio administrativo por chave. Em caso de falha de gravação, a sessão continua e registra a chave afetada. [Configuração da COSMIC](https://github.com/pop-os/libcosmic/tree/master/cosmic-config)

## Visão geral dos espaços de trabalho

No COSMIC Epoch 1.11.0, a menção ao canto superior esquerdo nas traduções do COSMIC Settings é uma mensagem sem uso na interface. A página de espaços de trabalho e o esquema do compositor carecem de suporte a cantos ativos. Nenhum dos quatro cantos oferece ações configuráveis nessa versão, inclusive com o COSMIC Ext Tweaks 0.2.2. A visão geral abre pelo botão **Espaços de trabalho** ou pelo atalho padrão `Super+W`. [COSMIC Settings](https://github.com/pop-os/cosmic-settings/blob/epoch-1.11.0/cosmic-settings/src/pages/desktop/workspaces.rs) · [Esquema do compositor](https://github.com/pop-os/cosmic-comp/blob/epoch-1.11.0/cosmic-comp-config/src/lib.rs) · [Atalhos padrão](https://github.com/pop-os/cosmic-comp/blob/epoch-1.11.0/data/keybindings.ron) · [Ext Tweaks 0.2.2](https://github.com/cosmic-ext-orbit/cosmic-ext-tweaks/tree/be293ca192715d682dd713cb8b627397107c5d18/src/app/pages)

## Serviços, portais e autenticação

- O COSMIC Greeter liga o NumLock ao iniciar o compositor, pela chave `keyboard_config` da própria conta de serviço. [Código do compositor](https://github.com/pop-os/cosmic-comp/blob/epoch-1.11.0/src/backend/mod.rs)
- O perfil usa as fontes comuns, Bluetooth, NetworkManager, PipeWire, CUPS e o suporte a Secret Service do módulo nativo. O agente Polkit faz parte do COSMIC OSD.
- Se o `polkitd` reiniciar durante uma sessão COSMIC, o OSD perde o registro do agente. O Enroll e o desbloqueio biométrico do Bitwarden podem falhar sem abrir o diálogo de autenticação. Para registrar o agente novamente, encerre a sessão e entre de novo ou reinicie o sistema. [Issue upstream #233](https://github.com/pop-os/cosmic-osd/issues/233)
- O portal COSMIC atende à seleção de arquivos, captura e compartilhamento via PipeWire. O backend GTK que acompanha o módulo atende às interfaces restantes conforme a configuração do Nixpkgs. A captura depende do aplicativo cliente, do compositor, do hardware e dos drivers. [Interfaces do portal](https://github.com/pop-os/xdg-desktop-portal-cosmic/blob/epoch-1.11.0/data/cosmic.portal)
- O Enroll 1.2.12 oferece uma interface gráfica para gerenciar as digitais da conta pelo fprintd, com um leitor compatível. A política padrão do fprintd exige que a pessoa se autentique para cadastrar ou apagar digitais na sessão local ativa. [Enroll](https://github.com/cosmic-utils/enroll/tree/v1.2.12)
- O perfil habilita fprintd na pilha PAM de login usada pelo greetd, no bloqueio COSMIC e no Polkit. O PAM mantém a senha como alternativa após a tentativa biométrica. O desbloqueio do chaveiro de login pode pedir a senha após um login por digital. O pacote do Bitwarden fornece sua política Polkit. A conta habilita **Desbloquear com autenticação do sistema** dentro do aplicativo. [Impressões digitais](../applications.md#impressões-digitais) · [Biometria do Bitwarden](https://bitwarden.com/help/biometrics/)
- O módulo nativo habilita `system76-scheduler` com a configuração empacotada e usa `system76-power` na ausência de `power-profiles-daemon` e tuned. A validação também rejeita `system76-power` junto de TLP ou auto-cpufreq. Se a máquina usa um deles, desabilite `hardware.system76.power-daemon.enable` na configuração da máquina. Suspensão e retomada dependem de logind, do kernel e do hardware. [Módulo do Nixpkgs avaliado](https://github.com/NixOS/nixpkgs/blob/113c61690ba6/nixos/modules/services/desktop-managers/cosmic.nix)

## Homologação na máquina

A revisão `26.11beta506.113c61690ba6` fornece os componentes principais da COSMIC e seu portal em **Epoch 1.11.0**. Ela inclui `cosmic-reader` em **0-unstable-2026-10-20**, `cosmic-protocols` em **0-unstable-2026-11-09**, `system76-power` em **1.2.8** e `system76-scheduler` em **2.0.2-unstable-2026-07-22**. O Noir usa a revisão do Nixpkgs da máquina. [Versões da COSMIC](https://github.com/pop-os/cosmic-epoch/releases)

Depois da ativação pelo proprietário, confira estes itens em uma conta nova e em uma conta com preferências salvas.

1. Confira o NumLock no COSMIC Greeter antes de entrar e no teclado numérico de um aplicativo Wayland após entrar. Cadastre uma digital pelo Enroll. Bloqueie e desbloqueie a sessão, teste a senha com o leitor indisponível e repita com a digital cadastrada. Confira uma solicitação Polkit, o chaveiro e o desbloqueio do Bitwarden.
2. Confira o wallpaper em todos os monitores, o modo escuro e as preferências pessoais após sair e entrar novamente. Abra o Noir pelo atalho e pela biblioteca, confira os favoritos e abra links no Chrome.
3. Abra IntelliJ IDEA, VS Code e DBeaver. Teste seleção de arquivos, captura e compartilhamento de uma tela e de uma janela em aplicativos Wayland e XWayland.
4. Confira áudio, Bluetooth, rede, impressão, modos de energia e suspensão e retomada com os periféricos usados na máquina.
