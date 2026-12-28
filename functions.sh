# shellcheck shell=bash
# Colored output for the setup scripts.

prt() {
    echo "$(tput setaf 2)$1$(tput sgr0)"
}

prt_warn() {
    echo "$(tput setaf 5)$1$(tput sgr0)"
}
