# TZK ADB v7 (`tzk_adb_v7.sh`)

Painel interativo em **Bash** voltado para diagnóstico, testes e ajustes via **ADB / shell / Termux** no Android, mantendo todas as **21 opções (`01` a `21`)**, sistema dinâmico de idiomas (`i18n`), personalização visual com pré-visualização ao vivo e persistência automática.

---

## Principais Recursos

* **21 opções completas (`01` a `21`):** diagnóstico de FPS/GPU/Hz, perfis de textura/LOD (`Massinha do Free Fire`), calibragem e resposta de toque, sensibilidade X/Y, dragsmith, toque 240Hz, motor PPI, tela X86, segredinho BBS, controle de RAM, status ADB, dados do aparelho, rede/IP, diagnóstico do jogo, painel administrativo (`19`), ajustes/backup/restauração (`20`) e saída (`21`).
* **Sistema de idiomas (`i18n`):** suporte nativo a `pt-BR` (padrão), `en-US` e `es-ES`, além da opção de cadastrar e ativar novos idiomas personalizados em `.lang`.
* **Personalização ao vivo e persistente:** alterna entre modo escuro e claro, cores de destaque (`purple`, `pink`, `cyan`, `emerald`, `amber`, `crimson`), estilos de borda (`double`, `heavy`, `rounded`, `ascii`), largura do painel (`52` a `78`) e subtítulo do aparelho, salvando automaticamente em `~/TZK-ADB/tzk_ui.conf`.
* **Flags de linha de comando (`v7.0.0-github`):** suporte a `--help` / `-h`, `--version` / `-v`, `--check-env` e `--reset-ui`.

---

## Instalação e Execução (Termux / Linux)

```bash
# 1. Mover o script para o diretório do Termux (ajuste o caminho se necessário)
mv ~/storage/downloads/tzk_adb_github-v4.sh /data/data/com.termux/files/home/tzk_adb_v7.sh

# 2. Dar permissão de execução
chmod +x /data/data/com.termux/files/home/tzk_adb_v7.sh

# 3. Verificar o ambiente e abrir o painel
bash /data/data/com.termux/files/home/tzk_adb_v7.sh --check-env
bash /data/data/com.termux/files/home/tzk_adb_v7.sh
```

---

## Opções do Menu (`01` a `21`)

| Nº | Função | Descrição resumida |
| :--- | :--- | :--- |
| `01` | Estatísticas de FPS do FF | Coleta métricas de `gfxinfo`, `SurfaceFlinger`, taxa de atualização e propriedades de FPS |
| `02` | Sincronia de GPU + FPS | Aplica propriedades de aceleração HW, renderização e buffer/swap do compositor |
| `03` | Sincronia de Hz + FPS | Configura taxas de atualização (`120Hz`), `SurfaceFlinger` e parâmetros de exibição |
| `04` | Massinha do Free Fire | Seleciona níveis de LOD/textura (`100%`, `50%`, `20%`) e ajustes gráficos/GAME mode |
| `05` | Booster de FPS | Ajusta escalas de animação e parâmetros globais/do sistema para reduzir sobrecarga |
| `06` | Calibração do Toque | Configura tempos de resposta, escala/calibração de toque e parâmetros de entrada |
| `07` | Resposta do Toque | Aplica perfis de CPU/governor, prioridades e ajustes de E/S quando permitido |
| `08` | Sensibilidade X e Y | Pergunta sobre *Precision* e *Touch X/Y* e aplica o lote de propriedades gráficas e de toque |
| `09` | Dragsmith na Tela | Permite informar um valor (padrão `500`) e aplica parâmetros de escala e resposta |
| `10` | Toque 240Hz | Consulta eventos/input e aplica propriedades ligadas à taxa de amostragem de toque |
| `11` | Motor PPI Guru | Lê resolução, densidade e `font_scale` e aplica ajustes de UI/renderização |
| `12` | Tela X86 | Lê informações de display, `SurfaceFlinger`, densidade e backends gráficos |
| `13` | Segredinho BBS | Coleta diagnósticos combinados de display, `gfxinfo`, entrada, memória e GPU/SoC |
| `14` | Controle de RAM | Ajusta parâmetros `vm`, limpa caches e remove temporários em pastas indicadas |
| `15` | Status do ADB | Verifica estado do `adb`, dispositivos, SDK/versão Android, modelo e usuário atual |
| `16` | Dados do Aparelho | Exibe fabricante, modelo, versão/SDK do Android, hardware/SoC, arquitetura, RAM, tela e armazenamento |
| `17` | Rede e IP | Mostra endereços IPv4 e rotas, além de parâmetros de rede/TCP |
| `18` | Diagnóstico do Jogo | Verifica pacotes `com.dts.freefireth` e `com.dts.freefiremax`, PIDs, memória e modo de jogo |
| `19` | Painel Administrativo | Área protegida por senha (hash SHA-256) com visualização/limpeza de logs, backups e checagem de ambiente |
| `20` | Ajustes do TZK | Faz backup, restaura o último backup, aplica o pacote global e abre Idiomas ou Personalização ao Vivo |
| `21` | Sair | Encerra o painel com registro no log |

---

## Estrutura de Arquivos Gerados

Ao rodar o script, os dados locais ficam organizados em `~/TZK-ADB/`:

```text
~/TZK-ADB/
├── backups/          # Snapshots criados na opção 20 e ponteiro ultimo.txt
├── logs/             # Histórico de execuções em tzk_adb.log
├── locales/          # Arquivos de idiomas personalizados (*.lang)
├── tzk_ui.conf       # Preferências salvas de idioma, tema, cor, borda e largura
└── .owner_admin.sha256
```

---

## Observações Importantes

* **Permissões e ambiente:** comandos que alteram `setprop`, `settings`, `/sys` ou `/proc` dependem do nível de permissão do shell/ADB/root e do suporte do firmware do aparelho; comandos sem permissão no ambiente atual são ignorados com segurança (`|| true`) para não derrubar o painel.
* **Uso responsável:** faça backup pela opção `20` antes de aplicar lotes globais ou alterações de sistema e teste as mudanças no seu dispositivo com cautela.
