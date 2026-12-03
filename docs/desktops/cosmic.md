# COSMIC

[Projeto](../../README.md) · [Índice](../README.md)

O perfil usa COSMIC em Wayland e COSMIC Greeter pelos módulos nativos do NixOS 26.11. O painel, o dock e os atalhos vêm do ambiente fornecido pelo Nixpkgs. O módulo nativo inclui a COSMIC Store quando a configuração da máquina habilita Flatpak. COSMIC Ext Calculator, COSMIC Ext Tweaks e Enroll complementam os aplicativos nativos e os [aplicativos comuns](../applications.md). [Módulo do perfil](../../core/desktops/cosmic.nix)

O perfil oferece PipeWire com suporte a PulseAudio e CUPS. O greetd inclui a pilha PAM de login. O perfil habilita o uso de digitais com fprintd nas pilhas de login, do COSMIC Greeter e do Polkit. O comportamento depende do cadastro de digitais e do hardware. A seleção de sessão, o greeter e a política nativa de energia devem ser conferidos ao atualizar o Nixpkgs. O [validador de perfis](../../core/desktops/selection.nix) rejeita sessões, greeters e combinações de serviços de energia incompatíveis.

Use COSMIC Settings para alterar as preferências da conta. Uma conta de instalação anterior pode conservar valores RON já gravados. Para alterar a integração com a máquina, consulte [Edição do módulo publicado](../customization.md#editar-o-módulo-gráfico-publicado).

## Homologação

1. Em uma instalação limpa, confira COSMIC Greeter, login em Wayland, bloqueio e desbloqueio.
2. Confira painel, dock, favoritos e atalhos nativos. Abra a calculadora e o terminal. Se a máquina inclui a COSMIC Store, confira também sua abertura. Selecione uma imagem pela interface e confirme a persistência após novo login.
3. Teste áudio, impressão, biometria, compartilhamento de tela e suspensão de acordo com o hardware. Se o login automático fizer parte da configuração da máquina, confira a sessão de destino.
