#!/bin/bash

# Fichier de données
DATA_FILE="data.txt"

# Fichier de logs
LOG_FILE="crud.log"

# Fonction de logging
log_action() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Fonction Create - Créer une nouvelle entrée
create() {
    echo "=== Création d'une nouvelle entrée ==="
    read -p "Entrez le nom : " name
    read -p "Entrez l'email : " email
    
    if [ -z "$name" ] || [ -z "$email" ]; then
        echo "Erreur : Le nom et l'email sont obligatoires"
        log_action "CREATE FAILED: champs vides"
        return 1
    fi
    
    # Validation email basique
    if [[ ! "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        echo "Erreur : Format d'email invalide"
        log_action "CREATE FAILED: email invalide - $email"
        return 1
    fi
    
    echo "$name|$email|$(date +%Y-%m-%d)" >> "$DATA_FILE"
    echo "✓ Entrée créée avec succès"
    log_action "CREATE: $name - $email"
}

# Fonction Update - Mettre à jour une entrée existante
update() {
    echo "=== Mise à jour d'une entrée ==="
    
    if [ ! -f "$DATA_FILE" ] || [ ! -s "$DATA_FILE" ]; then
        echo "Erreur : Aucune donnée disponible"
        log_action "UPDATE FAILED: pas de données"
        return 1
    fi
    
    echo "Entrées existantes :"
    cat -n "$DATA_FILE"
    echo ""
    
    read -p "Entrez le numéro de ligne à modifier : " line_num
    
    if ! [[ "$line_num" =~ ^[0-9]+$ ]]; then
        echo "Erreur : Numéro de ligne invalide"
        log_action "UPDATE FAILED: numéro invalide"
        return 1
    fi
    
    total_lines=$(wc -l < "$DATA_FILE")
    if [ "$line_num" -lt 1 ] || [ "$line_num" -gt "$total_lines" ]; then
        echo "Erreur : Le numéro de ligne doit être entre 1 et $total_lines"
        log_action "UPDATE FAILED: ligne hors limites"
        return 1
    fi
    
    read -p "Nouveau nom : " new_name
    read -p "Nouvel email : " new_email
    
    if [ -z "$new_name" ] || [ -z "$new_email" ]; then
        echo "Erreur : Le nom et l'email sont obligatoires"
        log_action "UPDATE FAILED: champs vides"
        return 1
    fi
    
    # Validation email
    if [[ ! "$new_email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        echo "Erreur : Format d'email invalide"
        log_action "UPDATE FAILED: email invalide - $new_email"
        return 1
    fi
    
    sed -i "${line_num}s/.*/$new_name|$new_email|$(date +%Y-%m-%d)/" "$DATA_FILE"
    echo "✓ Entrée mise à jour avec succès"
    log_action "UPDATE: ligne $line_num - $new_name"
}

# Fonction Delete - Supprimer une entrée
delete() {
    echo "=== Suppression d'une entrée ==="
    
    if [ ! -f "$DATA_FILE" ] || [ ! -s "$DATA_FILE" ]; then
        echo "Erreur : Aucune donnée disponible"
        log_action "DELETE FAILED: pas de données"
        return 1
    fi
    
    echo "Entrées existantes :"
    cat -n "$DATA_FILE"
    echo ""
    
    read -p "Entrez le numéro de ligne à supprimer : " line_num
    
    if ! [[ "$line_num" =~ ^[0-9]+$ ]]; then
        echo "Erreur : Numéro de ligne invalide"
        log_action "DELETE FAILED: numéro invalide"
        return 1
    fi
    
    total_lines=$(wc -l < "$DATA_FILE")
    if [ "$line_num" -lt 1 ] || [ "$line_num" -gt "$total_lines" ]; then
        echo "Erreur : Le numéro de ligne doit être entre 1 et $total_lines"
        log_action "DELETE FAILED: ligne hors limites"
        return 1
    fi
    
    # Sauvegarder la ligne avant suppression
    deleted_entry=$(sed -n "${line_num}p" "$DATA_FILE")
    
    sed -i "${line_num}d" "$DATA_FILE"
    echo "✓ Entrée supprimée avec succès"
    log_action "DELETE: ligne $line_num - $deleted_entry"
}

# Menu principal
show_menu() {
    echo ""
    echo "====================================="
    echo "    MENU - Gestion des données"
    echo "====================================="
    echo "1. Créer une entrée (Create)"
    echo "2. Mettre à jour une entrée (Update)"
    echo "3. Supprimer une entrée (Delete)"
    echo "4. Afficher toutes les entrées"
    echo "5. Afficher les logs"
    echo "6. Quitter"
    echo "====================================="
}

# Fonction pour afficher les données
show_all() {
    echo "=== Toutes les entrées ==="
    if [ -f "$DATA_FILE" ] && [ -s "$DATA_FILE" ]; then
        echo ""
        printf "%-4s | %-20s | %-30s | %-12s\n" "No" "Nom" "Email" "Date"
        echo "---------------------------------------------------------------------"
        cat -n "$DATA_FILE" | while IFS='|' read -r num name email date; do
            printf "%-4s | %-20s | %-30s | %-12s\n" "$num" "$name" "$email" "$date"
        done
    else
        echo "Aucune donnée disponible"
        log_action "SHOW: aucune donnée"
    fi
}

# Fonction pour afficher les logs
show_logs() {
    echo "=== Dernières actions (logs) ==="
    if [ -f "$LOG_FILE" ] && [ -s "$LOG_FILE" ]; then
        tail -n 10 "$LOG_FILE"
    else
        echo "Aucun log disponible"
    fi
}

# Message de bienvenue
clear
echo "╔════════════════════════════════════╗"
echo "║   CRUD - Système de gestion        ║"
echo "║   Version 2.0.0                    ║"
echo "╚════════════════════════════════════╝"

# Boucle principale
while true; do
    show_menu
    read -p "Choisissez une option (1-6) : " choice
    
    case $choice in
        1) 
            create
            ;;
        2) 
            update
            ;;
        3) 
            delete
            ;;
        4) 
            show_all
            ;;
        5)
            show_logs
            ;;
        6) 
            echo ""
            echo "╔════════════════════════════════════╗"
            echo "║   Au revoir ! Merci d'avoir        ║"
            echo "║   utilisé le système CRUD          ║"
            echo "╚════════════════════════════════════╝"
            log_action "EXIT: fermeture du programme"
            exit 0
            ;;
        *) 
            echo "⚠️  Option invalide. Veuillez choisir entre 1 et 6."
            log_action "ERROR: option invalide - $choice"
            ;;
    esac
    
    # Pause pour lire les messages
    echo ""
    read -p "Appuyez sur ENTRÉE pour continuer..."
    clear
done
