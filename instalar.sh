#!/data/data/com.termux/files/usr/bin/bash
# Termux personalizado: herramientas, temas, fuente con íconos, banner con tu nombre,
# prompt, ranger, Neovim, cmus con audio y (opcional) opencode.
#
# Uso (en Termux):
#   curl -fsSL https://raw.githubusercontent.com/ulises47123/termux-personalizado/main/instalar.sh | bash
#
# Sin preguntas:  ... | NOMBRE="Ana" OPENCODE=s bash
# Se puede volver a correr: reemplaza la configuración anterior por la nueva.
set -e

REPO="https://github.com/ulises47123/termux-personalizado"
export DEBIAN_FRONTEND=noninteractive
APT="apt-get -y -o Dpkg::Options::=--force-confnew -o Dpkg::Options::=--force-confdef"

V='\033[38;2;203;166;247m'; A='\033[38;2;137;180;250m'; R='\033[38;2;243;139;168m'; N='\033[0m'
paso() { printf "\n${V}== %s${N}\n" "$1"; }
aviso() { printf "${R}%s${N}\n" "$1"; }

if [ -z "$PREFIX" ] || [ ! -d /data/data/com.termux ]; then
  echo "Este script es para Termux (Android)."; exit 1
fi

# read desde la terminal, aunque el script llegue por una tubería (curl | bash)
preguntar() {
  local r=""
  if [ -r /dev/tty ]; then read -r -p "$1" r </dev/tty || true; fi
  printf '%s' "$r"
}

printf "${V}+--------------------------------+\n|   Termux personalizado         |\n|   ranger · Neovim · cmus       |\n+--------------------------------+${N}\n\n"

NOMBRE="${NOMBRE:-}"
[ -z "$NOMBRE" ] && NOMBRE=$(preguntar "Nombre para el banner (Enter = Termux): ")
[ -z "$NOMBRE" ] && NOMBRE="Termux"
OPENCODE="${OPENCODE:-}"
[ -z "$OPENCODE" ] && OPENCODE=$(preguntar "¿Instalar opencode, IA para programar? Ocupa unos 700 MB [s/N]: ")
case "$OPENCODE" in s|S|si|sí|Si|SI|y|Y) OPENCODE=s ;; *) OPENCODE=n ;; esac
echo "Banner: $NOMBRE   opencode: $OPENCODE"

# ------------------------------------------------------------------ paquetes
paso "Repositorio rápido (espejo oficial de Cloudflare)"
echo "deb https://packages-cf.termux.dev/apt/termux-main stable main" > "$PREFIX/etc/apt/sources.list"
$APT update || $APT update
paso "Actualizando Termux"
$APT full-upgrade
paso "Instalando herramientas"
$APT install git curl wget yt-dlp ffmpeg fzf ranger neovim figlet fastfetch starship \
  eza bat ripgrep fd zoxide htop tmux tree unzip nodejs-lts python cmus pulseaudio

# ------------------------------------------------------------------ archivos del repo
if [ -n "$TP_DIR" ] && [ -d "$TP_DIR/archivos" ]; then
  D="$TP_DIR/archivos"
else
  paso "Bajando temas, fuente y configuración"
  T="${TMPDIR:-$PREFIX/tmp}/termux-personalizado"
  rm -rf "$T"
  git clone --depth 1 -q "$REPO" "$T"
  D="$T/archivos"
fi

paso "Fuente con íconos (JetBrainsMono Nerd Font)"
mkdir -p ~/.termux
cp "$D/fuente/JetBrainsMonoNerdFont-Regular.ttf" ~/.termux/font.ttf

paso "Temas de colores"
mkdir -p ~/.termux/temas
cp "$D"/temas/*.properties ~/.termux/temas/
cp ~/.termux/temas/catppuccin.properties ~/.termux/colors.properties

cat > "$PREFIX/bin/tema" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
# tema            -> elegir con fzf
# tema <nombre>   -> aplicar directo
dir="$HOME/.termux/temas"
t="$1"
[ -z "$t" ] && t=$(ls "$dir" | sed 's/\.properties$//' | fzf --prompt="Tema > " --height=40% --reverse)
[ -z "$t" ] && exit 0
[ -f "$dir/$t.properties" ] || { echo "No existe el tema: $t"; ls "$dir" | sed 's/\.properties$//'; exit 1; }
cp "$dir/$t.properties" "$HOME/.termux/colors.properties"
termux-reload-settings
echo "Tema aplicado: $t"
EOF
chmod +x "$PREFIX/bin/tema"

paso "Teclas extra"
cat > ~/.termux/termux.properties <<'EOF'
extra-keys = [['ESC','/','-','|','HOME','UP','END','PGUP'], \
              ['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN','~']]
bell-character = ignore
terminal-cursor-style = bar
terminal-cursor-blink-rate = 600
EOF

# ------------------------------------------------------------------ banner y prompt
paso "Banner con tu nombre"
: > "$PREFIX/etc/motd"
printf 'NOMBRE_BANNER=%q\n' "$NOMBRE" > ~/.banner-nombre
cat > ~/.banner.sh <<'EOF'
# Banner al abrir Termux (el nombre se cambia con: nombre "Otro")
NOMBRE_BANNER="Termux"
[ -f ~/.banner-nombre ] && . ~/.banner-nombre
printf '\033[38;2;203;166;247m'
figlet -f slant "$NOMBRE_BANNER" 2>/dev/null || echo "$NOMBRE_BANNER"
printf '\033[0m'
fastfetch --logo none --disk-folders /storage/emulated -s OS:Kernel:Uptime:Packages:Memory:Disk:Battery 2>/dev/null
printf '\033[38;2;137;180;250m%s\033[0m\n' "comandos: ayuda | tema | nombre | ranger | nvim | cmus | yt-dlp"
EOF

cat > "$PREFIX/bin/nombre" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
# nombre "Tu nombre"  -> cambia el nombre del banner
n="$*"
[ -z "$n" ] && { read -r -p "Nombre nuevo: " n; }
[ -z "$n" ] && exit 0
printf 'NOMBRE_BANNER=%q\n' "$n" > "$HOME/.banner-nombre"
echo "Listo. Así queda:"
figlet -f slant "$n" 2>/dev/null || echo "$n"
EOF
chmod +x "$PREFIX/bin/nombre"

mkdir -p ~/.config
cat > ~/.config/starship.toml <<'EOF'
palette = "catppuccin"
add_newline = false
format = "$directory$git_branch$git_status$python$nodejs$cmd_duration$line_break$character"
[character]
success_symbol = "[❯](bold mauve)"
error_symbol = "[❯](bold red)"
[directory]
style = "bold lavender"
truncation_length = 3
[git_branch]
style = "bold pink"
[cmd_duration]
min_time = 2000
style = "yellow"
[palettes.catppuccin]
mauve = "#cba6f7"
lavender = "#b4befe"
pink = "#f5c2e7"
red = "#f38ba8"
EOF

# .bashrc: bloque propio; si ya existía se reemplaza
touch ~/.bashrc
sed -i '/# >>> personalizacion >>>/,/# <<< personalizacion <<</d' ~/.bashrc
cat >> ~/.bashrc <<'EOF'
# >>> personalizacion >>>
[ -n "$PS1" ] && [ -z "$BANNER_MOSTRADO" ] && { export BANNER_MOSTRADO=1; source ~/.banner.sh; }
eval "$(starship init bash)"
eval "$(zoxide init bash)"
[ -f "$PREFIX/share/fzf/key-bindings.bash" ] && source "$PREFIX/share/fzf/key-bindings.bash"
[ -f "$PREFIX/share/fzf/completion.bash" ] && source "$PREFIX/share/fzf/completion.bash"
export EDITOR=nvim VISUAL=nvim
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_DEFAULT_OPTS='--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 --height=50% --reverse'
alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git --group-directories-first'
alias la='eza -la --icons --group-directories-first'
alias cat='bat --paging=never --style=plain'
alias v='nvim'
alias r='ranger'
alias cdd='cd /sdcard/Download'
# bajar video o música: ytv URL / yta URL (quedan en Download)
alias ytv='yt-dlp -f "bv*[height<=1080]+ba/b" -o "/sdcard/Download/%(title)s.%(ext)s"'
alias yta='yt-dlp -x --audio-format mp3 -o "/sdcard/Download/%(title)s.%(ext)s"'
# cmus necesita el servidor de audio prendido
cmus() { pulseaudio --check 2>/dev/null || pulseaudio --start --exit-idle-time=-1 2>/dev/null; command cmus "$@"; }
ayuda() {
  cat <<'AYUDA'
tema            elegir colores (catppuccin, dracula, tokyonight, gruvbox, nord, rosepine)
nombre "Ana"    cambiar el nombre del banner
r / ranger      archivos: j k moverse, l entrar, h volver, yy pp copiar/pegar, cw renombrar, q salir
v / nvim        editor: i escribir, Esc salir de escribir, espacio+w guardar, espacio+f buscar, espacio+q salir
cmus            música: 5 explorar, a agregar carpeta, 2 biblioteca, Enter play, c pausa, b z sig/ant, q salir
ytv URL         bajar video a Download     yta URL   bajar audio mp3
opencode        IA para programar en la carpeta actual (si la instalaste)
Ctrl+R          buscar en el historial (fzf)   Ctrl+T   elegir archivo (fzf)
z carpeta       saltar a una carpeta usada antes
ll / la         listar con íconos           cdd       ir a Download
AYUDA
}
# <<< personalizacion <<<
EOF

# ------------------------------------------------------------------ programas
paso "ranger"
mkdir -p ~/.config/ranger
cat > ~/.config/ranger/rc.conf <<'EOF'
set preview_images false
set show_hidden false
set draw_borders both
set colorscheme default
set line_numbers relative
map <DELETE> console delete
EOF

paso "Neovim (plugins: tema, buscador, árbol de archivos)"
mkdir -p ~/.config/nvim
cp "$D/nvim/init.lua" ~/.config/nvim/init.lua
nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || aviso "Los plugins de Neovim terminan de bajar la primera vez que lo abras."

paso "cmus con audio"
if [ "$(getprop ro.build.version.sdk 2>/dev/null || echo 0)" -ge 26 ]; then
  sed -i 's/module-sles-sink/module-aaudio-sink/g' "$PREFIX/etc/pulse/default.pa" || true
fi
mkdir -p ~/.config/cmus
grep -qs 'output_plugin' ~/.config/cmus/rc || echo 'set output_plugin=pulse' >> ~/.config/cmus/rc

# ------------------------------------------------------------------ opencode (opcional)
instalar_opencode() {
  paso "opencode (Debian 64 bits dentro de Termux)"
  $APT install proot-distro util-linux
  # Termux puede ser de 32 bits en un celular de 64: setarch fuerza 64 bits
  if ! setarch linux64 uname -m 2>/dev/null | grep -q aarch64; then
    aviso "Este celular no es de 64 bits (ARM64): opencode no se puede instalar."
    return 0
  fi
  local arq
  arq=$(setarch linux64 proot-distro login debian -- dpkg --print-architecture 2>/dev/null || echo ninguna)
  if [ "$arq" != "arm64" ]; then
    proot-distro remove debian >/dev/null 2>&1 || true
    setarch linux64 proot-distro install debian
  fi
  setarch linux64 proot-distro login debian --termux-home -- bash -c \
    'export DEBIAN_FRONTEND=noninteractive; apt-get update -y >/dev/null && apt-get install -y ca-certificates git ripgrep curl >/dev/null'
  local tmp="${TMPDIR:-$PREFIX/tmp}/opencode-dl"
  rm -rf "$tmp"; mkdir -p "$tmp" "$HOME/.opencode/bin"
  curl -fL --progress-bar -o "$tmp/oc.tgz" \
    "https://github.com/anomalyco/opencode/releases/latest/download/opencode-linux-arm64.tar.gz"
  tar -xzf "$tmp/oc.tgz" -C "$tmp"
  mv -f "$(find "$tmp" -type f -name opencode | head -1)" "$HOME/.opencode/bin/opencode"
  chmod +x "$HOME/.opencode/bin/opencode"
  rm -rf "$tmp"
  cat > "$PREFIX/bin/opencode" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
# Lanza opencode dentro de Debian 64 bits (proot), en la misma carpeta donde estás.
dir="$PWD"
case "$dir" in
  "$HOME"*) dir="/root${dir#$HOME}" ;;
  /sdcard*|/storage/emulated/0*) dir="/sdcard${dir#/storage/emulated/0}"; dir="${dir/#\/sdcard\/sdcard//sdcard}" ;;
  *) dir="/root" ;;
esac
exec setarch linux64 proot-distro login debian --termux-home --shared-tmp --work-dir "$dir" -- /root/.opencode/bin/opencode "$@"
EOF
  chmod +x "$PREFIX/bin/opencode"
  opencode --version >/dev/null 2>&1 && echo "opencode $(opencode --version) listo" || aviso "opencode quedó instalado pero no arrancó; probá abrirlo con: opencode"
}
if [ "$OPENCODE" = s ]; then
  if [ -x "$HOME/.opencode/bin/opencode" ] && opencode --version >/dev/null 2>&1; then
    paso "opencode ya estaba instalado ($(opencode --version))"
  else
    instalar_opencode
  fi
fi

# ------------------------------------------------------------------ final
[ -n "$T" ] && rm -rf "$T"
termux-reload-settings 2>/dev/null || true
if [ ! -d ~/storage ]; then
  paso "Permiso para ver tus archivos (aceptá el aviso de Android)"
  termux-setup-storage || true
fi
printf "\n${V}Listo, %s.${N} Cerrá Termux (escribí exit) y abrilo de nuevo para ver el banner.\n" "$NOMBRE"
printf "${A}Escribí ayuda para ver los comandos.${N}\n"
