<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=28&pause=1000&color=A855F7&center=true&vCenter=true&width=650&lines=TZK+ADB+V11.2;HEADTRICK+EDITION" alt="TZK ADB V11.2" />

<img src="https://capsule-render.vercel.app/api?type=rect&height=5&color=0:7E22CE,25:A855F7,50:EC4899,75:F59E0B,100:22C55E" width="100%" />

</div>

# TZK ADB V11.2 HEADTRICK

Esta pasta contém os arquivos de instalação, inicialização e o script principal do TZK ADB.

## Arquivo principal

`TZK_HEADTRICK.sh`

Contém o código principal integrado do projeto.

## Instalação

Instale o Git:

```bash
pkg update
pkg install git -y
```

Clone o repositório:

```bash
git clone https://github.com/Frostjapax/Tzk16cm.git
```

Entre na pasta:

```bash
cd Tzk16cm/tzk_adb
```

Execute:

```bash
bash install.sh
```

## Inicialização

```bash
bash ~/tzk_adb/start.sh
```

## Estrutura

| Arquivo ou pasta | Função |
|---|---|
| TZK_HEADTRICK.sh | Script principal integrado |
| install.sh | Instalação do projeto |
| start.sh | Inicialização do script |
| 02_VERSION | Identificação da versão |
| config/ | Arquivos auxiliares de configuração |
| logs/ | Organização de registros |
| backups/ | Cópias de segurança |
| docs/ | Documentação |
| locales/ | Materiais de idioma |

As pastas auxiliares não representam módulos independentes do código principal.

## Compatibilidade

A disponibilidade das funções depende da versão do Android, do fabricante e das permissões ADB disponíveis.

O projeto não garante desbloqueio de recursos limitados pelo hardware ou pelo sistema operacional.

## Versão

`v11.2.0-headtrick`

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=rect&height=5&color=0:7E22CE,25:A855F7,50:EC4899,75:F59E0B,100:22C55E" width="100%" />

</div>

## Autenticacao TZK

O inicializador `start.sh` apresenta os termos, solicita a permissao da sessao
e valida ID, Nick e senha por meio de uma credencial assinada.

O arquivo de credencial deve ser colocado em:

`~/.config/tzk-adb/license.tzk`

Solicite o arquivo ao administrador por canal privado. Nunca publique esse
arquivo no GitHub.

Para iniciar:

```bash
bash ~/tzk_adb/start.sh
```

A chave privada administrativa nao faz parte deste repositorio.

## Autenticacao e permissao da sessao

O inicializador `start.sh` chama `auth_gate.sh`, exige aceite dos termos,
solicita permissao de modificacoes para a sessao e valida uma credencial
assinada com `auth_public.pem`.

Coloque a licenca recebida privadamente em
`~/.config/tzk-adb/license.tzk`. Nunca publique arquivos `.tzklic`, senhas
ou chaves privadas.

O modo somente leitura bloqueia os caminhos centrais de alteracao ADB do
painel e permite consultas de diagnostico, incluindo leitura dos eixos de
toque. Isso nao controla outros aplicativos ou comandos externos ao painel.
