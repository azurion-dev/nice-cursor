# Nice Cursor (editável)

Lib de cursor customizado para HaxeFlixel / OpenFL.

## Como trocar as imagens dos cursores

### Jeito 1 — mais fácil
Substitua os PNGs em:

```
assets/images/cursor/
  default.png
  pointer.png
  grabbing.png
  cross.png
  text-field.png
  loading.png
```

### Jeito 2 — editar os paths
Abra `cursor/config/CursorConstants.hx` e mude o campo `graphic` de cada config.

### Jeito 3 — em runtime (qualquer imagem)
```haxe
// sobrescreve um estilo existente
Cursor.setCustomConfig(CursorStyle.Pointer, {
    graphic: "assets/meu-jogo/cursor-legal.png",
    color: 0xFFFFFFFF,
    scale: 1.5,
    xOffset: 0,
    yOffset: 0
});
Cursor.cursorStyle = CursorStyle.Pointer;

// ou carrega qualquer imagem na hora (sem CursorStyle)
Cursor.loadCustom({
    graphic: "assets/images/outro-cursor.png",
    scale: 1,
    xOffset: 2,
    yOffset: 2
});
```

## Uso básico

```haxe
import cursor.Cursor;
import cursor.config.CursorStyle;

Cursor.show();
Cursor.cursorStyle = CursorStyle.Pointer;
Cursor.cursorStyle = CursorStyle.Loading;
Cursor.hide();
```

Estilos: `Default`, `Pointer`, `Grab`, `Cross`, `Text`, `Loading`.

## HaxeUI

```haxe
Cursor.init();
Cursor.show();
```

## Instalação

```sh
haxelib install nice-cursor
```

No `Project.xml`:
```xml
<haxelib name="nice-cursor" />
```
