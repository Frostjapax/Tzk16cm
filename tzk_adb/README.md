# TZK ADB — HEADTRICK

Esta pasta contém o inicializador, a autenticação, o instalador e o painel principal.

## Arquivo principal

`headtrick.sh`

O painel só é iniciado depois da validação realizada por `auth_gate.sh`.

## Instalação

Na pasta `Tzk16cm/tzk_adb`, execute:

```bash
bash install.sh
```

O instalador prepara os requisitos, cria backups dos arquivos que serão substituídos e instala o painel em `~/tzk_adb`.

## Inicialização

```bash
bash ~/tzk_adb/start.sh
```

O inicializador apresenta os termos, solicita a autorização da sessão e valida a credencial assinada.

A licença deve permanecer em:

`~/.config/tzk-adb/license.tzk`

Não publique licenças, senhas ou chaves privadas.

## Arquivos

| Arquivo | Função |
|---|---|
| `headtrick.sh` | Painel principal |
| `auth_gate.sh` | Termos, autenticação e autorização |
| `start.sh` | Inicializador |
| `install.sh` | Instalador |
| `auth_public.pem` | Chave pública de validação |
| `TERMOS_DE_USO.md` | Termos de uso |
| `02_VERSION` | Identificação da versão |

As notificações de status são opcionais. Uma falha ou demora do serviço de notificações não deve impedir a inicialização do painel.

O nome `headtrick.sh` é mantido como nome oficial do painel.
