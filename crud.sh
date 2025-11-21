#!/bin/bash

DATA_FILE="data.txt"

create() {
    read -p "Nom : " name
    read -p "Email : " email
    echo "$name | $email" >> "$DATA_FILE"
    echo "Entrée ajoutée."
}

update() {
    cat -n "$DATA_FILE"
    read -p "Numéro à modifier : " n
    read -p "Nouveau nom : " name
    read -p "Nouvel email : " email
    sed -i "${n}s/.*/$name | $email/" "$DATA_FILE"
    echo "Entrée mise à jour."
}

delete() {
    cat -n "$DATA_FILE"
    read -p "Numéro à supprimer : " n
    sed -i "${n}d" "$DATA_FILE"
    echo "Entrée supprimée."
}

while true; do
    echo ""
    echo "1) Create"
    echo "2) Update"
    echo "3) Delete"
    echo "4) Quit"
    read -p "> " choice

    case $choice in
        1) create ;;
        2) update ;;
        3) delete ;;
        4) exit 0 ;;
        *) echo "Choix invalide" ;;
    esac
done

