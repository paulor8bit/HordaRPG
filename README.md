# Horda RPG

<img src="docs/icone.png" width="96" align="right">

Jogo de batalha **roguelike de cartas contra hordas**, em pixel art 16-bit, inspirado em Magic: The Gathering e Vampire Survivors. Feito em Lua com o [LÖVE 11.5](https://love2d.org/) para Android (também roda no PC).

![Batalha](docs/batalha.png)

## Download

Baixe o **HordaRPG.apk** na página de [Releases](../../releases/latest) e instale no Android (é preciso permitir a instalação de apps de fontes desconhecidas).

## Como jogar

- O **herói** (um gato aventureiro) ataca sozinho o inimigo mais próximo. **Arraste o dedo** na arena para movê-lo.
- A **horda** avança pela direita: goblins, esqueletos, morcegos, diabretes, orcs e um **chefe gigante** por onda. São 10 ondas.
- **Cartas**: toque numa carta para ver a descrição e toque de novo para jogá-la. Feitiços de alvo (Raio Solar, Fogo Arcano) são lançados tocando no ponto da arena.
  - **Criaturas** lutam ao seu lado · **Feitiços** causam dano, curam ou invocam fichas · **Terrenos** aumentam a mana · **Artefatos** dão bônus permanentes.
- A **mana** recarrega com o tempo; cada carta jogada deixa o espaço em recarga até a próxima ser comprada do baralho.
- Habilidades do herói: **NOVA** (explosão em área) e **FÚRIA** (ataque 3x mais rápido).
- Ao fim de cada onda, escolha **1 de 3 cartas** para adicionar ao baralho.

| Chefe e feitiço Tempestade | Recompensa entre ondas |
|---|---|
| ![Chefe](docs/chefe.png) | ![Recompensa](docs/recompensa.png) |

Toda a arte (sprites, cenário, cartas, fonte com acentos) e todos os sons e a música são **gerados por código**: o jogo não usa arquivos de imagem nem de áudio.

## Rodar no PC

Instale o [LÖVE 11.5](https://love2d.org/) e rode:

```bash
love game
```

No PC, os números `1`–`5` selecionam/jogam cartas, `Q`/`E` usam as habilidades e `Esc` pausa.

## Gerar o APK

O `build.sh` pega o APK oficial do LÖVE 11.5 para Android (baixado automaticamente na primeira vez, com checksum verificado), coloca o jogo dentro como `assets/game.love`, troca nome, pacote (`com.hordarpg.jogo`) e ícone, e assina. Não precisa de Android Studio nem de Gradle.

Requisitos: `python3`, um JDK (`keytool`), `zipalign` e `apksigner` (Android SDK build-tools, no `PATH` ou em `$ANDROID_HOME`) e `curl` ou `wget`. Funciona em Linux, macOS, WSL e Termux.

```bash
./build.sh                               # gera build/HordaRPG.apk
COPY_APK_TO=~/Downloads ./build.sh       # e copia o APK para uma pasta
KEYSTORE=minha.jks KS_ALIAS=alias KS_PASS=senha ./build.sh   # assina com sua chave
```

Na primeira vez, se não houver chave, o script cria `hordarpg.keystore` (ignorada pelo git). Guarde-a: só APKs assinados com a mesma chave instalam por cima de uma versão já instalada.

Exemplos para instalar as ferramentas:

- **Debian/Ubuntu**: `sudo apt install python3 default-jdk-headless apksigner zipalign`
- **Termux**: `pkg install python openjdk-17 apksigner` (o `zipalign` vem do pacote `aapt`)
- **Outros**: instale as build-tools do Android SDK e defina `ANDROID_HOME`.

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `game/main.lua` | batalha, IA das unidades, HUD, cartas e controles de toque |
| `game/art.lua` | sprites em pixel art e cenário procedural |
| `game/data.lua` | cartas, inimigos, chefes e ondas |
| `game/font.lua` | fonte bitmap 5x7 com acentos do português |
| `game/sfx.lua` | efeitos sonoros e música chiptune |
| `tools/patch_apk.py` | transforma o APK do LÖVE no APK do jogo (manifesto binário e `resources.arsc`) |
| `tools/icon/` | gerador do ícone (`cd tools/icon && love .`) |

Testes automáticos com capturas de tela: `cd game && HORDA_TEST=2 love .` (as imagens vão para a pasta de dados do LÖVE).
