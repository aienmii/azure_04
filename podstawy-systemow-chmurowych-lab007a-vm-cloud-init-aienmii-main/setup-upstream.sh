#!/bin/bash
# Dodaje remote "upstream" do repo ucznia i łączy jego historię z szablonem labu.
# Repo ucznia tworzy GitHub Classroom jako kopię szablonu, więc ma osobny root commita.
# Historie łączymy jednorazowo merge'em -s ours (pliki ucznia pozostają bez zmian),
# dzięki czemu kolejne aktualizacje z szablonu zwykły `git merge` scala bez duplikatów.
#
# Użycie (w katalogu repo ucznia): bash setup-upstream.sh <nazwa-szablonu>
#   np. bash setup-upstream.sh lab006b-vm
set -e

if [ -z "${1:-}" ]; then
    echo "Użycie: $0 <nazwa-szablonu>   (np. lab006b-vm)"
    exit 1
fi
if ! git rev-parse --is-inside-work-tree &> /dev/null; then
    echo "Uruchom skrypt w katalogu repo ucznia (git)."
    exit 1
fi

REPO="pk-cloud-basics-2026-27/$1"

read -rp "Protokół upstream: ssh/https [https]: " PROTO
if [ "$PROTO" = "ssh" ]; then
    UPSTREAM_URL="git@github.com:${REPO}.git"
else
    UPSTREAM_URL="https://github.com/${REPO}.git"
fi

if git remote get-url upstream &> /dev/null; then
    git remote set-url upstream "$UPSTREAM_URL"
else
    git remote add upstream "$UPSTREAM_URL"
fi
echo "upstream -> $UPSTREAM_URL"

# Alias z poprzednich wersji skryptu (--allow-unrelated-histories przy każdym merge) usuwamy
git config --unset alias.merge-upstream 2>/dev/null || true

# Konflikty przy merge z szablonem: rerere zapamiętuje rozwiązania, zdiff3 pokazuje bazę
git config rerere.enabled true
git config rerere.autoupdate true
git config merge.conflictStyle zdiff3

git fetch upstream

if git merge-base HEAD upstream/main &> /dev/null; then
    echo "Historia jest już połączona z szablonem."
else
    git merge -s ours --allow-unrelated-histories upstream/main \
        -m "Połącz historię z szablonem ${REPO}"
    echo "Historia połączona z szablonem (krok wykonywany tylko raz)."
fi

echo ""
read -rp "Pobrać i zmergować aktualizacje z szablonu teraz? [y/N]: " DO_MERGE
if [ "$DO_MERGE" = "y" ] || [ "$DO_MERGE" = "Y" ]; then
    git merge upstream/main
else
    echo "Pobranie aktualizacji później:"
    echo "  git fetch upstream"
    echo "  git merge upstream/main"
fi
