# Termux personalizado

Deja Termux listo para usar con el teclado: temas de colores, fuente con íconos, un banner con tu nombre, prompt lindo y tres programas configurados (ranger, Neovim y cmus). Si querés, también instala opencode (IA para programar).

## Instalar

1. Instalá Termux desde [F-Droid](https://f-droid.org/packages/com.termux/) o desde [GitHub](https://github.com/termux/termux-app/releases) (la versión de Play Store está vieja).
2. Abrí Termux y pegá esta línea:

```bash
curl -fsSL https://raw.githubusercontent.com/ulises47123/termux-personalizado/main/instalar.sh | bash
```

3. Te pregunta dos cosas: el **nombre** que querés en el banner y si querés **opencode**. Después hace todo solo (tarda unos minutos).
4. Al final aceptá el permiso de archivos, escribí `exit` y abrí Termux de nuevo.

Para no contestar preguntas:

```bash
curl -fsSL https://raw.githubusercontent.com/ulises47123/termux-personalizado/main/instalar.sh | NOMBRE="Ana" OPENCODE=s bash
```

Se puede volver a correr cuando quieras: reemplaza la configuración anterior.

## Qué instala

| Qué | Para qué |
| --- | --- |
| ranger | explorador de archivos en columnas |
| Neovim | editor con tema Catppuccin, buscador (fzf-lua), árbol de carpetas y ayuda de teclas |
| cmus | reproductor de música (con el audio de Android ya configurado) |
| yt-dlp + ffmpeg | bajar videos y música |
| fzf, ripgrep, fd, zoxide, eza, bat | buscar, saltar de carpeta y listar con íconos |
| starship, figlet, fastfetch | prompt, banner y datos del celular |
| opencode (opcional) | IA para programar, corre dentro de un Debian de 64 bits |

## Comandos

| Comando | Qué hace |
| --- | --- |
| `ayuda` | muestra todos los comandos y atajos |
| `tema` | elegir colores: catppuccin, dracula, tokyonight, gruvbox, nord, rosepine |
| `nombre "Ana"` | cambiar el nombre del banner |
| `r` | abre ranger |
| `v archivo` | abre el archivo en Neovim |
| `cmus` | abre el reproductor |
| `ytv URL` / `yta URL` | baja video / audio mp3 a la carpeta Download |

### Teclas principales

- **ranger:** `j` `k` moverse, `l` entrar, `h` volver, `yy` copiar, `pp` pegar, `cw` renombrar, `/` buscar, `q` salir.
- **Neovim:** `i` escribir, `Esc` volver al modo normal, `espacio w` guardar, `espacio f` buscar archivos, `espacio e` árbol, `espacio q` salir.
- **cmus:** `5` explorar, `a` agregar carpeta, `2` biblioteca, `Enter` reproducir, `c` pausa, `b` / `z` siguiente / anterior, `+` / `-` volumen, `q` salir.

## Créditos

- Fuente [JetBrains Mono Nerd Font](https://www.nerdfonts.com/) (licencia OFL, ver `archivos/fuente/OFL.txt`).
- Colores [Catppuccin](https://catppuccin.com/) y los demás temas de sus autores.
