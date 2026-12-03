# Personalizar e manter um fork

[Projeto](../README.md) · [Índice](README.md)

Um **fork** é uma cópia do repositório Git mantida de forma independente. Use [as preferências locais](configuration.md) para configurar o tema Zsh. Use o código versionado do fork para mudar pacotes, serviços, perfis e as opções oferecidas pelo configurador. A identidade e o JSON de cada máquina continuam fora do Git.

## Alterar aplicativos e serviços

Para incluir ripgrep em todas as instalações do fork, acrescente `ripgrep` à lista `environment.systemPackages` de [`applications.nix`](../applications.nix). Para retirar `fastfetch`, remova-o da mesma lista. Quando o aplicativo vem de um módulo dedicado, como o DBeaver, remova o import correspondente e confira usos em outros módulos. Uma referência restante pode manter o pacote disponível.

Para personalizar um serviço já declarado, edite sua definição. Por exemplo, alterar somente `port = 5432;` para `port = 5433;` em [`core/services/postgresql.nix`](../core/services/postgresql.nix) preserva a escuta local e as regras de autenticação. A mudança só afeta o serviço ao aplicar a configuração. Na máquina de teste, consulte `pg_isready -h localhost -p 5433` e ajuste a porta dos clientes que precisarem conectar.

## Criar e importar um módulo

Se o aplicativo precisar de configuração própria, separe-a em um módulo. A alternativa abaixo administra ripgrep a partir de `core/applications/ripgrep.nix` no fork.

```nix
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ripgrep ];
}
```

Acrescente `./core/applications/ripgrep.nix` como mais um item da lista `imports` existente em [`applications.nix`](../applications.nix), ao lado dos módulos dos outros aplicativos. Retire a entrada direta de ripgrep se ela tiver sido usada no exemplo anterior. `pkgs` é o conjunto de pacotes fornecido pela avaliação. Os imports são relativos ao arquivo que os declara. Um arquivo novo só entra na árvore candidata se estiver versionado como arquivo regular na revisão sincronizada.

## Editar o módulo gráfico publicado

O proprietário pode editar, com privilégios administrativos, o arquivo correspondente em `/etc/nixos/nixos-config/core/desktops/`, mantendo a propriedade de root e a escrita restrita. Os módulos são [`kde.nix`](../core/desktops/kde.nix), [`gnome.nix`](../core/desktops/gnome.nix) e [`cosmic.nix`](../core/desktops/cosmic.nix). Use o arquivo do perfil já consolidado e preserve o `desktop` publicado. Para um ajuste de sistema que deva sobreviver a publicações, prefira um módulo próprio protegido, importado pela configuração da máquina.

1. Guarde uma cópia da sua edição fora da árvore gerenciada.
2. Faça um dry-build para avaliar a configuração que importa a árvore publicada. Consulte [Validação e ativação](maintenance.md#validação-e-ativação).
3. O proprietário aplica pelo [rebuild direto](maintenance.md#aplicar-uma-edição-local) ou pelo menu **Gerenciar sistema**. O rebuild direto funciona sem commit, push, sincronização Git ou nova publicação.

Ao publicar novamente, o Noir mostra as diferenças entre os módulos gráficos implantados e os da revisão candidata. Quando há um registro de publicação dos módulos, também indica quais foram alterados localmente. Em implantações mais antigas, as diferenças podem reunir edições locais e mudanças do Git. Cancele a publicação para preservar a árvore vigente ou confirme a substituição depois de guardar as edições desejadas. A troca mantém a árvore anterior em `.previous`, caminho reutilizado na atualização seguinte.

## Personalizar a sessão

Use as configurações nativas para temas, painéis, atalhos e preferências do aplicativo. Para aplicar uma imagem de [`core/wallpapers/`](../core/wallpapers/), abra o seletor do ambiente e escolha a imagem no checkout ou na árvore publicada. Use os próprios controles da sessão para revisar preferências antigas que ainda estejam na conta. Para homologar os padrões, use uma instalação limpa com conta nova.

## Remoto e sincronização do fork

Após criar um fork no GitHub, clone-o usando a URL do próprio fork. O Git chama esse remoto de `origin` por padrão. Registre o projeto original sob um nome separado, por exemplo `upstream`.

```bash
git remote add upstream https://github.com/welbersolucoesti/nixos-config.git
git remote -v
git branch -vv
```

O remoto chamado `upstream` é uma convenção do exemplo. O **upstream da branch** é a branch remota que o Git registra como referência de acompanhamento. Se a branch local e a branch do fork se chamarem `main`, o exemplo abaixo configura esse acompanhamento após localizar `origin/main`.

```bash
git fetch origin
git branch --set-upstream-to=origin/main main
git status -sb
```

Para incorporar mudanças do projeto original, consulte `git fetch upstream` e revise e integre as mudanças na branch do fork. Resolva divergências no Git e disponibilize a revisão aprovada no remoto do fork antes de iniciar a publicação.

| Situação após consultar o remoto da branch | Resultado no Noir |
| --- | --- |
| Checkout limpo e no mesmo commit | O Noir pode preparar a publicação. |
| Checkout limpo e apenas atrás | O Noir apresenta e pede confirmação para avançar até a revisão consultada, sem criar um merge. |
| Mudanças locais, commits apenas locais ou históricos divergentes | O Noir bloqueia a publicação. Revise no Git antes de tentar novamente. |

Um checkout limpo tem os arquivos versionados sem alterações pendentes e os arquivos novos fora do índice devidamente versionados ou ignorados. `settings.json` e `config/local.nix` devem permanecer ignorados. O Noir também bloqueia avanços que sobrescreveriam arquivos locais ignorados.

## Validar em ambiente isolado

1. Use um checkout descartável com cópias ilustrativas de [`config/local.example.nix`](../config/local.example.nix) e [`settings.example.json`](../settings.example.json). Crie a conta de teste na configuração da VM e faça `personalConfig.username` corresponder a ela.
2. Verifique sintaxe Bash e Nix e avalie as preferências isoladamente. Por exemplo, na raiz do checkout de teste, o comando abaixo lê o modelo e mostra os valores efetivos.

   ```bash
   nix-instantiate --eval --strict --json core/config/edit-settings.nix \
     --argstr file "$PWD/settings.example.json" --argstr attr values
   ```

3. Na VM, use uma configuração de teste com os imports de hardware e do `noir.nix` do checkout descartável. Valide essa configuração com dry-build para detectar opções desconhecidas, conflitos e incompatibilidades. Um módulo pode passar na checagem de sintaxe sem ser alcançado por nenhum import.
4. Para testar o configurador, simule a interface e os comandos que interagem com Git, privilégio e rebuild. Para homologação gráfica, o proprietário usa uma VM com a configuração construída e verifica a sessão conforme a página do perfil. Use uma conta nova para padrões iniciais e outra conta descartável com preferências já existentes para testar a precedência.

### Inspecionar o resultado de um módulo

Na raiz do checkout descartável, registre uma escolha explícita no JSON. O comando abaixo carrega `noir.nix`, fornece a conta ilustrativa do modelo e deve retornar `true` se você adicionou ripgrep conforme o exemplo. Ajuste `usuario` à identidade de teste. Preserve `system.stateVersion` ao trabalhar em uma máquina instalada.

```bash
nix-instantiate --eval --strict --json --argstr root "$PWD" --expr '
  { root }:
  let
    evaluated = import <nixpkgs/nixos/lib/eval-config.nix> {
      modules = [
        (builtins.toPath (root + "/noir.nix"))
        ({ lib, ... }: {
          users.users.usuario.isNormalUser = true;
          system.stateVersion = lib.trivial.release;
        })
      ];
    };
  in builtins.any (pkg: (pkg.pname or "") == "ripgrep")
    evaluated.config.environment.systemPackages
'
```

Essa inspeção força o valor consultado. A avaliação Nix é preguiçosa e outras partes podem ainda não ter sido avaliadas. Para distinguir falhas após essa etapa, consulte [Avaliação, construção e ativação](recovery.md#avaliação-construção-e-ativação).

[Arquitetura](architecture.md) · [Manutenção](maintenance.md) · [Recuperação](recovery.md)
