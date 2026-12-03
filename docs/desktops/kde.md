# KDE Plasma

[Projeto](../../README.md) · [Índice](../README.md)

O perfil habilita o Plasma 6 e o SDDM pelos módulos nativos do NixOS. O servidor X está habilitado na configuração do perfil. O login oferece as sessões fornecidas pelo pacote Plasma da revisão em uso. O KCalc complementa os aplicativos nativos e os [aplicativos comuns](../applications.md). [Módulo do perfil](../../core/desktops/kde.nix)

Use as Configurações do Sistema para mudar tema, atalhos e dispositivos. Os painéis, favoritos e configurações do Konsole seguem os padrões nativos ou as escolhas da conta. Para editar a integração no NixOS, consulte [Edição do módulo publicado](../customization.md#editar-o-módulo-gráfico-publicado).

## Homologação

1. Em uma instalação limpa, confira SDDM, login no Plasma, bloqueio e desbloqueio.
2. Confira aparência, painel e atalhos iniciais, abra o Konsole e o KCalc e teste se a conta consegue mudar o papel de parede pela interface.
3. Teste áudio, impressão e biometria conforme o hardware e a configuração da máquina. Repita o login com uma conta que tenha preferências antigas para conferir a persistência das escolhas.
