#!/bin/bash

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Fonction pour afficher le menu
show_menu() {
    clear
    echo -e "${GREEN}=====================================${NC}"
    echo -e "${GREEN}   GESTION DU PROJET ODOO DOCKER    ${NC}"
    echo -e "${GREEN}=====================================${NC}"
    echo "1)  État des conteneurs"
    echo "2)  Démarrer tous les conteneurs"
    echo "3)  Arrêter tous les conteneurs"
    echo "4)  Redémarrer tous les conteneurs"
    echo "5)  Voir les logs de MPT"
    echo "6)  Voir les logs de AJIR"
    echo "7)  Voir les logs de JARR"
    echo "8)  Voir les logs de ONB93"
    echo "9)  Voir les logs de CARFOOTBALL93"
    echo "10) Voir les logs de IMPACT-FIGHT"
    echo "11) Ouvrir Grafana (dans le navigateur)"
    echo "12) Ouvrir Prometheus"
    echo "13) Quitter"
    echo -e "${YELLOW}=====================================${NC}"
    echo -n "Votre choix : "
}

# Boucle principale
while true; do
    show_menu
    read choix
    case $choix in
        1)
            echo -e "${GREEN}État des conteneurs :${NC}"
            docker compose ps
            ;;
        2)
            echo -e "${GREEN}Démarrage de tous les conteneurs...${NC}"
            docker compose up -d
            ;;
        3)
            echo -e "${YELLOW}Arrêt de tous les conteneurs...${NC}"
            docker compose down
            ;;
        4)
            echo -e "${YELLOW}Redémarrage de tous les conteneurs...${NC}"
            docker compose restart
            ;;
        5)
            echo -e "${GREEN}Logs de MPT (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_mpt
            ;;
        6)
            echo -e "${GREEN}Logs de AJIR (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_ajir
            ;;
        7)
            echo -e "${GREEN}Logs de JARR (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_jarr
            ;;
        8)
            echo -e "${GREEN}Logs de ONB93 (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_onb93
            ;;
        9)
            echo -e "${GREEN}Logs de CARFOOTBALL93 (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_carfootball93
            ;;
        10)
            echo -e "${GREEN}Logs de IMPACT-FIGHT (Ctrl+C pour quitter) :${NC}"
            docker compose logs -f odoo_impact_fight
            ;;
        11)
            echo -e "${GREEN}Ouverture de Grafana...${NC}"
            xdg-open http://localhost:3000
            ;;
        12)
            echo -e "${GREEN}Ouverture de Prometheus...${NC}"
            xdg-open http://localhost:9090
            ;;
        13)
            echo -e "${RED}Au revoir !${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Option invalide. Veuillez choisir entre 1 et 13.${NC}"
            ;;
    esac
    echo -e "\nAppuyez sur Entrée pour continuer..."
    read
done
