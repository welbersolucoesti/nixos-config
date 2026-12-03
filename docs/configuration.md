# Configuração

[Projeto](../README.md) · [Índice](README.md)

## Identidade

`config/local.nix` guarda `personalConfig.username`, `personalConfig.git.userName` e `personalConfig.git.userEmail`. Use [o modelo versionado](../config/local.example.nix) como referência. A conta deve ser normal e estar declarada no NixOS. O Noir valida o arquivo preparado na primeira publicação e preserva a identidade publicada nas atualizações.

Após a primeira publicação, o Noir executa `git config --global` na própria conta escolhida para registrar `user.name`, `user.email` e `init.defaultBranch = main`. A operação preserva as demais preferências globais. O arquivo de destino é `~/.gitconfig` ou, se ele estiver ausente e já houver um arquivo XDG aplicável, a configuração global em `${XDG_CONFIG_HOME:-$HOME/.config}/git/config`. O Noir verifica os caminhos e rejeita redirecionamentos do ambiente e definições conflitantes dessas chaves.

Para alterar a autoria de commits depois da primeira publicação, use a configuração do Git. A configuração de um repositório específico tem precedência sobre a global. Em caso de falha na configuração inicial, consulte [Identidade Git após publicação](recovery.md#identidade-git-após-publicação).

## Preferências

`settings.json` é um objeto JSON local, ignorado pelo Git assim como `config/local.nix`. O [modelo versionado](../settings.example.json) mostra os padrões. As escolhas do checkout são preparadas para publicação. O NixOS avalia as preferências da árvore publicada.

| Chave | Valores e padrão |
| --- | --- |
| `desktop` | `"kde"`, `"gnome"`, `"cosmic"` ou `null`. O modelo omite a chave para permitir a seleção inicial. |
| `zsh.theme` | Nome do tema Oh My Zsh ou `null`. A ausência da chave usa `"bira"`. Com `null`, o tema fica desativado e os demais recursos do Zsh continuam disponíveis. |

Em Dialog ou modo texto, selecione **Editar tema Zsh**. Um campo vazio grava `null`. O Noir valida a edição e pede confirmação após mostrar as diferenças. Use **Instalar ou atualizar** para publicar e [aplique a configuração](maintenance.md#validação-e-ativação) para trocar o tema do sistema.

Este exemplo usa o perfil Sem interface gráfica (TTY) e desativa o tema. Preserve o valor de `desktop` da sua própria instalação ao editar o JSON.

```json
{
  "desktop": null,
  "zsh": {
    "theme": null
  }
}
```

Na transição de instalações anteriores, o leitor aceita a antiga chave de papel de parede como texto e as três antigas chaves booleanas do objeto `optionals`. Esses campos são ignorados na avaliação. Chaves desconhecidas, valores de tipo incorreto e propriedades reservadas continuam sendo rejeitados na validação completa. A nova publicação grava o esquema atual. O editor, ao salvar, também normaliza o JSON do checkout. A identidade publicada e a escolha gráfica consolidada são preservadas.

## Preferências da sessão

Ajuste aparência, atalhos, dispositivos de entrada e aplicativos padrão nas ferramentas da própria sessão. As [imagens do projeto](../core/wallpapers/) podem ser selecionadas manualmente no seletor de papel de parede. Contas de instalações anteriores podem conservar preferências gravadas. Uma instalação limpa em uma VM ou máquina descartável permite conferir os padrões de fábrica. Consulte [Personalização](customization.md#personalizar-a-sessão).

## Escolha gráfica

| Estado | Efeito |
| --- | --- |
| Arquivo ausente ou objeto válido sem `desktop`, como `{}` | A escolha ainda não foi registrada. Na primeira publicação, o Noir solicita a escolha. A configuração NixOS exige que a chave esteja registrada. |
| `"desktop": null` | **Sem interface gráfica (TTY)**. Os módulos comuns continuam disponíveis em console de texto. A avaliação rejeita sessões gráficas, gerenciadores de login gráfico e o Xorg habilitado como servidor do sistema. |
| `"desktop": "kde"`, `"desktop": "gnome"` ou `"desktop": "cosmic"` | KDE Plasma, GNOME ou COSMIC, respectivamente. A sessão e o gerenciador de login devem corresponder ao perfil escolhido. |
| `desktop` com um valor fora do esquema | A leitura falha. |
| Arquivo com zero bytes ou JSON inválido | A leitura falha. |

A primeira publicação bem-sucedida consolida a escolha, independentemente do dry-build ou da ativação. Em uma implantação atual com escolha explícita, o JSON publicado é a autoridade. O editor exibe o desktop para consulta. Se a chave for removida do checkout ou seu valor divergir do publicado, o Noir bloqueia a edição, a publicação e o rebuild. Essa regra inclui o valor `null`.

Uma implantação cuja escolha foi removida do Noir é incompatível com esta revisão. O configurador bloqueia a operação e informa o perfil encontrado no JSON publicado ou no backup reconhecido. A escolha publicada permanece imutável.

A publicação oficial verifica a compatibilidade gráfica com os módulos da máquina antes de confirmar a troca. A avaliação NixOS verifica a mesma regra. A verificação usa as declarações de desktops, sessões e gerenciadores de login do NixOS. Aplicativos gráficos instalados e processos iniciados manualmente na conta ficam fora dessa verificação. Em caso de conflito, o proprietário ajusta as declarações da máquina conforme a escolha publicada ou, na primeira publicação, seleciona um perfil compatível.

Uma escolha ausente ou divergente na implantação pode exigir [recuperação](recovery.md#escolha-gráfica-ausente-ou-divergente). Caso a publicação tenha sido concluída e a sincronização local tenha falhado, confira [Preferências locais após publicação](recovery.md#preferências-locais-após-publicação).

[Instalação](installation.md) · [Manutenção](maintenance.md)
