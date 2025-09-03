#!/data/data/com.termux/files/usr/bin/bash
# ===========================================================
# Termux Style by Space Howen
# Gruvbox + Iosevka + Zsh + Neofetch
# ===========================================================

set -e

# ----- Colores -----
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
RESET="\033[0m"

CONFIG_DIR="$HOME/.termux"
ZSHRC="$HOME/.zshrc"
NEOFETCH_CONF="$HOME/.config/neofetch/config.conf"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/Iosevka.zip"

echo -e "${GREEN}Termux Style Installer by Space Howen${RESET}\n"

# ---------- Crear ~/.termux ----------
echo -e "${BLUE}➤ Creando carpeta de configuración...${RESET}"
mkdir -p "$CONFIG_DIR"

# ---------- Aplicar esquema Gruvbox ----------
echo -e "${BLUE}➤ Aplicando tema Gruvbox...${RESET}"
cat > "$CONFIG_DIR/colors.properties" << 'EOF'
background=#282828
foreground=#ebdbb2
cursor=#ebdbb2
color0=#282828
color1=#cc241d
color2=#98971a
color3=#d79921
color4=#458588
color5=#b16286
color6=#689d6a
color7=#a89984
color8=#928374
color9=#fb4934
color10=#b8bb26
color11=#fabd2f
color12=#83a598
color13=#d3869b
color14=#8ec07c
color15=#ebdbb2
EOF

# ---------- Descargar e instalar fuente ----------
echo -e "${BLUE}➤ Instalando fuente Iosevka Nerd Font...${RESET}"
TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"
curl -sL "$FONT_URL" -o Iosevka.zip >/dev/null 2>&1
unzip -o Iosevka.zip >/dev/null 2>&1
FONT_FILE=$(find . -type f -iname "*Medium.ttf" | grep -i "IosevkaNerdFont" | head -n 1)
cp "$FONT_FILE" "$CONFIG_DIR/font.ttf"

# ---------- Instalar dependencias ----------
echo -e "${BLUE}➤ Instalando dependencias...${RESET}"
pkg upgrade -y >/dev/null 2>&1
pkg install -y zsh git curl wget neofetch ncurses-utils >/dev/null 2>&1

# ---------- Configurar prompt Powerline ----------
[ ! -f "$ZSHRC" ] && touch "$ZSHRC"
sed -i '/# >>> TERMUX STYLE PROMPT START >>>/,/# <<< TERMUX STYLE PROMPT END <<</d' "$ZSHRC"
cat >> "$ZSHRC" << 'EOF'
# >>> TERMUX STYLE PROMPT START >>>
FG_RESET="%f"
BG_USER="%K{166}%F{0}"
BG_PATH="%K{237}%F{223}"
SEP=""
PROMPT="${BG_USER}  %k%f${BG_PATH}${SEP} %~ %k%f${SEP}
$ "
# <<< TERMUX STYLE PROMPT END <<<
EOF

# ---------- Configurar Neofetch ----------
echo -e "${BLUE}➤ Configurando Neofetch...${RESET}"
mkdir -p "$HOME/.config/neofetch"
cat > "$NEOFETCH_CONF" << 'EOF'
print_info() {
    info title
    info underline
    info "OS" distro
    info "Kernel" kernel
    info "Uptime" uptime
    info "Packages" packages
    info "Shell" shell
    info "Resolution" resolution
    info "CPU" cpu
    info "Memory" memory
    prin ""
    info "Termux Ver" "$(termux-info | grep 'version' | cut -d':' -f2 | xargs)"
    info "Storage Free" "$(df -h /data | awk 'NR==2 {print $4 "B / " $2 "B"}')"
    if command -v termux-battery-status >/dev/null 2>&1; then
        BATTERY=$(termux-battery-status | grep percentage | awk '{print $2}' | tr -d ',')
        info "Battery" "${BATTERY}%"
    fi
}
ascii_distro="macos"
gap=3
image_offset=4
EOF

# ---------- Añadir Neofetch al inicio ----------
sed -i '/# >>> TERMUX STYLE BANNER START >>>/,/# <<< TERMUX STYLE BANNER END <<</d' "$ZSHRC"
cat >> "$ZSHRC" << 'EOF'
# >>> TERMUX STYLE BANNER START >>>
clear
neofetch
# <<< TERMUX STYLE BANNER END <<<
EOF

# ---------- Cambiar shell por defecto ----------
if [ "$SHELL" != "$(command -v zsh)" ]; then
    chsh -s zsh
fi

echo -e "\n${GREEN}✅ Instalación completa.${RESET}"
echo -e "${YELLOW}➡ Cierra Termux y vuelve a abrirlo para aplicar todos los cambios.${RESET}\n"
