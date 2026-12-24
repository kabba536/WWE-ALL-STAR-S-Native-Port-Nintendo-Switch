<p align="center">
  <img src="images/banner.jpg" alt="WWE All Stars, port nativo para a Nintendo Switch, por Kabba536" width="100%">
</p>

<h1 align="center">WWE All Stars: port nativo para a Nintendo Switch</h1>

<p align="center">
  <b>Port de Kabba (<a href="https://github.com/kabba536">@kabba536</a>)</b> · <a href="README.md">Read in English</a> · <a href="INSTALL_ES.md">Instalación en español</a>
</p>

<p align="center">
  <a href="#requisitos"><img src="https://img.shields.io/badge/platform-Nintendo_Switch-e60012?style=for-the-badge" alt="Platform: Nintendo Switch"></a>
  <a href="https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/latest"><img src="https://img.shields.io/badge/release-v1.0.0-2ea44f?style=for-the-badge" alt="Release: v1.0.0"></a>
  <a href="#desempenho"><img src="https://img.shields.io/badge/60_FPS-stock_clocks-f0a500?style=for-the-badge" alt="60 FPS at stock clocks"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-1f6feb?style=for-the-badge" alt="License: GPL-3.0"></a>
</p>

---

O **wwenx** é um port nativo do *WWE All Stars* para a Nintendo Switch, feito a partir da recompilação estática do executável original da Xbox 360.

Não inclui ficheiros do jogo. Precisas da tua própria cópia legítima do *WWE All Stars* para Xbox 360 e do Title Update 2.

> [!IMPORTANT]
> **O wwenx v1.0.0 é a versão definitiva.** O port está completo e totalmente jogável, sem bugs conhecidos.
>
> - **60 FPS estáveis com os relógios de fábrica**, em dock e em portátil. Não precisa de overclock.
> - **Sem flashes claro/escuro** nas entradas, finishers, KO e ecrã de carregamento.
> - **2.024 shaders pré-compilados** incluídos no NRO.
> - **Menu próprio**, aberto com **L + R + CIMA**.
> - **Resolução dinâmica** e 4x MSAA ligados por omissão.
> - **Ecrã de início** com os logótipos do projeto e o aviso legal.

<img src="images/match_clip.webp" alt="John Cena contra Rey Mysterio, gravado numa Nintendo Switch" width="100%">

<p align="center"><i>Gravado numa Nintendo Switch.</i></p>

## Fan trailer

<p align="center">
  <a href="https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/raw/main/images/wwenx_fan_trailer.mp4"><img src="images/trailer.jpg" alt="Ver o fan trailer" width="80%"></a>
</p>

<p align="center"><i>Clica na imagem para descarregar o vídeo (MP4, 10 MB). Feito por fãs, não oficial. As cenas com a legenda "Captured on Nintendo Switch" são deste port; os outros combates vêm do vídeo do próprio jogo original e a música do trailer de 2011.</i></p>

## Imagens

Todas as imagens foram captadas numa Nintendo Switch.

![John Cena levanta Rey Mysterio para um finisher](images/finisher.jpg)

| | |
|---|---|
| ![Frente a frente no ringue](images/faceoff.jpg) | ![Um pontapé no peito](images/kick.jpg) |
| ![Um golpe a meio](images/slam.jpg) | ![A preparar o finisher](images/lift.jpg) |
| ![O impacto de um golpe](images/impact.jpg) | ![Vitória por KO](images/winner.jpg) |

![A saudação da vitória](images/salute.jpg)

As imagens e o clip foram gravados a 17 de dezembro de 2026, com uma versão de desenvolvimento e o relógio do processador aumentado. Os flashes de brilho que essa versão ainda tinha foram corrigidos antes do primeiro lançamento.

## Descarregar

**[Descarregar a versão mais recente](https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/latest)**

Usa o ficheiro `wwenx_1.0.0.zip`. Os ficheiros *Source code* são para programadores e não correm o jogo.

## Desempenho

| Modo | Resolução interna | Saída | Imagens por segundo |
|---|---|---|---|
| Dock | 576–720p, dinâmica | 1080p | **60 FPS** |
| Portátil | 540–720p, dinâmica | 720p | **60 FPS** |

O jogo avança a 1/60 s por imagem, por isso o port não oferece um limite abaixo de 60: abrandaria o jogo.

## Requisitos

- Uma Nintendo Switch com firmware personalizado, como o Atmosphère.
- O teu disco legítimo do *WWE All Stars* para Xbox 360 (ID `54510866`).
- O Title Update 2 (`tu00000005_00000000`).
- Cerca de 6 GB livres no cartão SD.
- Homebrew Menu em modo título.

## Instalação

1. Extrai o `wwenx_1.0.0.zip` para a raiz do cartão SD. Fica em `sdmc:/switch/wwenx/`.
2. Copia os ficheiros do teu disco extraído para `sdmc:/switch/wwenx/game_root/` (`default.xex`, `Game/`, `Splash/`...).
3. Copia o Title Update 2 para `sdmc:/switch/wwenx/update/`.
4. Abre um jogo instalado com o **R** premido para entrar no Homebrew Menu e escolhe **WWE All Stars**.

Não o abras pelo Álbum: esse modo não tem memória suficiente.

Para atualizar, substitui só o `wwenx.nro`. O `game_root/` e o `update/` ficam como estão.

Todas as opções do `wwenx.toml` e os detalhes técnicos estão no [README em inglês](README.md#configuration-wwenxtoml).

## Problemas

Abre um issue com a versão, o modelo da Switch, o modo (dock ou portátil), o que estavas a fazer e a pasta `sdmc:/switch/wwenx/logs/` num ZIP. Não envies ficheiros do jogo nem dados pessoais.

## Apoiar o projeto

O wwenx é gratuito e não comercial. Se quiseres apoiar, vê [SUPPORT.md](SUPPORT.md). Os donativos são opcionais e não compram acesso nem funcionalidades.

## Créditos

**Kabba536**: desenvolvimento do wwenx, port para a Nintendo Switch, integração do renderizador, correções visuais, menu, ecrã de início e manutenção.

O port assenta no trabalho de:

- **shaneomac1337** — [WWE-AllStars-Recomp](https://github.com/shaneomac1337/WWE-AllStars-Recomp), the static recompilation of WWE All Stars, function seeds, mid-asm hooks, game fixes and runtime patches (BSD-3-Clause).
- **elripalda** — [wweallstars-ps5](https://github.com/elripalda/wweallstars-ps5), the PlayStation 5 port of the same recompilation.
- **KaikoClanworth1** — [wwe-svr2011-pc](https://github.com/KaikoClanworth1/wwe-svr2011-pc), D3D reference tables.
- **ChanseyIsTheBest** — [renut_nx_ultimate_base](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base), the base tree and renderer integration.
- **reNut** and **masterspike52** — the reNut D3D renderer, used with the author's permission.
- **Tom Clay** — ReXGlue; derived from **Xenia** (Ben Vanik and contributors).
- **StevensND** — [nfsmw-nx](https://github.com/StevensND/nfsmw-nx), the SDK's Nintendo Switch layer.
- **hedge-dev** — [XenosRecomp](https://github.com/hedge-dev/XenosRecomp).
- **fincs** — deko3d and uam.
- **devkitPro** and **switchbrew** — libnx and homebrew development tools.
- **Google** — the Roboto font used in the legal notice (Apache License 2.0).
- **Microsoft** — DirectX Shader Compiler (build tool, not included in the NRO).

## Autoria e código-fonte

**Se usares este trabalho, dá crédito a Kabba (kabba536) com um link para este repositório, diz o que alteraste e não o apresentes como teu.** Lê o [AUTHORSHIP.md](AUTHORSHIP.md) antes de reutilizares alguma coisa.

O código está sob a GNU GPL v3 ([LICENSE](LICENSE)), em [`source/`](source/README.md).

## Aviso

*WWE All Stars* e todos os nomes, logótipos e marcas relacionados pertencem aos seus donos (THQ / 2K / WWE). Nintendo Switch é uma marca da Nintendo e Xbox 360 é uma marca da Microsoft. Este é um projeto de fãs independente, não oficial e não comercial, sem ligação nem apoio dos detentores dos direitos, da Nintendo ou da Microsoft.
