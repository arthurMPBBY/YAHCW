<div align="center">

# YAHCW

**Cantos ativos para o Windows, escritos inteiramente em [Blood](https://github.com/anomalyco/blood).**

Jogue o mouse num canto. Todas as janelas voam para o lugar, ao vivo.

[English](README.md)

![Janelas voam para uma grade, a busca deixa só uma e o Enter vai até ela](docs/demo.gif)

</div>

## O que faz

- **Visão geral ao vivo.** As janelas da grade são as de verdade, com vídeo tocando e página rolando.
- **Busca digitando.** Sem clicar em nada e sem ligar para acentos.
- **Brilho do monitor**, enviado direto a ele por DDC/CI.
- **Volume e saída de som**, com um clique para ir da caixa para o fone.
- **Quieto quando precisa.** Os cantos não disparam com botão do mouse apertado, jogo prendendo o cursor ou Windows pedindo permissão.

Um `.exe` só. Sem .NET, sem Electron, sem programa auxiliar, sem instalador.

## Usar

**[Baixe o YAHCW.exe](https://github.com/arthurMPBBY/YAHCW/releases/latest/download/YAHCW.exe)** e abra. Ele fica na bandeja. O arquivo não é assinado, então o Windows pode avisar na primeira vez. Também dá para [compilar](#compilar).

| | |
|---|---|
| Canto superior esquerdo ou inferior direito, ou `Ctrl+Alt+Espaço` | Abre a visão geral |
| Digitar | Busca |
| Setas, `Tab`, roda do mouse | Anda entre as janelas |
| `Enter` ou clique | Vai para a janela |
| Clique do meio ou `Ctrl+W` | Fecha a janela |
| Roda sobre um controle | Brilho ou volume |
| `Esc` | Limpa a busca e depois sai |

Se outro programa já usa o atalho, o YAHCW tenta `Ctrl+Shift+Espaço` e avisa.

## Compilar

Precisa do [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22), LLVM, Visual Studio C++ Build Tools e PowerShell 7.

```powershell
blood test
pwsh scripts/build.ps1   # dist\YAHCW.exe
```

Medições, configurações, arquitetura e limites estão no [README em inglês](README.md).

## Licença

[MIT](LICENSE).
