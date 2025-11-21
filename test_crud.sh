#!/bin/bash

echo "TEST DU SCRIPT CRUD"

echo "Test 1 : Vérifier si crud.sh existe"
if [ -f "crud.sh" ]; then
    echo "OK"
else
    echo "ECHEC"
    exit 1
fi

echo "Test 2 : Vérifier si crud.sh est exécutable"
if [ -x "crud.sh" ]; then
    echo "OK"
else
    echo "ECHEC"
    exit 1
fi

echo "Test 3 : Vérifier la syntaxe"
if bash -n crud.sh 2>/dev/null; then
    echo "OK"
else
    echo "ECHEC"
    exit 1
fi

echo "Test 4 : Vérifier présence des fonctions"
nb=0
for f in "create" "update" "delete"; do
    if grep -q "$f()" crud.sh; then
        nb=$((nb+1))
    fi
done

if [ "$nb" -eq 3 ]; then
    echo "OK"
else
    echo "ECHEC"
    exit 1
fi

echo "TOUS LES TESTS SONT OK"
