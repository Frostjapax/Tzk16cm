<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=700&size=34&pause=1000&color=A855F7&center=true&vCenter=true&width=750&lines=TZK+ADB+V11.2;HEADTRICK+EDITION;ANDROID+ADB+TOOLKIT" alt="TZK ADB V11.2" />

<p>
<img src="https://img.shields.io/badge/VERSION-V11.2-A855F7?style=for-the-badge" />
<img src="https://img.shields.io/badge/PLATFORM-ANDROID-9333EA?style=for-the-badge" />
<img src="https://img.shields.io/badge/ENVIRONMENT-TERMUX-7E22CE?style=for-the-badge" />
</p>

<img src="https://capsule-render.vercel.app/api?type=rect&height=5&color=0:7E22CE,25:A855F7,50:EC4899,75:F59E0B,100:22C55E&section=header" width="100%" />

</div>

# Sobre o projeto

O **TZK ADB V11.2 HEADTRICK** é um conjunto de ferramentas desenvolvido em Bash para o Termux, destinado a consultar informações do dispositivo Android, executar diagnósticos e oferecer acesso organizado a determinadas configurações e recursos compatíveis com ADB.

O projeto reúne funções de diagnóstico, consulta de informações e gerenciamento de configurações Android em uma interface de terminal.

## Headtrick

O Headtrick é o conjunto de recursos de análise e consulta de informações do dispositivo e do ambiente gráfico.

Ele não desbloqueia capacidades de hardware, não garante FPS específico e não substitui os limites definidos pelo fabricante, pelo Android ou pelos aplicativos.

## Recursos do projeto

| Recurso | Descrição |
|---|---|
| FPS Stats | Consulta de informações relacionadas à taxa de quadros, quando disponíveis. |
| GPU e gráficos | Consulta de informações gráficas compatíveis. |
| Tela e atualização | Consulta de resolução e taxa de atualização. |
| Toque | Consulta de informações relacionadas à entrada por toque. |
| Desempenho | Ferramentas de diagnóstico do dispositivo. |
| Informações do aparelho | Consulta de dados do Android e do hardware. |
| Headtrick | Conjunto de funções de análise e diagnóstico. |
| Configurações | Acesso organizado às opções disponíveis no script. |

## Arquitetura

```text
Tzk16cm/
|
|-- README.md
|-- .gitignore
|
|-- tzk_adb/
    |
    |-- TZK_HEADTRICK.sh
    |-- install.sh
    |-- start.sh
    |-- 02_VERSION
    |
    |-- config/
    |-- logs/
    |-- backups/
    |-- docs/
    |-- locales/
    |
    |-- README.md
```

O arquivo `TZK_HEADTRICK.sh` mantém o código principal integrado. As pastas auxiliares organizam arquivos de suporte e documentação.

## Instalação pelo Termux

Primeiro, instale o Git:

```bash
pkg update
pkg install git -y
```

Clone o repositório:

```bash
git clone https://github.com/Frostjapax/Tzk16cm.git
```

Entre na pasta do projeto:

```bash
cd Tzk16cm/tzk_adb
```

Execute o instalador:

```bash
bash install.sh
```

## Inicialização

Após a instalação:

```bash
bash ~/tzk_adb/start.sh
```

## Requisitos

- Android compatível com os recursos utilizados.
- Termux atualizado.
- Bash.
- Git para baixar o projeto.
- Android SDK Platform Tools, quando necessário.
- Permissões e conexão ADB adequadas para as funções utilizadas.

## Compatibilidade e segurança

Nem todos os dispositivos Android oferecem os mesmos recursos ou permitem as mesmas configurações.

As opções incompatíveis devem ser tratadas como indisponíveis. Alterações em configurações do sistema podem não produzir resultados em todos os aparelhos.

Revise as opções antes de utilizá-las e mantenha cópias de segurança das configurações importantes.

## Versão

**TZK ADB V11.2.0-HEADTRICK**

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=rect&height=5&color=0:7E22CE,25:A855F7,50:EC4899,75:F59E0B,100:22C55E&section=footer" width="100%" />

<sub>TZK ADB — Android ADB Toolkit</sub>

</div>
