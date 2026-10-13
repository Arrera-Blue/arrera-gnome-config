#!/bin/bash
# ==============================================================================
# switch_flavor.sh - Sélecteur des 3 saveurs de bureau pour Arrera Blue
#
# Saveur 1 : Barre unique inférieure (Style Windows / Chrome OS)
# Saveur 2 : Bureau moderne (Top Bar en haut + Dock flottant bleu au centre)
# Saveur 3 : Barre latérale droite en tuiles détachées (Island Mode)
#
# Utilisation :
#   ./switch_flavor.sh          -> Mode interactif
#   ./switch_flavor.sh 1        -> Appliquer la Saveur 1 (Windows / Chrome OS)
#   ./switch_flavor.sh 2        -> Appliquer la Saveur 2 (Bureau moderne)
#   ./switch_flavor.sh 3        -> Appliquer la Saveur 3 (Barre latérale droite)
#   ./switch_flavor.sh status   -> Afficher la saveur et configuration actuelle
#   ./switch_flavor.sh reset    -> Réinitialiser les paramètres par défaut
# ==============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"

# Identifiants des schémas GSettings
SCHEMA_DOCK="org.gnome.shell.extensions.dock"
SCHEMA_TOPBAR="org.gnome.shell.extensions.top-bar"
SCHEMA_APPMENU="org.gnome.shell.extensions.app-menu"

# Détection des dossiers de schémas (local ou système)
find_schema_dir() {
    local ext="$1"
    for dir in \
        "$SCRIPT_DIR/$ext" \
        "/usr/share/gnome-shell/extensions/$ext" \
        "${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$ext"; do
        if [ -d "$dir/schemas" ]; then
            echo "$dir"
            return
        fi
    done
    echo "$SCRIPT_DIR/$ext"
}

DIR_DOCK="$(find_schema_dir "dock@linux.arrera-software.fr")"
DIR_TOPBAR="$(find_schema_dir "top-bar@linux.arrera-software.fr")"
DIR_APPMENU="$(find_schema_dir "app-menu@linux.arrera-software.fr")"

# Couleurs du terminal
GREEN="\033[0;32m"
BLUE="\033[0;34m"
CYAN="\033[0;36m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
BOLD="\033[1m"
RESET="\033[0m"

# Compilation des schémas si nécessaire
ensure_schemas_compiled() {
    [ -d "$DIR_DOCK/schemas" ] && glib-compile-schemas "$DIR_DOCK/schemas" 2>/dev/null || true
    [ -d "$DIR_TOPBAR/schemas" ] && glib-compile-schemas "$DIR_TOPBAR/schemas" 2>/dev/null || true
    [ -d "$DIR_APPMENU/schemas" ] && glib-compile-schemas "$DIR_APPMENU/schemas" 2>/dev/null || true
}

# Fonctions de lecture / écriture GSettings
get_val() {
    local schema="$1"
    local schemadir="$2"
    local key="$3"
    local val=""

    if gsettings list-schemas 2>/dev/null | grep -qx "$schema"; then
        val=$(gsettings get "$schema" "$key" 2>/dev/null || true)
    elif [ -d "$schemadir" ]; then
        val=$(gsettings --schemadir "$schemadir" get "$schema" "$key" 2>/dev/null || true)
    fi

    if [ -z "$val" ]; then
        local dconf_path="/$(echo "$schema" | tr '.' '/')/$key"
        val=$(dconf read "$dconf_path" 2>/dev/null || true)
    fi
    echo "$val" | tr -d "'"
}

set_val() {
    local schema="$1"
    local schemadir="$2"
    local key="$3"
    local val="$4"

    if gsettings list-schemas 2>/dev/null | grep -qx "$schema"; then
        gsettings set "$schema" "$key" "$val" 2>/dev/null || true
    elif [ -d "$schemadir" ]; then
        gsettings --schemadir "$schemadir" set "$schema" "$key" "$val" 2>/dev/null || true
    fi

    local dconf_path="/$(echo "$schema" | tr '.' '/')/$key"
    dconf write "$dconf_path" "$val" 2>/dev/null || true
}

set_dock()    { set_val "$SCHEMA_DOCK"    "$DIR_DOCK/schemas"    "$1" "$2"; }
set_topbar()  { set_val "$SCHEMA_TOPBAR"  "$DIR_TOPBAR/schemas"  "$1" "$2"; }
set_appmenu() { set_val "$SCHEMA_APPMENU" "$DIR_APPMENU/schemas" "$1" "$2"; }

get_dock()    { get_val "$SCHEMA_DOCK"    "$DIR_DOCK/schemas"    "$1"; }
get_topbar()  { get_val "$SCHEMA_TOPBAR"  "$DIR_TOPBAR/schemas"  "$1"; }
get_appmenu() { get_val "$SCHEMA_APPMENU" "$DIR_APPMENU/schemas" "$1"; }

# Activer les extensions Arrera et compagnons par défaut
enable_extensions() {
    local exts=(
        "dock@linux.arrera-software.fr"
        "top-bar@linux.arrera-software.fr"
        "app-menu@linux.arrera-software.fr"
        "GPaste@gnome-shell-extensions.gnome.org"
        "appindicatorsupport@rgcjonas.gmail.com"
        "forge@jmmaranan.com"
    )

    for ext in "${exts[@]}"; do
        if command -v gnome-extensions >/dev/null 2>&1; then
            gnome-extensions enable "$ext" 2>/dev/null || true
        fi
    done
}

# Détection de la saveur actuelle
detect_current_flavor() {
    local pos=$(get_dock "position")
    local island=$(get_dock "island-mode")
    local hide_top=$(get_topbar "hide-top-bar")
    local always_bar=$(get_dock "always-bar-mode")
    local show_qs=$(get_dock "show-quick-settings")

    if [ "$pos" = "right" ] || [ "$island" = "true" ]; then
        echo "3"
    elif [ "$hide_top" = "true" ] && { [ "$always_bar" = "true" ] || [ "$show_qs" = "true" ]; }; then
        echo "1"
    elif [ "$hide_top" = "false" ] && [ "$pos" = "bottom" ] && [ "$show_qs" = "false" ]; then
        echo "2"
    else
        echo "custom"
    fi
}

get_flavor_name() {
    case "$1" in
        1) echo "Saveur 1 : Barre unique inférieure (Windows / Chrome OS)" ;;
        2) echo "Saveur 2 : Bureau moderne (Top Bar en haut + Dock flottant au centre)" ;;
        3) echo "Saveur 3 : Barre latérale droite (Tuiles détachées / Island Mode)" ;;
        *) echo "Personnalisée / Mixte" ;;
    esac
}

# ------------------------------------------------------------------------------
# APPLICATION DES SAVEURS
# ------------------------------------------------------------------------------

apply_flavor_1() {
    echo -e "${CYAN}==> Application de la ${BOLD}Saveur 1 : Barre unique inférieure (Windows / Chrome OS)${RESET}..."
    ensure_schemas_compiled
    enable_extensions

    # 1. Top Bar : Totalement masquée
    set_topbar "hide-top-bar" "true"

    # 2. Dock : Barre pleine largeur en bas
    set_dock "position" "'bottom'"
    set_dock "always-bar-mode" "true"
    set_dock "extend-on-maximize" "true"
    set_dock "bar-icons-alignment" "'left'"
    set_dock "show-activities-button" "true"
    set_dock "show-date-menu" "true"
    set_dock "show-quick-settings" "true"
    set_dock "clock-position" "'bottom'"
    set_dock "date-format" "'default'"
    set_dock "dark-tiles" "false"
    set_dock "island-mode" "false"
    set_dock "autohide" "false"
    set_dock "theme-mode" "'expressive'"

    # 3. App Menu : Mode compact ancré en bas à gauche façon Menu Démarrer
    set_appmenu "compact-mode" "true"
    set_appmenu "super-key-opens-launcher" "true"
    set_appmenu "replace-gnome-app-menu" "true"
    set_appmenu "theme-mode" "'expressive'"

    echo -e "${GREEN}✔ Saveur 1 appliquée avec succès !${RESET}"
}

apply_flavor_2() {
    echo -e "${CYAN}==> Application de la ${BOLD}Saveur 2 : Bureau moderne (Top Bar + Dock flottant)${RESET}..."
    ensure_schemas_compiled
    enable_extensions

    # 1. Top Bar : Visible en haut avec thème teinté sombre moderne
    set_topbar "hide-top-bar" "false"
    set_topbar "theme" "'tinted-dark'"
    set_topbar "logo-color" "'colored'"
    set_topbar "appindicator-position" "'right'"

    # 2. Dock : Dock flottant bleu / accentué centré en bas
    set_dock "position" "'bottom'"
    set_dock "always-bar-mode" "false"
    set_dock "extend-on-maximize" "true"
    set_dock "bar-icons-alignment" "'center'"
    set_dock "show-activities-button" "false"
    set_dock "show-date-menu" "false"
    set_dock "show-quick-settings" "false"
    set_dock "dark-tiles" "false"
    set_dock "island-mode" "false"
    set_dock "autohide" "false"
    set_dock "theme-mode" "'expressive'"

    # 3. App Menu : Grand lanceur centré au-dessus du dock
    set_appmenu "compact-mode" "false"
    set_appmenu "super-key-opens-launcher" "true"
    set_appmenu "replace-gnome-app-menu" "true"
    set_appmenu "theme-mode" "'expressive'"

    echo -e "${GREEN}✔ Saveur 2 appliquée avec succès !${RESET}"
}

apply_flavor_3() {
    echo -e "${CYAN}==> Application de la ${BOLD}Saveur 3 : Barre latérale droite en tuiles (Island Mode)${RESET}..."
    ensure_schemas_compiled
    enable_extensions

    # 1. Top Bar : Totalement masquée
    set_topbar "hide-top-bar" "true"

    # 2. Dock : Vertical sur le bord droit en tuiles individuelles
    set_dock "position" "'right'"
    set_dock "vertical-alignment" "'top'"
    set_dock "island-mode" "true"
    set_dock "dark-tiles" "true"
    set_dock "show-activities-button" "true"
    set_dock "show-date-menu" "true"
    set_dock "clock-position" "'top'"
    set_dock "show-quick-settings" "true"
    set_dock "always-bar-mode" "false"
    set_dock "extend-on-maximize" "false"
    set_dock "autohide" "false"
    set_dock "theme-mode" "'expressive'"

    # 3. App Menu : Ancré verticalement face à la tuile de grille
    set_appmenu "compact-mode" "false"
    set_appmenu "super-key-opens-launcher" "true"
    set_appmenu "replace-gnome-app-menu" "true"
    set_appmenu "theme-mode" "'expressive'"

    echo -e "${GREEN}✔ Saveur 3 appliquée avec succès !${RESET}"
}

reset_defaults() {
    echo -e "${YELLOW}==> Réinitialisation des options GSettings par défaut...${RESET}"
    ensure_schemas_compiled

    if command -v gsettings >/dev/null 2>&1; then
        gsettings reset-recursively "$SCHEMA_DOCK" 2>/dev/null || true
        gsettings reset-recursively "$SCHEMA_TOPBAR" 2>/dev/null || true
        gsettings reset-recursively "$SCHEMA_APPMENU" 2>/dev/null || true
    fi
    echo -e "${GREEN}✔ Réinitialisation terminée !${RESET}"
}

show_status() {
    ensure_schemas_compiled
    local current=$(detect_current_flavor)
    echo -e "${BOLD}==================================================================${RESET}"
    echo -e "           ${CYAN}Arrera Blue - État de la Configuration${RESET}"
    echo -e "${BOLD}==================================================================${RESET}"
    echo -e " Saveur active détectée : ${GREEN}${BOLD}$(get_flavor_name "$current")${RESET}"
    echo ""
    echo -e "${BLUE}▶ Arrera Dock ($SCHEMA_DOCK) :${RESET}"
    echo "   - position              : $(get_dock "position")"
    echo "   - always-bar-mode       : $(get_dock "always-bar-mode")"
    echo "   - bar-icons-alignment   : $(get_dock "bar-icons-alignment")"
    echo "   - dark-tiles            : $(get_dock "dark-tiles")"
    echo "   - island-mode           : $(get_dock "island-mode")"
    echo "   - vertical-alignment    : $(get_dock "vertical-alignment")"
    echo "   - show-activities-button: $(get_dock "show-activities-button")"
    echo "   - show-quick-settings   : $(get_dock "show-quick-settings")"
    echo "   - show-date-menu        : $(get_dock "show-date-menu")"
    echo "   - clock-position        : $(get_dock "clock-position")"
    echo ""
    echo -e "${BLUE}▶ Arrera Top Bar ($SCHEMA_TOPBAR) :${RESET}"
    echo "   - hide-top-bar          : $(get_topbar "hide-top-bar")"
    echo "   - theme                 : $(get_topbar "theme")"
    echo "   - logo-color            : $(get_topbar "logo-color")"
    echo ""
    echo -e "${BLUE}▶ Arrera App Menu ($SCHEMA_APPMENU) :${RESET}"
    echo "   - compact-mode          : $(get_appmenu "compact-mode")"
    echo "   - super-key-opens-launcher: $(get_appmenu "super-key-opens-launcher")"
    echo -e "${BOLD}==================================================================${RESET}"
}

# ------------------------------------------------------------------------------
# INTERFACE INTERACTIVE
# ------------------------------------------------------------------------------

interactive_menu() {
    ensure_schemas_compiled
    while true; do
        clear
        local current=$(detect_current_flavor)
        echo -e "${BOLD}==================================================================${RESET}"
        echo -e "       ${CYAN}${BOLD}Arrera Blue - Sélecteur des 3 Saveurs de Bureau${RESET}"
        echo -e "${BOLD}==================================================================${RESET}"
        echo -e " Saveur actuelle : ${GREEN}${BOLD}$(get_flavor_name "$current")${RESET}"
        echo "------------------------------------------------------------------"
        echo -e " ${BOLD}1)${RESET} ${BOLD}Saveur 1 : Barre unique inférieure${RESET} (Windows / Chrome OS)"
        echo "    • Dock barre pleine largeur en bas avec icônes à gauche"
        echo "    • Logo Arrera au début, Menu Démarrer compact"
        echo "    • Quick Settings, GPaste & overflow AppIndicator à droite"
        echo "    • Barre supérieure masquée"
        echo ""
        echo -e " ${BOLD}2)${RESET} ${BOLD}Saveur 2 : Bureau moderne${RESET} (macOS / Ubuntu classique)"
        echo "    • Barre supérieure complète en haut (Logo, Horloge, Contrôles)"
        echo "    • Dock flottant centré en bas (Pilule Material 3 expressive)"
        echo "    • Grand lanceur d'applications centré"
        echo ""
        echo -e " ${BOLD}3)${RESET} ${BOLD}Saveur 3 : Barre latérale droite${RESET} (Tuiles / Island Mode)"
        echo "    • Dock vertical à droite ancré en haut sous les fenêtres"
        echo "    • Tuiles sombres détachées flottantes sur le fond d'écran"
        echo "    • Logo -> Horloge compacte -> Grille 9 pts -> Applications"
        echo "    • Tuile Paramètres Rapides compacte, barre supérieure masquée"
        echo "------------------------------------------------------------------"
        echo -e " ${BOLD}s)${RESET} Afficher l'état détaillé de la configuration"
        echo -e " ${BOLD}r)${RESET} Réinitialiser toutes les options par défaut"
        echo -e " ${BOLD}q)${RESET} Quitter"
        echo -e "${BOLD}==================================================================${RESET}"
        read -p " Choisissez une saveur à appliquer [1-3, s, r, q] : " CHOIX

        case "$CHOIX" in
            1)
                apply_flavor_1
                read -p " Appuyez sur Entrée pour continuer..." _
                ;;
            2)
                apply_flavor_2
                read -p " Appuyez sur Entrée pour continuer..." _
                ;;
            3)
                apply_flavor_3
                read -p " Appuyez sur Entrée pour continuer..." _
                ;;
            s|S)
                clear
                show_status
                read -p " Appuyez sur Entrée pour revenir au menu..." _
                ;;
            r|R)
                reset_defaults
                read -p " Appuyez sur Entrée pour continuer..." _
                ;;
            q|Q)
                echo "Au revoir !"
                exit 0
                ;;
            *)
                echo -e "${RED}Choix invalide.${RESET}"
                sleep 1
                ;;
        esac
    done
}

# ------------------------------------------------------------------------------
# POINT D'ENTREE
# ------------------------------------------------------------------------------

case "$1" in
    1|windows|chromeos|barre)
        apply_flavor_1
        ;;
    2|moderne|modern|macos|ubuntu)
        apply_flavor_2
        ;;
    3|lateral|laterale|island|droite)
        apply_flavor_3
        ;;
    status|etat|info)
        show_status
        ;;
    reset|default)
        reset_defaults
        ;;
    -h|--help|help)
        echo "Utilisation : $0 [1 | 2 | 3 | status | reset]"
        echo ""
        echo "  1, windows, chromeos : Barre unique inférieure"
        echo "  2, moderne, macos    : Bureau moderne (Top Bar + Dock flottant)"
        echo "  3, lateral, island   : Barre latérale droite en tuiles détachées"
        echo "  status               : Affiche les valeurs actuelles des extensions"
        echo "  reset                : Rétablit les valeurs d'origine"
        echo "  (aucun argument)     : Ouvre le menu interactif"
        ;;
    "")
        interactive_menu
        ;;
    *)
        echo -e "${RED}Option inconnue : $1${RESET}"
        echo "Utilisez: $0 [1 | 2 | 3 | status | reset] ou sans argument pour le menu interactif."
        exit 1
        ;;
esac
