# Aplicativos, serviços e virtualização

[Projeto](../README.md) · [Índice](README.md)

## Aplicativos e serviços comuns

| Área | Configuração |
| --- | --- |
| Navegação | Google Chrome. A política da estação permite pacotes proprietários. O navegador padrão é definido pela sessão ou pelo proprietário. |
| Desenvolvimento | IntelliJ IDEA, Visual Studio Code, DBeaver, Postman e Eclipse Temurin JDK 25. |
| Uso geral | Bitwarden, ONLYOFFICE Desktop Editors, Inkscape, GIMP, Fastfetch, Vim, wget, usbutils, Git, htop, pv e NumLockX. |
| Fontes | JetBrainsMono Nerd Font e Microsoft Core Fonts. A derivação das fontes Microsoft inclui a licença. Consulte-a antes de distribuir a saída. |
| Terminal | A conta escolhida usa Zsh, Oh My Zsh, complementação, sugestões e destaque de sintaxe, com os plugins `git` e `sudo`. O Noir cria um `.zshrc` vazio na ativação se o arquivo estiver ausente e o diretório estiver disponível para escrita. |
| Bluetooth | O adaptador começa ligado. O pareamento fica a cargo da conta. |
| Biometria e autorização | fprintd e Polkit. A biometria depende de leitor compatível e de digitais cadastradas. |
| Teclado | O keyd mapeia `leftshift+leftmeta+f23` para reproduzir ou pausar em todos os teclados gerenciados. A combinação emitida pela tecla Copilot depende do hardware. |
| Memória | ZRAM com zstd e tamanho lógico de 50% da RAM. A hibernação requer swap em disco e configuração de retomada à parte. |

A lista comum reside em [`applications.nix`](../applications.nix). O NumLockX é de uso manual, inclusive quando o pacote está instalado em TTY. Ele atua em um servidor X acessível à sessão, conforme o ambiente em uso.

Aplicativos comuns são disponibilizados ao sistema após a ativação. Preferências do aplicativo, como extensões de editor e arquivos do usuário, continuam na conta. Para mudar o conjunto de pacotes, consulte [Alterar aplicativos e serviços](customization.md#alterar-aplicativos-e-serviços).

### Java, Vim e ONLYOFFICE

O pacote `temurin-bin-25` fornece `java` e `javac`. Use `java -version` e `javac -version` para conferir a versão encontrada no terminal. A seleção de `JAVA_HOME` e do SDK da IDE depende de cada projeto.

O Vim inclui NERDTree (`:NERDTreeToggle`), indentação de quatro espaços, numeração, pesquisa incremental e undo persistente em `${XDG_STATE_HOME:-$HOME/.local/state}/vim/undo`.

O ONLYOFFICE Desktop Editors usa o pacote do Nixpkgs. Ajuste idioma e aparência no aplicativo.

### PostgreSQL

O PostgreSQL 18 escuta em `localhost:5432`. As regras TCP para os endereços locais IPv4 e IPv6 exigem SCRAM-SHA-256. As novas senhas gravadas pelo servidor também usam SCRAM-SHA-256. Sem `-h`, o cliente pode usar um socket Unix, sujeito às regras `local` do arquivo de autenticação efetivo.

```bash
pg_isready -h localhost -p 5432
psql -h localhost -p 5432 -U USUARIO -d BANCO -W
```

O exemplo de conexão pressupõe um usuário e banco já criados. Guarde senhas fora dos arquivos Nix, mantenha backups e revise autenticação e firewall antes de expor o serviço à rede.

A configuração do serviço declara como o PostgreSQL inicia e aceita conexões. Os bancos e usuários que forem criados fazem parte do estado persistente. Uma geração anterior usa os dados disponíveis no disco. Consulte [Gerações, rollback e dados](concepts.md#gerações-rollback-e-dados) antes de voltar após uma mudança na versão do servidor.

### Impressões digitais

Use os comandos abaixo na sessão da conta que usará o leitor para cadastrar e conferir uma digital.

```bash
fprintd-enroll -f right-index-finger
fprintd-list "$USER"
fprintd-verify
```

`fprintd-delete "$USER"` apaga todas as digitais da conta. O comportamento no login e no desbloqueio precisa ser verificado no leitor físico.

## Virtualização

Podman, Distrobox e libvirt com QEMU/KVM estão disponíveis em todos os perfis, incluindo TTY. A conta selecionada recebe o grupo `libvirtd`, que permite administrar o libvirt. Após aplicar, encerre a sessão e entre novamente para receber a associação ao grupo.

KDE Plasma, GNOME e COSMIC incluem DistroShelf para gerenciar ambientes Distrobox, Podman Desktop para imagens e contêineres e os clientes Virt Manager e Virt Viewer para máquinas virtuais.

```bash
ls -l /dev/kvm
id -nG
virsh -c qemu:///system list --all
podman --version
distrobox-list
```

A aceleração requer suporte do processador e habilitação no firmware. A criação de máquinas virtuais, redes, contêineres e ambientes Distrobox fica a cargo da conta. Contêineres compartilham o kernel do hospedeiro e podem ter acesso ao diretório pessoal. Se o Podman Desktop não encontrar o Podman, confira a conexão ao socket da conta em modo sem privilégios.

[Configuração](configuration.md) · [Manutenção](maintenance.md)
