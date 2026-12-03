# Noir · Configuração declarativa para NixOS

O Noir configura uma estação NixOS de desenvolvimento com aplicativos, serviços e perfis para KDE Plasma, GNOME e COSMIC. Usa os módulos tradicionais do NixOS e o Nixpkgs, sem Flakes ou Home Manager.

O Noir administra a infraestrutura da estação de trabalho. O proprietário configura a aparência e as preferências da sessão pelas ferramentas do próprio ambiente. A publicação é revisável em Dialog ou modo texto e mantém a identidade e as preferências locais fora do Git.

## Ambientes gráficos

| Perfil | Sessão e login |
| --- | --- |
| [KDE Plasma](docs/desktops/kde.md) | Plasma 6 e SDDM |
| [GNOME](docs/desktops/gnome.md) | GNOME e GDM |
| [COSMIC](docs/desktops/cosmic.md) | COSMIC em Wayland e COSMIC Greeter |
| [Sem interface gráfica (TTY)](docs/configuration.md#escolha-gráfica) | Console de texto |

A primeira publicação bem-sucedida consolida a escolha gráfica. A [edição local do módulo publicado](docs/customization.md#editar-o-módulo-gráfico-publicado) pode ser aplicada pelo proprietário sem Git.

## Início rápido

O Noir requer um NixOS já instalado, uma conta normal e acesso administrativo para publicar no destino oficial. Execute os comandos abaixo a partir do diretório pessoal da própria conta.

```bash
git clone https://github.com/welbersolucoesti/nixos-config.git
cd nixos-config
./noir
```

Selecione **Instalar ou atualizar**. O [guia de instalação](docs/installation.md) cobre a escolha do perfil, a publicação e o primeiro login. Use `./noir --plain` para o modo texto.

## Documentação

- **[Instalar](docs/installation.md)** — da preparação do NixOS ao primeiro login.
- **[Compreender](docs/concepts.md)** — como Nix, Nixpkgs e NixOS se relacionam e onde o Noir entra.
- **[Personalizar](docs/customization.md)** — como alterar módulos, validar mudanças e manter um fork.

[Índice completo](docs/README.md)
