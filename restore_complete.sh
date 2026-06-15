#!/bin/bash

echo "========================================="
echo "   RESTAURATION COMPLÈTE DES BASES"
echo "========================================="

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

cd ~/odoo-backups
BACKUP_DIR=~/odoo-backups

# Fonction pour restaurer une base
restore_db() {
    local container=$1
    local db_name=$2
    local dump_file=$3
    
    echo -e "\n${YELLOW}=== Restauration de $db_name ===${NC}"
    echo "Fichier: $(basename $dump_file)"
    
    if [ ! -f "$dump_file" ]; then
        echo -e "${RED}Fichier non trouvé: $dump_file${NC}"
        return 1
    fi
    
    # Supprimer l'ancienne base
    echo "Suppression de l'ancienne base..."
    docker exec $container psql -U odoo -c "DROP DATABASE IF EXISTS $db_name;" 2>/dev/null
    
    # Créer une nouvelle base
    echo "Création de la base..."
    docker exec $container psql -U odoo -c "CREATE DATABASE $db_name OWNER odoo;" 2>/dev/null
    
    # Restaurer
    echo "Restauration en cours (cela peut prendre plusieurs minutes)..."
    cat "$dump_file" | docker exec -i $container psql -U odoo -d $db_name 2>&1 | grep -E "(ERROR|WARNING|CREATE TABLE|INSERT)" | head -20
    
    if [ ${PIPESTATUS[1]} -eq 0 ]; then
        echo -e "${GREEN}✓ Base $db_name restaurée avec succès${NC}"
        
        # Vérifier le nombre de tables
        tables=$(docker exec $container psql -U odoo -d $db_name -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public';" 2>/dev/null | xargs)
        echo "  Tables créées: $tables"
    else
        echo -e "${RED}✗ Erreur lors de la restauration${NC}"
    fi
}

# Arrêter les services Odoo
cd ~/odoo-docker
echo "Arrêt des services Odoo..."
docker compose stop odoo_mpt odoo_ajir odoo_jarr odoo_onb93

# Chercher tous les dumps
echo ""
echo "Recherche des fichiers de dump..."

# ONB93
ONB93_DUMP=$(find $BACKUP_DIR -name "onb93_dump.sql" -o -name "*onb93*.sql" 2>/dev/null | head -1)
if [ -z "$ONB93_DUMP" ]; then
    ONB93_DUMP=$(find $BACKUP_DIR -name "dump.sql" -path "*/onb93*" 2>/dev/null | head -1)
fi

# MPT
MPT_DUMP=$(find $BACKUP_DIR -name "*mpt*.sql" 2>/dev/null | head -1)

# AJIR
AJIR_DUMP=$(find $BACKUP_DIR -name "*ajir*.sql" 2>/dev/null | head -1)

# JARR
JARR_DUMP=$(find $BACKUP_DIR -name "*jarr*.sql" 2>/dev/null | head -1)

echo "Dumps trouvés:"
echo "  ONB93: $ONB93_DUMP"
echo "  MPT: $MPT_DUMP"
echo "  AJIR: $AJIR_DUMP"
echo "  JARR: $JARR_DUMP"

# Restaurer
if [ -f "$ONB93_DUMP" ]; then
    restore_db "postgres_onb93" "onb93_2026-02-27_07-55-50" "$ONB93_DUMP"
else
    echo -e "\n${RED}⚠️  ONB93: Aucun dump trouvé${NC}"
fi

if [ -f "$MPT_DUMP" ]; then
    restore_db "postgres_mpt" "mpt_valdargent" "$MPT_DUMP"
else
    echo -e "\n${RED}⚠️  MPT: Aucun dump trouvé${NC}"
fi

if [ -f "$AJIR_DUMP" ]; then
    restore_db "postgres_ajir" "ajir_2026-02-20_11-40-10" "$AJIR_DUMP"
else
    echo -e "\n${RED}⚠️  AJIR: Aucun dump trouvé${NC}"
fi

if [ -f "$JARR_DUMP" ]; then
    restore_db "postgres_jarr" "jarr_2026-02-20_11-39-38" "$JARR_DUMP"
else
    echo -e "\n${RED}⚠️  JARR: Aucun dump trouvé${NC}"
fi

echo -e "\n${GREEN}=========================================${NC}"
echo -e "${GREEN}   RESTAURATION TERMINÉE${NC}"
echo -e "${GREEN}=========================================${NC}"
