<p align="center"><img src="icon/readme.png" width="128" alt="Displace icon"></p>

<h1 align="center">Displace</h1>

<p align="center">Tell macOS where your MacBook sits next to your monitor, in one click.<br>
Diga ao macOS onde o seu MacBook está em relação ao monitor, em um clique.</p>

<p align="center"><a href="#english">English</a> · <a href="#português">Português</a></p>

---

## English

<p align="center"><a href="media/displace-en.mp4"><img src="media/preview-en.gif" width="480" alt="Displace demo: the MacBook moves to the right, the mouse gets stuck, one click in the menu bar fixes it and the cursor crosses proportionally"></a><br><sub>Click to watch the video with sound.</sub></p>

Moved your MacBook to the other side of the desk? Instead of opening **System Settings → Displays → Arrange** every time, click the Displace icon in the menu bar and pick an arrow:

- ← Mac on the left
- → Mac on the right
- ↑ Mac above
- ↓ Mac below

The smaller display is centered on the larger one, and the display with the menu bar stays where it is.

### Proportional mouse

When the two displays have different sizes, macOS only lets the cursor cross where their edges overlap. With **Proportional mouse** on, the whole edge of one display maps to the whole edge of the other: the top corner of your monitor leads to the top corner of your MacBook.

### Install

```sh
brew install --cask manoeltelesps/tap/displace
```

Or download `Displace.zip` from [Releases](https://github.com/manoeltelesps/displace/releases), unzip it and move `Displace.app` to Applications.

> Displace is not notarized yet. If macOS says it can't verify the app, right-click it and choose **Open**, or run `xattr -dr com.apple.quarantine /Applications/Displace.app`. The Homebrew cask does this for you.

Requires macOS 13 or later, a MacBook and one external display. The menu follows your macOS language (English or Portuguese).

### Build from source

```sh
git clone https://github.com/manoeltelesps/displace.git
cd displace
./build.sh            # builds, installs to ~/Applications and opens it
./build.sh --no-install
```

Everything is in `main.swift` (AppKit + CoreGraphics, no dependencies).

---

## Português

<p align="center"><a href="media/displace.mp4"><img src="media/preview.gif" width="480" alt="Demonstração do Displace: o MacBook muda para a direita, o mouse trava, um clique na barra de menus resolve e o cursor passa na proporção"></a><br><sub>Clique para ver o vídeo com som.</sub></p>

Mudou o MacBook de lado na mesa? Em vez de abrir **Ajustes do Sistema → Telas → Organizar** toda vez, clique no ícone do Displace na barra de menus e escolha uma seta:

- ← Mac à esquerda
- → Mac à direita
- ↑ Mac em cima
- ↓ Mac embaixo

A tela menor fica centralizada na maior, e a tela com a barra de menus continua onde está.

### Mouse proporcional

Quando as telas têm tamanhos diferentes, o macOS só deixa o cursor passar onde as bordas se encontram. Com o **Mouse proporcional** ligado, a borda inteira de uma tela leva para a borda inteira da outra: o alto do monitor leva para o alto do MacBook.

### Instalar

```sh
brew install --cask manoeltelesps/tap/displace
```

Ou baixe o `Displace.zip` em [Releases](https://github.com/manoeltelesps/displace/releases), descompacte e mova o `Displace.app` para Aplicativos.

> O Displace ainda não é notarizado pela Apple. Se o macOS disser que não consegue verificar o app, clique com o botão direito e escolha **Abrir**, ou rode `xattr -dr com.apple.quarantine /Applications/Displace.app`. A instalação pelo Homebrew já faz isso.

Precisa do macOS 13 ou mais novo, de um MacBook e de um monitor externo. O menu segue o idioma do macOS (português ou inglês).

### Compilar o código

```sh
git clone https://github.com/manoeltelesps/displace.git
cd displace
./build.sh            # compila, instala em ~/Applications e abre
./build.sh --no-install
```

Tudo está no `main.swift` (AppKit e CoreGraphics, sem dependências).

---

## License · Licença

MIT. The app icon and the videos use two CC BY 4.0 models · O ícone e os vídeos usam dois modelos CC BY 4.0: [MacBook Pro 14"](https://sketchfab.com/3d-models/macbook-pro-14-inch-cc4c925785e548a8ab54ff6aac781bc7) by DPM, [Apple Pro Display XDR](https://sketchfab.com/3d-models/apple-pro-display-xdr-d1df9f232006487c90be4adbf9e61bf4) by CG Asura.
