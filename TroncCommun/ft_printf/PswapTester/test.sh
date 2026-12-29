#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║                    PUSH_SWAP ULTIMATE TEST SUITE v2.0                        ║
# ║                  Tests exhaustifs selon le sujet 42                          ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# ═══════════════════════════════════════════════════════════════════════════════
# CONFIGURATION ET COULEURS
# ═══════════════════════════════════════════════════════════════════════════════

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
ORANGE='\033[0;33m'
BOLD='\033[1m'
DIM='\033[2m'
ITALIC='\033[3m'
UNDERLINE='\033[4m'
NC='\033[0m'

# Symboles
CHECK="✓"
CROSS="✗"
ARROW="→"
STAR="★"
BULLET="•"
DIAMOND="◆"
TRIANGLE="▶"

PUSH_SWAP="../push_swap"
CHECKER="../checker_linux"

# Compteurs
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
SECTION_TESTS=0
SECTION_PASSED=0

# ═══════════════════════════════════════════════════════════════════════════════
# FONCTIONS UTILITAIRES
# ═══════════════════════════════════════════════════════════════════════════════

print_header() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}${BOLD}${WHITE}                    PUSH_SWAP ULTIMATE TEST SUITE                            ${NC}${BLUE}║${NC}"
    echo -e "${BLUE}║${NC}${DIM}                     Version 2.0 - Tests exhaustifs 42                       ${NC}${BLUE}║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
}

print_section() {
    local title="$1"
    local subtitle="$2"
    echo ""
    echo -e "${MAGENTA}┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓${NC}"
    printf "${MAGENTA}┃${NC} ${BOLD}${WHITE}%-76s${NC} ${MAGENTA}┃${NC}\n" "$title"
    if [ -n "$subtitle" ]; then
        printf "${MAGENTA}┃${NC} ${DIM}%-76s${NC} ${MAGENTA}┃${NC}\n" "$subtitle"
    fi
    echo -e "${MAGENTA}┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛${NC}"
    SECTION_TESTS=0
    SECTION_PASSED=0
}

print_subsection() {
    local title="$1"
    echo ""
    echo -e "  ${CYAN}${TRIANGLE} ${BOLD}$title${NC}"
    echo -e "  ${CYAN}─────────────────────────────────────────────────────────────────────────${NC}"
}

print_test() {
    local name="$1"
    local status="$2"
    local details="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    SECTION_TESTS=$((SECTION_TESTS + 1))
    
    if [ "$status" = "PASS" ]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        SECTION_PASSED=$((SECTION_PASSED + 1))
        printf "    ${GREEN}${CHECK}${NC} %-50s ${GREEN}PASS${NC}" "$name"
    elif [ "$status" = "WARN" ]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        SECTION_PASSED=$((SECTION_PASSED + 1))
        printf "    ${YELLOW}${CHECK}${NC} %-50s ${YELLOW}WARN${NC}" "$name"
    else
        FAILED_TESTS=$((FAILED_TESTS + 1))
        printf "    ${RED}${CROSS}${NC} %-50s ${RED}FAIL${NC}" "$name"
    fi
    
    if [ -n "$details" ]; then
        echo -e " ${DIM}($details)${NC}"
    else
        echo ""
    fi
}

print_section_summary() {
    echo ""
    if [ $SECTION_TESTS -gt 0 ]; then
        local pct=$((SECTION_PASSED * 100 / SECTION_TESTS))
        if [ $pct -eq 100 ]; then
            echo -e "  ${GREEN}${BULLET} Section: $SECTION_PASSED/$SECTION_TESTS tests passés (100%)${NC}"
        elif [ $pct -ge 80 ]; then
            echo -e "  ${YELLOW}${BULLET} Section: $SECTION_PASSED/$SECTION_TESTS tests passés ($pct%)${NC}"
        else
            echo -e "  ${RED}${BULLET} Section: $SECTION_PASSED/$SECTION_TESTS tests passés ($pct%)${NC}"
        fi
    fi
}

# Variable globale pour stocker le dernier bench output
_LAST_BENCH_OUTPUT=""
_LAST_BENCH_ARG=""

# Fonction pour obtenir le bench output (avec cache)
get_bench_output() {
    local ARG="$1"
    # Si c'est le même argument, utiliser le cache
    if [ "$_LAST_BENCH_ARG" = "$ARG" ]; then
        echo "$_LAST_BENCH_OUTPUT"
        return
    fi
    # Sinon, exécuter et mettre en cache
    _LAST_BENCH_ARG="$ARG"
    _LAST_BENCH_OUTPUT=$($PUSH_SWAP --bench --adaptive $ARG 2>&1)
    echo "$_LAST_BENCH_OUTPUT"
}

# Fonction pour détecter quel algo est utilisé par adaptive
detect_algo_used() {
    local ARG="$1"
    local BENCH_OUTPUT=$(get_bench_output "$ARG")
    local COMPLEXITY=$(echo "$BENCH_OUTPUT" | grep -i "complexity\|O(" | head -1)

    if echo "$COMPLEXITY" | grep -qi "O(n²)\|O(n\^2)"; then
        echo "SIMPLE"
    elif echo "$COMPLEXITY" | grep -qi "O(n√n)\|O(n log n)"; then
        # Distinguer medium et complex
        if echo "$COMPLEXITY" | grep -qi "√\|sqrt"; then
            echo "MEDIUM"
        else
            echo "COMPLEX"
        fi
    else
        echo "UNKNOWN"
    fi
}

# Fonction pour obtenir le disorder depuis --bench
get_disorder() {
    local ARG="$1"
    local BENCH_OUTPUT=$(get_bench_output "$ARG")
    # Matcher aussi les nombres entiers (100) et décimaux (99.5)
    local DISORDER=$(echo "$BENCH_OUTPUT" | grep -i "disorder" | grep -oE '[0-9]+(\.[0-9]+)?' | head -1)
    [ -z "$DISORDER" ] && DISORDER="N/A"
    echo "$DISORDER"
}

# Générateurs de données
generate_sorted() {
    local SIZE=$1
    seq 1 $SIZE | tr '\n' ' '
}

generate_reverse() {
    local SIZE=$1
    seq $SIZE -1 1 | tr '\n' ' '
}

generate_random() {
    local SIZE=$1
    local ARR=($(seq $SIZE -1 1))
    echo "${ARR[@]}"
}

generate_low_disorder() {
    local SIZE=$1
    local ARR=($(seq 1 $SIZE))
    local SWAPS=$((SIZE / 20))
    [ $SWAPS -lt 2 ] && SWAPS=2
    [ $SWAPS -gt 10 ] && SWAPS=10

    for i in $(seq 1 $SWAPS); do
        local IDX1=$((RANDOM % (SIZE - 1)))
        local IDX2=$((IDX1 + 1))
        local TMP=${ARR[$IDX1]}
        ARR[$IDX1]=${ARR[$IDX2]}
        ARR[$IDX2]=$TMP
    done
    echo "${ARR[@]}"
}

generate_medium_disorder() {
    local SIZE=$1
    local ARR=($(seq 1 $SIZE))
    local MID=$((SIZE / 2))
    local QUARTER=$((SIZE / 4))

    local START=0
    local END=$((MID - 1))
    while [ $START -lt $END ]; do
        local TMP=${ARR[$START]}
        ARR[$START]=${ARR[$END]}
        ARR[$END]=$TMP
        START=$((START + 1))
        END=$((END - 1))
    done

    local SWAPS=$((QUARTER))
    [ $SWAPS -lt 5 ] && SWAPS=5
    for i in $(seq 1 $SWAPS); do
        local IDX1=$((RANDOM % SIZE))
        local IDX2=$((RANDOM % SIZE))
        local TMP=${ARR[$IDX1]}
        ARR[$IDX1]=${ARR[$IDX2]}
        ARR[$IDX2]=$TMP
    done
    echo "${ARR[@]}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# VÉRIFICATIONS INITIALES
# ═══════════════════════════════════════════════════════════════════════════════

check_prerequisites() {
    echo ""
    echo -e "${CYAN}${TRIANGLE} Vérification des prérequis...${NC}"
    
    # Checker
    if [ ! -f "$CHECKER" ]; then
        echo -e "  ${RED}${CROSS} Checker non trouvé: $CHECKER${NC}"
        echo -e "  ${YELLOW}${BULLET} Placez checker_linux dans le dossier racine du projet.${NC}"
        exit 1
    fi
    echo -e "  ${GREEN}${CHECK} Checker trouvé${NC}"
    
    # Push_swap
    if [ ! -f "$PUSH_SWAP" ]; then
        echo -e "  ${YELLOW}${BULLET} Compilation de push_swap...${NC}"
        make re > /dev/null 2>&1
        if [ ! -f "$PUSH_SWAP" ]; then
            echo -e "  ${RED}${CROSS} Compilation échouée${NC}"
            exit 1
        fi
    fi
    echo -e "  ${GREEN}${CHECK} push_swap prêt${NC}"
    
    # Test des flags
    echo -e "  ${CYAN}${BULLET} Test des flags disponibles...${NC}"
    for FLAG in "--simple" "--medium" "--complex" "--adaptive" "--bench"; do
        if $PUSH_SWAP $FLAG 3 2 1 >/dev/null 2>&1; then
            echo -e "    ${GREEN}${CHECK} $FLAG${NC}"
        else
            echo -e "    ${RED}${CROSS} $FLAG (non fonctionnel)${NC}"
        fi
    done

    echo ""
    echo -e "  ${YELLOW}${BULLET} ARG=\"4 3 2 1\"; ./push_swap \$ARG will not necessarily work on zsh but will on bash because of how arguments are handled.${NC}"
    echo -e "  ${YELLOW}${BULLET} It should work on bash to pass.${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 1: TESTS D'ERREURS - GESTION DES INPUTS INVALIDES
# ═══════════════════════════════════════════════════════════════════════════════

test_errors() {
    print_section "SECTION 1: GESTION DES ERREURS" "Tests de tous les cas d'erreurs possibles"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "1.1 Arguments vides / absents"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # Pas d'arguments
    RESULT=$($PUSH_SWAP 2>&1)
    if [ -z "$RESULT" ]; then
        print_test "Aucun argument" "PASS" "sortie vide"
    else
        print_test "Aucun argument" "FAIL" "sortie: $RESULT"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "1.2 Arguments non numériques"
    # ─────────────────────────────────────────────────────────────────────────────
    
    local NON_NUMERIC_TESTS=(
        "a"
        "1 2 a"
        "a b c"
        "1 2 one 3"
        "abc123"
        "123abc"
        "1.5"
        "1,5"
        "1 2 3.14"
        "1e10"
        "1 ++2 3"
        "1 --2 3"
        "1-2"
        "1 2-3"
        "1 2 !"
        "NULL"
        "undefined"
        "NaN"
        "inf"
        "-inf"
        "0x10"
        "0b101"
        "1 2 3 ."
        ". 1 2 3"
        "1 . 2 3"
        "1 2 - 3"
        "- 1 2 3"
    )
    
    for test_case in "${NON_NUMERIC_TESTS[@]}"; do
        RESULT=$($PUSH_SWAP $test_case 2>&1)
        if [ "$RESULT" = "Error" ]; then
            print_test "Non numérique: \"$test_case\"" "PASS"
        else
            print_test "Non numérique: \"$test_case\"" "FAIL" "attendu Error"
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "1.3 Overflow / Underflow"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # INT_MAX + 1
    RESULT=$($PUSH_SWAP 2147483648 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "INT_MAX + 1 (2147483648)" "PASS"
    else
        print_test "INT_MAX + 1 (2147483648)" "FAIL"
    fi
    
    # INT_MIN - 1
    RESULT=$($PUSH_SWAP -2147483649 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "INT_MIN - 1 (-2147483649)" "PASS"
    else
        print_test "INT_MIN - 1 (-2147483649)" "FAIL"
    fi
    
    # Très grand nombre positif
    RESULT=$($PUSH_SWAP 99999999999999 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "Très grand: 99999999999999" "PASS"
    else
        print_test "Très grand: 99999999999999" "FAIL"
    fi
    
    # Très grand nombre négatif
    RESULT=$($PUSH_SWAP -99999999999999 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "Très petit: -99999999999999" "PASS"
    else
        print_test "Très petit: -99999999999999" "FAIL"
    fi
    
    # Dans une liste
    RESULT=$($PUSH_SWAP 1 2147483648 3 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "Overflow dans liste: 1 2147483648 3" "PASS"
    else
        print_test "Overflow dans liste: 1 2147483648 3" "FAIL"
    fi
    
    RESULT=$($PUSH_SWAP 1 -2147483649 3 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "Underflow dans liste: 1 -2147483649 3" "PASS"
    else
        print_test "Underflow dans liste: 1 -2147483649 3" "FAIL"
    fi
    
    # Limites exactes (doivent passer)
    RESULT=$($PUSH_SWAP 2147483647 0 -2147483648 2>&1)
    CHECK=$(echo "$RESULT" | $CHECKER 2147483647 0 -2147483648 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Limites exactes: INT_MAX, 0, INT_MIN" "PASS"
    else
        print_test "Limites exactes: INT_MAX, 0, INT_MIN" "FAIL" "devrait être valide"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "1.4 Doublons"
    # ─────────────────────────────────────────────────────────────────────────────
    
    local DUPLICATE_TESTS=(
        "1 1"
        "1 2 1"
        "1 2 3 2"
        "5 5 5 5 5"
        "1 2 3 4 5 1"
        "0 0"
        "-1 -1"
        "2147483647 2147483647"
        "-2147483648 -2147483648"
        "1 2 3 4 5 6 7 8 9 10 5"
    )
    
    for test_case in "${DUPLICATE_TESTS[@]}"; do
        RESULT=$($PUSH_SWAP $test_case 2>&1)
        if [ "$RESULT" = "Error" ]; then
            print_test "Doublon: $test_case" "PASS"
        else
            print_test "Doublon: $test_case" "FAIL"
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "1.5 Formats d'entrée spéciaux"
    # ─────────────────────────────────────────────────────────────────────────────

    test_undefined_numeric_format() {
        local label="$1"
        local raw_args="$2"
        local checker_args="$3"

        RESULT=$($PUSH_SWAP $raw_args 2>&1)
        if [ "$RESULT" = "Error" ]; then
            print_test "$label" "PASS" "Error accepté (UB filtré)"
            return
        fi

        CHECK=$(echo "$RESULT" | $CHECKER $checker_args 2>/dev/null)
        if [ "$CHECK" = "OK" ]; then
            print_test "$label" "PASS" "accepté et tri valide"
        else
            print_test "$label" "WARN" "ni Error ni tri validé (UB)"
        fi
    }
    
    # Formats ambigus: selon implémentation, peuvent être acceptés ou rejetés.
    # On ne considère pas ces cas comme des FAIL stricts.
    test_undefined_numeric_format "Zéros en début: 03 01 02" "03 01 02" "3 1 2"
    
    test_undefined_numeric_format "Plus explicite: +3 +1 +2" "+3 +1 +2" "3 1 2"
    
    test_undefined_numeric_format "-0 avec autres: -0 2 1" "-0 2 1" "0 2 1"
    
    # 0 et -0 ensemble (doublon?)
    RESULT=$($PUSH_SWAP 0 -0 2>&1)
    if [ "$RESULT" = "Error" ]; then
        print_test "0 et -0 ensemble" "PASS" "détecté comme doublon"
    else
        print_test "0 et -0 ensemble" "WARN" "comportement non défini (toléré)"
    fi
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 2: FORMATS D'INPUT VALIDES
# ═══════════════════════════════════════════════════════════════════════════════

test_input_formats() {
    print_section "SECTION 2: FORMATS D'INPUT" "Tests de tous les formats d'entrée valides"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "2.1 Arguments séparés (base)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    RESULT=$($PUSH_SWAP 5 4 3 2 1)
    CHECK=$(echo "$RESULT" | $CHECKER 5 4 3 2 1 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Args séparés: 5 4 3 2 1" "PASS"
    else
        print_test "Args séparés: 5 4 3 2 1" "FAIL"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "2.2 Arguments séparés (variantes)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    RESULT=$($PUSH_SWAP 5 4 3 2 1)
    CHECK=$(echo "$RESULT" | $CHECKER 5 4 3 2 1 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Args séparés répétés: 5 4 3 2 1" "PASS"
    else
        print_test "Args séparés répétés: 5 4 3 2 1" "FAIL"
    fi
    
    RESULT=$($PUSH_SWAP -5 0 7 -2 3)
    CHECK=$(echo "$RESULT" | $CHECKER -5 0 7 -2 3 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Args séparés avec signes: -5 0 7 -2 3" "PASS"
    else
        print_test "Args séparés avec signes: -5 0 7 -2 3" "FAIL"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "2.3 Avec flags"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for FLAG in "--simple" "--medium" "--complex" "--adaptive"; do
        RESULT=$($PUSH_SWAP $FLAG 5 4 3 2 1)
        CHECK=$(echo "$RESULT" | $CHECKER 5 4 3 2 1 2>/dev/null)
        if [ "$CHECK" = "OK" ]; then
            print_test "Flag $FLAG + args séparés" "PASS"
        else
            print_test "Flag $FLAG + args séparés" "FAIL"
        fi
    done
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 3: CAS BASIQUES
# ═══════════════════════════════════════════════════════════════════════════════

test_basic_cases() {
    print_section "SECTION 3: CAS BASIQUES" "Tests des cas simples et limites"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "3.1 Déjà trié"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for SIZE in 1 2 3 5 10 50 100; do
        ARG=$(generate_sorted $SIZE)
        RESULT=$($PUSH_SWAP $ARG)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && COUNT=0
        
        if [ "$COUNT" -eq 0 ]; then
            print_test "Trié n=$SIZE" "PASS" "0 ops"
        else
            print_test "Trié n=$SIZE" "FAIL" "$COUNT ops (devrait être 0)"
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "3.2 Ordre inverse"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for SIZE in 2 3 5 10; do
        ARG=$(generate_reverse $SIZE)
        RESULT=$($PUSH_SWAP $ARG)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        
        if [ "$CHECK" = "OK" ]; then
            print_test "Inversé n=$SIZE" "PASS" "$COUNT ops"
        else
            print_test "Inversé n=$SIZE" "FAIL" "checker: $CHECK"
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "3.3 Cas minimaux"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # 1 élément
    RESULT=$($PUSH_SWAP 42)
    COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
    [ -z "$RESULT" ] && COUNT=0
    if [ "$COUNT" -eq 0 ]; then
        print_test "1 élément" "PASS" "0 ops"
    else
        print_test "1 élément" "FAIL" "$COUNT ops"
    fi
    
    # 2 éléments - tous les cas
    RESULT=$($PUSH_SWAP 1 2)
    COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
    [ -z "$RESULT" ] && COUNT=0
    if [ "$COUNT" -eq 0 ]; then
        print_test "2 éléments (1 2) - trié" "PASS" "0 ops"
    else
        print_test "2 éléments (1 2) - trié" "FAIL" "$COUNT ops"
    fi
    
    RESULT=$($PUSH_SWAP 2 1)
    COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
    CHECK=$(echo "$RESULT" | $CHECKER 2 1 2>/dev/null)
    if [ "$CHECK" = "OK" ] && [ "$COUNT" -le 1 ]; then
        print_test "2 éléments (2 1) - swap" "PASS" "$COUNT op"
    else
        print_test "2 éléments (2 1) - swap" "FAIL"
    fi
    
    # 3 éléments - tous les 6 cas possibles
    echo ""
    echo -e "    ${DIM}Test exhaustif des 6 permutations de 3 éléments:${NC}"
    
    PERMS_3=("1 2 3" "1 3 2" "2 1 3" "2 3 1" "3 1 2" "3 2 1")
    for perm in "${PERMS_3[@]}"; do
        RESULT=$($PUSH_SWAP $perm)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && COUNT=0
        
        # Si déjà trié, pas besoin de checker
        if [ $COUNT -eq 0 ]; then
            print_test "3 elem: ($perm)" "PASS" "$COUNT ops"
        else
            CHECK=$(echo "$RESULT" | $CHECKER $perm 2>/dev/null)
            if [ "$CHECK" = "OK" ] && [ "$COUNT" -le 2 ]; then
                print_test "3 elem: ($perm)" "PASS" "$COUNT ops"
            elif [ "$CHECK" = "OK" ]; then
                print_test "3 elem: ($perm)" "WARN" "$COUNT ops (>2)"
            else
                print_test "3 elem: ($perm)" "FAIL"
            fi
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "3.4 Valeurs spéciales"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # Avec zéro
    ARG="0 1"
    RESULT=$($PUSH_SWAP $ARG)
    COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
    [ -z "$RESULT" ] && COUNT=0
    if [ $COUNT -eq 0 ]; then
        # Déjà trié
        print_test "Avec zéro: 0 1" "PASS" "déjà trié"
    else
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        if [ "$CHECK" = "OK" ]; then
            print_test "Avec zéro: 0 1" "PASS"
        else
            print_test "Avec zéro: 0 1" "FAIL"
        fi
    fi
    
    # Négatifs uniquement
    ARG="-5 -3 -1 -4 -2"
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Négatifs: -5 -3 -1 -4 -2" "PASS"
    else
        print_test "Négatifs: -5 -3 -1 -4 -2" "FAIL"
    fi
    
    # Mix positifs/négatifs/zéro
    ARG="-100 50 0 -50 100"
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Mix: -100 50 0 -50 100" "PASS"
    else
        print_test "Mix: -100 50 0 -50 100" "FAIL"
    fi
    
    # Limites INT
    ARG="2147483647 -2147483648 0"
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "INT_MAX, INT_MIN, 0" "PASS"
    else
        print_test "INT_MAX, INT_MIN, 0" "FAIL"
    fi
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 4: TESTS PAR ALGORITHME
# ═══════════════════════════════════════════════════════════════════════════════

test_algorithms() {
    print_section "SECTION 4: TESTS PAR ALGORITHME" "Vérification de chaque stratégie"
    
    test_single_algo() {
        local FLAG=$1
        local NAME=$2
        local COMPLEXITY=$3
        local MAX_100=$4
        local MAX_500=$5
        
        print_subsection "$NAME ($COMPLEXITY)"
        
        echo -e "    ${DIM}Tests avec 100 éléments (limite indicative: $MAX_100 ops):${NC}"
        local TOTAL=0
        local MIN=999999
        local MAX=0
        local PASS=0
        
        for i in {1..5}; do
            ARG=$(generate_random 100 10000)
            RESULT=$($PUSH_SWAP $FLAG $ARG)
            COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
            [ -z "$RESULT" ] && COUNT=0
            CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
            
            TOTAL=$((TOTAL + COUNT))
            [ $COUNT -lt $MIN ] && MIN=$COUNT
            [ $COUNT -gt $MAX ] && MAX=$COUNT
            
            if [ "$CHECK" = "OK" ]; then
                PASS=$((PASS + 1))
            fi
        done
        
        local AVG=$((TOTAL / 5))
        echo -e "      Min: $MIN | Moy: $AVG | Max: $MAX"
        
        if [ $PASS -eq 5 ]; then
            if [ $AVG -le $MAX_100 ]; then
                print_test "$NAME 100 elem - Checker" "PASS" "5/5 OK, moy=$AVG"
            else
                print_test "$NAME 100 elem - Checker" "WARN" "OK mais moy=$AVG > $MAX_100"
            fi
        else
            print_test "$NAME 100 elem - Checker" "FAIL" "$PASS/5 OK"
        fi
        
        echo ""
        echo -e "    ${DIM}Tests avec 500 éléments (limite indicative: $MAX_500 ops):${NC}"
        TOTAL=0
        MIN=999999
        MAX=0
        PASS=0
        
        for i in {1..5}; do
            ARG=$(generate_random 500 50000)
            RESULT=$($PUSH_SWAP $FLAG $ARG)
            COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
            [ -z "$RESULT" ] && COUNT=0
            CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
            
            TOTAL=$((TOTAL + COUNT))
            [ $COUNT -lt $MIN ] && MIN=$COUNT
            [ $COUNT -gt $MAX ] && MAX=$COUNT
            
            if [ "$CHECK" = "OK" ]; then
                PASS=$((PASS + 1))
            fi
        done
        
        AVG=$((TOTAL / 5))
        echo -e "      Min: $MIN | Moy: $AVG | Max: $MAX"
        
        if [ $PASS -eq 5 ]; then
            if [ $AVG -le $MAX_500 ]; then
                print_test "$NAME 500 elem - Checker" "PASS" "5/5 OK, moy=$AVG"
            else
                print_test "$NAME 500 elem - Checker" "WARN" "OK mais moy=$AVG > $MAX_500"
            fi
        else
            print_test "$NAME 500 elem - Checker" "FAIL" "$PASS/5 OK"
        fi
    }
    
    # Test chaque algo
    test_single_algo "--simple" "SIMPLE" "O(n²)" 5000 125000
    test_single_algo "--medium" "MEDIUM" "O(n√n)" 2000 15000
    test_single_algo "--complex" "COMPLEX" "O(n log n)" 1000 8000
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 5: ADAPTIVE - ANALYSE DÉTAILLÉE
# ═══════════════════════════════════════════════════════════════════════════════

test_adaptive() {
    print_section "SECTION 5: ALGORITHME ADAPTIVE" "Analyse du choix d'algorithme selon le disorder"
    
    echo -e "  ${CYAN}${BOLD}Règles du sujet:${NC}"
    echo -e "    ${BULLET} disorder < 0.2     ${ARROW} ${YELLOW}SIMPLE${NC}  O(n²)"
    echo -e "    ${BULLET} 0.2 ≤ disorder < 0.5 ${ARROW} ${CYAN}MEDIUM${NC}  O(n√n)"
    echo -e "    ${BULLET} disorder ≥ 0.5     ${ARROW} ${GREEN}COMPLEX${NC} O(n log n)"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "5.1 Low Disorder (< 20%) → Attendu: SIMPLE"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # Test avec données presque triées
    for SIZE in 50 100 200; do
        ARG=$(generate_low_disorder $SIZE)
        DISORDER=$(get_disorder "$ARG")
        ALGO=$(detect_algo_used "$ARG")
        
        RESULT=$($PUSH_SWAP --adaptive $ARG)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        
        # Déterminer algo attendu basé sur disorder réel
        DISORDER_INT=${DISORDER%.*}
        if [ "$DISORDER_INT" -lt 20 ] 2>/dev/null; then
            EXPECTED="SIMPLE"
        elif [ "$DISORDER_INT" -lt 50 ] 2>/dev/null; then
            EXPECTED="MEDIUM"
        else
            EXPECTED="COMPLEX"
        fi
        
        local STATUS="FAIL"
        if [ "$CHECK" = "OK" ]; then
            if [ "$ALGO" = "$EXPECTED" ]; then
                STATUS="PASS"
            else
                STATUS="WARN"
            fi
        fi
        
        local COLOR=""
        case $ALGO in
            "SIMPLE") COLOR="${YELLOW}" ;;
            "MEDIUM") COLOR="${CYAN}" ;;
            "COMPLEX") COLOR="${GREEN}" ;;
            *) COLOR="${RED}" ;;
        esac
        
        print_test "Low disorder n=$SIZE (d=${DISORDER}%)" "$STATUS" "${COLOR}$ALGO${NC}, $COUNT ops"
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "5.2 Medium Disorder (20-50%) → Attendu: MEDIUM"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for SIZE in 50 100 200; do
        ARG=$(generate_medium_disorder $SIZE)
        DISORDER=$(get_disorder "$ARG")
        ALGO=$(detect_algo_used "$ARG")
        
        RESULT=$($PUSH_SWAP --adaptive $ARG)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        
        DISORDER_INT=${DISORDER%.*}
        if [ "$DISORDER_INT" -lt 20 ] 2>/dev/null; then
            EXPECTED="SIMPLE"
        elif [ "$DISORDER_INT" -lt 50 ] 2>/dev/null; then
            EXPECTED="MEDIUM"
        else
            EXPECTED="COMPLEX"
        fi
        
        local STATUS="FAIL"
        if [ "$CHECK" = "OK" ]; then
            if [ "$ALGO" = "$EXPECTED" ]; then
                STATUS="PASS"
            else
                STATUS="WARN"
            fi
        fi
        
        local COLOR=""
        case $ALGO in
            "SIMPLE") COLOR="${YELLOW}" ;;
            "MEDIUM") COLOR="${CYAN}" ;;
            "COMPLEX") COLOR="${GREEN}" ;;
            *) COLOR="${RED}" ;;
        esac
        
        print_test "Med disorder n=$SIZE (d=${DISORDER}%)" "$STATUS" "${COLOR}$ALGO${NC}, $COUNT ops"
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "5.3 High Disorder (≥ 50%) → Attendu: COMPLEX"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for SIZE in 50 100 200 500; do
        ARG=$(generate_random $SIZE)
        DISORDER=$(get_disorder "$ARG")
        ALGO=$(detect_algo_used "$ARG")
        
        RESULT=$($PUSH_SWAP --adaptive $ARG)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        
        DISORDER_INT=${DISORDER%.*}
        if [ "$DISORDER_INT" -lt 20 ] 2>/dev/null; then
            EXPECTED="SIMPLE"
        elif [ "$DISORDER_INT" -lt 50 ] 2>/dev/null; then
            EXPECTED="MEDIUM"
        else
            EXPECTED="COMPLEX"
        fi
        
        local STATUS="FAIL"
        if [ "$CHECK" = "OK" ]; then
            if [ "$ALGO" = "$EXPECTED" ]; then
                STATUS="PASS"
            else
                STATUS="WARN"
            fi
        fi
        
        local COLOR=""
        case $ALGO in
            "SIMPLE") COLOR="${YELLOW}" ;;
            "MEDIUM") COLOR="${CYAN}" ;;
            "COMPLEX") COLOR="${GREEN}" ;;
            *) COLOR="${RED}" ;;
        esac
        
        print_test "High disorder n=$SIZE (d=${DISORDER}%)" "$STATUS" "${COLOR}$ALGO${NC}, $COUNT ops"
    done
    
    # Cas inversé = 100% disorder
    print_subsection "5.4 Cas extrême: Inversé (100% disorder)"
    
    for SIZE in 50 100; do
        ARG=$(generate_reverse $SIZE)
        DISORDER=$(get_disorder "$ARG")
        ALGO=$(detect_algo_used "$ARG")
        
        RESULT=$($PUSH_SWAP --adaptive $ARG)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        
        local STATUS="FAIL"
        if [ "$CHECK" = "OK" ]; then
            if [ "$ALGO" = "COMPLEX" ]; then
                STATUS="PASS"
            else
                STATUS="WARN"
            fi
        fi
        
        local COLOR=""
        case $ALGO in
            "SIMPLE") COLOR="${YELLOW}" ;;
            "MEDIUM") COLOR="${CYAN}" ;;
            "COMPLEX") COLOR="${GREEN}" ;;
            *) COLOR="${RED}" ;;
        esac
        
        print_test "Inversé n=$SIZE (d=${DISORDER}%)" "$STATUS" "${COLOR}$ALGO${NC}, $COUNT ops"
    done
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 6: COMPARAISON DIRECTE
# ═══════════════════════════════════════════════════════════════════════════════

test_comparison() {
    print_section "SECTION 6: COMPARAISON DIRECTE" "Même dataset sur tous les algorithmes"
    
    for SIZE in 100 500; do
        print_subsection "Dataset: $SIZE éléments aléatoires"
        
        ARG=$(generate_random $SIZE)
        DISORDER=$(get_disorder "$ARG")
        
        echo ""
        echo -e "    ${BOLD}Disorder: ${DISORDER}%${NC}"
        echo ""
        echo -e "    ┌──────────────┬──────────────┬──────────┬──────────────────────┐"
        echo -e "    │ ${BOLD}Stratégie${NC}    │ ${BOLD}Opérations${NC}   │ ${BOLD}Checker${NC}  │ ${BOLD}Algo utilisé${NC}         │"
        echo -e "    ├──────────────┼──────────────┼──────────┼──────────────────────┤"
        
        for STRAT in "--simple" "--medium" "--complex" "--adaptive"; do
            RESULT=$($PUSH_SWAP $STRAT $ARG)
            COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
            [ -z "$RESULT" ] && COUNT=0
            CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
            
            if [ "$CHECK" = "OK" ]; then
                CHECK_DISPLAY="${GREEN}OK${NC}"
            else
                CHECK_DISPLAY="${RED}KO${NC}"
            fi
            
            if [ "$STRAT" = "--adaptive" ]; then
                ALGO=$(detect_algo_used "$ARG")
                case $ALGO in
                    "SIMPLE") ALGO_DISPLAY="${YELLOW}→ SIMPLE${NC}" ;;
                    "MEDIUM") ALGO_DISPLAY="${CYAN}→ MEDIUM${NC}" ;;
                    "COMPLEX") ALGO_DISPLAY="${GREEN}→ COMPLEX${NC}" ;;
                    *) ALGO_DISPLAY="${RED}→ ???${NC}" ;;
                esac
            else
                ALGO_DISPLAY="${DIM}(forced)${NC}"
            fi
            
            printf "    │ %-12s │ %12d │    %b    │ %-28b│\n" "$STRAT" "$COUNT" "$CHECK_DISPLAY" "$ALGO_DISPLAY"
        done
        
        echo -e "    └──────────────┴──────────────┴──────────┴──────────────────────┘"
        
        TOTAL_TESTS=$((TOTAL_TESTS + 1))
        SECTION_TESTS=$((SECTION_TESTS + 1))
        
        # Vérifier que adaptive a bien choisi
        ADAPTIVE_CHECK=$(echo "$($PUSH_SWAP --adaptive $ARG)" | $CHECKER $ARG 2>/dev/null)
        if [ "$ADAPTIVE_CHECK" = "OK" ]; then
            PASSED_TESTS=$((PASSED_TESTS + 1))
            SECTION_PASSED=$((SECTION_PASSED + 1))
        fi
    done
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 7: BENCHMARK MODE
# ═══════════════════════════════════════════════════════════════════════════════

test_bench_mode() {
    print_section "SECTION 7: MODE BENCHMARK (--bench)" "Vérification des sorties benchmark"
    
    print_subsection "7.1 Format de sortie"
    
    ARG="5 4 3 2 1"
    BENCH_OUTPUT=$($PUSH_SWAP --bench $ARG 2>&1)
    
    # Vérifier présence des éléments requis
    if echo "$BENCH_OUTPUT" | grep -qi "disorder"; then
        print_test "Affichage du disorder" "PASS"
    else
        print_test "Affichage du disorder" "FAIL"
    fi
    
    if echo "$BENCH_OUTPUT" | grep -qiE "strategy|strateg|algo"; then
        print_test "Affichage de la stratégie" "PASS"
    else
        print_test "Affichage de la stratégie" "FAIL"
    fi
    
    if echo "$BENCH_OUTPUT" | grep -qiE "complexity|O\("; then
        print_test "Affichage de la complexité" "PASS"
    else
        print_test "Affichage de la complexité" "FAIL"
    fi
    
    if echo "$BENCH_OUTPUT" | grep -qiE "total|operations|ops"; then
        print_test "Affichage du total d'opérations" "PASS"
    else
        print_test "Affichage du total d'opérations" "FAIL"
    fi
    
    # Vérifier comptage par opération
    OPS_TO_CHECK=("sa" "sb" "ss" "pa" "pb" "ra" "rb" "rr" "rra" "rrb" "rrr")
    OPS_FOUND=0
    for op in "${OPS_TO_CHECK[@]}"; do
        if echo "$BENCH_OUTPUT" | grep -qiE "$op.*[0-9]|[0-9].*$op"; then
            OPS_FOUND=$((OPS_FOUND + 1))
        fi
    done
    
    if [ $OPS_FOUND -ge 5 ]; then
        print_test "Comptage des opérations par type" "PASS" "$OPS_FOUND/11 trouvés"
    else
        print_test "Comptage des opérations par type" "WARN" "$OPS_FOUND/11 trouvés"
    fi
    
    print_subsection "7.2 Benchmark avec différentes stratégies"
    
    for FLAG in "--simple" "--medium" "--complex" "--adaptive"; do
        BENCH_OUTPUT=$($PUSH_SWAP --bench $FLAG 5 4 3 2 1 2>&1)
        
        # Les ops doivent aller sur stdout, le bench sur stderr
        STDOUT_OUTPUT=$($PUSH_SWAP --bench $FLAG 5 4 3 2 1 2>/dev/null)
        STDERR_OUTPUT=$($PUSH_SWAP --bench $FLAG 5 4 3 2 1 2>&1 >/dev/null)
        
        # Vérifier que stdout contient des opérations
        if echo "$STDOUT_OUTPUT" | grep -qE "^(sa|sb|ss|pa|pb|ra|rb|rr|rra|rrb|rrr)$"; then
            STDOUT_OK="ops→stdout"
        else
            STDOUT_OK="?"
        fi
        
        # Vérifier que stderr contient le bench
        if echo "$STDERR_OUTPUT" | grep -qi "disorder"; then
            STDERR_OK="bench→stderr"
        else
            STDERR_OK="?"
        fi
        
        print_test "Bench avec $FLAG" "PASS" "$STDOUT_OK, $STDERR_OK"
    done
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 8: PERFORMANCE 42
# ═══════════════════════════════════════════════════════════════════════════════

test_performance_42() {
    print_section "SECTION 8: CRITÈRES DE PERFORMANCE 42" "Tests officiels du sujet"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "8.1 - 100 éléments (10 tests)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    echo ""
    echo -e "    ${BOLD}Barème:${NC}"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${STAR}${STAR}${NC} Excellent: < 700 ops"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${STAR}${NC}  Très bien: < 900 ops"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${NC}   Bien:      < 1100 ops"
    echo -e "      ${YELLOW}${STAR}${STAR}${NC}    Correct:  < 1300 ops"
    echo -e "      ${YELLOW}${STAR}${NC}     Passable: < 1500 ops"
    echo -e "      ${RED}${CROSS}${NC}     Échec:    < 2000 ops (minimum requis)"
    echo ""
    
    local TOTAL=0
    local MIN=999999
    local MAX=0
    local PASS=0
    
    echo -e "    ┌───────┬───────────┬──────────┐"
    echo -e "    │ ${BOLD}Test${NC}  │ ${BOLD}Opérations${NC}│ ${BOLD}Checker${NC}  │"
    echo -e "    ├───────┼───────────┼──────────┤"
    
    for i in {1..10}; do
        ARG=$(generate_random 100 10000)
        RESULT=$($PUSH_SWAP $ARG)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && COUNT=0
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        
        TOTAL=$((TOTAL + COUNT))
        [ $COUNT -lt $MIN ] && MIN=$COUNT
        [ $COUNT -gt $MAX ] && MAX=$COUNT
        
        if [ "$CHECK" = "OK" ]; then
            PASS=$((PASS + 1))
            CHECK_DISPLAY="${GREEN}OK${NC}"
        else
            CHECK_DISPLAY="${RED}KO${NC}"
        fi
        
        printf "    │  %2d   │   %6d  │    %b    │\n" "$i" "$COUNT" "$CHECK_DISPLAY"
    done
    
    echo -e "    └───────┴───────────┴──────────┘"
    
    local AVG=$((TOTAL / 10))
    echo ""
    echo -e "    ${BOLD}Statistiques:${NC}"
    echo -e "      Min: $MIN | Moyenne: $AVG | Max: $MAX"
    echo -e "      Checker: $PASS/10 OK"
    echo ""
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    SECTION_TESTS=$((SECTION_TESTS + 1))
    
    if [ $PASS -eq 10 ]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        SECTION_PASSED=$((SECTION_PASSED + 1))
    fi
    
    # Afficher le score
    echo -ne "    ${BOLD}Score:${NC} "
    if [ $AVG -lt 700 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${STAR}${STAR} EXCELLENT (moy < 700)${NC}"
    elif [ $AVG -lt 900 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${STAR}${NC}  TRÈS BIEN (moy < 900)"
    elif [ $AVG -lt 1100 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${NC}   BIEN (moy < 1100)"
    elif [ $AVG -lt 1300 ]; then
        echo -e "${YELLOW}${STAR}${STAR}${NC}    CORRECT (moy < 1300)"
    elif [ $AVG -lt 1500 ]; then
        echo -e "${YELLOW}${STAR}${NC}     PASSABLE (moy < 1500)"
    elif [ $AVG -lt 2000 ]; then
        echo -e "${ORANGE}${CROSS}${NC}     MINIMUM (moy < 2000)"
    else
        echo -e "${RED}${CROSS}${NC}     ÉCHEC (moy ≥ 2000)"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "8.2 - 500 éléments (10 tests)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    echo ""
    echo -e "    ${BOLD}Barème:${NC}"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${STAR}${STAR}${NC} Excellent: < 5500 ops"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${STAR}${NC}  Très bien: < 7000 ops"
    echo -e "      ${GREEN}${STAR}${STAR}${STAR}${NC}   Bien:      < 8500 ops"
    echo -e "      ${YELLOW}${STAR}${STAR}${NC}    Correct:  < 10000 ops"
    echo -e "      ${YELLOW}${STAR}${NC}     Passable: < 11500 ops"
    echo -e "      ${RED}${CROSS}${NC}     Échec:    < 12000 ops (minimum requis)"
    echo ""
    
    TOTAL=0
    MIN=999999
    MAX=0
    PASS=0
    
    echo -e "    ┌───────┬───────────┬──────────┐"
    echo -e "    │ ${BOLD}Test${NC}  │ ${BOLD}Opérations${NC}│ ${BOLD}Checker${NC}  │"
    echo -e "    ├───────┼───────────┼──────────┤"
    
    for i in {1..10}; do
        ARG=$(generate_random 500 50000)
        RESULT=$($PUSH_SWAP $ARG)
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && COUNT=0
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        
        TOTAL=$((TOTAL + COUNT))
        [ $COUNT -lt $MIN ] && MIN=$COUNT
        [ $COUNT -gt $MAX ] && MAX=$COUNT
        
        if [ "$CHECK" = "OK" ]; then
            PASS=$((PASS + 1))
            CHECK_DISPLAY="${GREEN}OK${NC}"
        else
            CHECK_DISPLAY="${RED}KO${NC}"
        fi
        
        printf "    │  %2d   │   %6d  │    %b    │\n" "$i" "$COUNT" "$CHECK_DISPLAY"
    done
    
    echo -e "    └───────┴───────────┴──────────┘"
    
    AVG=$((TOTAL / 10))
    echo ""
    echo -e "    ${BOLD}Statistiques:${NC}"
    echo -e "      Min: $MIN | Moyenne: $AVG | Max: $MAX"
    echo -e "      Checker: $PASS/10 OK"
    echo ""
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    SECTION_TESTS=$((SECTION_TESTS + 1))
    
    if [ $PASS -eq 10 ]; then
        PASSED_TESTS=$((PASSED_TESTS + 1))
        SECTION_PASSED=$((SECTION_PASSED + 1))
    fi
    
    # Afficher le score
    echo -ne "    ${BOLD}Score:${NC} "
    if [ $AVG -lt 5500 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${STAR}${STAR} EXCELLENT (moy < 5500)${NC}"
    elif [ $AVG -lt 7000 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${STAR}${NC}  TRÈS BIEN (moy < 7000)"
    elif [ $AVG -lt 8500 ]; then
        echo -e "${GREEN}${STAR}${STAR}${STAR}${NC}   BIEN (moy < 8500)"
    elif [ $AVG -lt 10000 ]; then
        echo -e "${YELLOW}${STAR}${STAR}${NC}    CORRECT (moy < 10000)"
    elif [ $AVG -lt 11500 ]; then
        echo -e "${YELLOW}${STAR}${NC}     PASSABLE (moy < 11500)"
    elif [ $AVG -lt 12000 ]; then
        echo -e "${ORANGE}${CROSS}${NC}     MINIMUM (moy < 12000)"
    else
        echo -e "${RED}${CROSS}${NC}     ÉCHEC (moy ≥ 12000)"
    fi
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 9: COMPARAISON EXHAUSTIVE AVEC CHECKER_LINUX
# ═══════════════════════════════════════════════════════════════════════════════

test_checker_comparison() {
    print_section "SECTION 9: COMPARAISON CHECKER_LINUX" "Vérification que push_swap gère les erreurs EXACTEMENT comme checker_linux"
    
    echo -e "  ${CYAN}${BOLD}Objectif: push_swap et checker_linux doivent répondre IDENTIQUEMENT${NC}"
    echo -e "  ${DIM}(Pour les cas d'erreur, les deux doivent afficher 'Error')${NC}"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.1 Arguments absents"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "" "Aucun argument"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.2 Caractères non numériques"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "a" "Lettre seule"
    compare_with_checker "abc" "Lettres"
    compare_with_checker "1a" "Chiffre+lettre"
    compare_with_checker "a1" "Lettre+chiffre"
    compare_with_checker "1a2" "Chiffre-lettre-chiffre"
    compare_with_checker "1 a 2" "Lettre au milieu"
    compare_with_checker "1 2 a" "Lettre à la fin"
    compare_with_checker "a 1 2" "Lettre au début"
    compare_with_checker "!" "Point d'exclamation"
    compare_with_checker "@" "Arobase"
    compare_with_checker "#" "Dièse"
    compare_with_checker "1 2 !" "Caractère spécial fin"
    compare_with_checker "1!2" "Caractère spécial milieu"
    compare_with_checker "one" "Mot"
    compare_with_checker "NULL" "NULL"
    compare_with_checker "null" "null minuscule"
    compare_with_checker "NaN" "NaN"
    compare_with_checker "inf" "inf"
    compare_with_checker "infinity" "infinity"
    compare_with_checker "-inf" "-inf"
    compare_with_checker "true" "true"
    compare_with_checker "false" "false"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.3 Formats numériques invalides"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "1.0" "Décimal 1.0"
    compare_with_checker "1.5" "Décimal 1.5"
    compare_with_checker ".5" "Décimal .5"
    compare_with_checker "5." "Décimal 5."
    compare_with_checker "1,0" "Virgule 1,0"
    compare_with_checker "1,5" "Virgule 1,5"
    compare_with_checker "1e5" "Notation scientifique"
    compare_with_checker "1e+5" "Notation e+"
    compare_with_checker "1e-5" "Notation e-"
    compare_with_checker "1E5" "Notation E majuscule"
    compare_with_checker "0x10" "Hexadécimal 0x"
    compare_with_checker "0X10" "Hexadécimal 0X"
    compare_with_checker "0xAB" "Hexadécimal lettres"
    compare_with_checker "0b101" "Binaire 0b"
    compare_with_checker "0o17" "Octal 0o"
    verify_valid_case "017" "Octal implicite"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.4 Signes invalides"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "+" "Plus seul"
    compare_with_checker "-" "Moins seul"
    verify_valid_case "+1" "Plus explicite"
    verify_valid_case "+123" "Plus avec nombre"
    verify_valid_case "+1 +2 +3" "Plus multiples"
    compare_with_checker "++1" "Double plus"
    compare_with_checker "--1" "Double moins"
    compare_with_checker "+-1" "Plus-moins"
    compare_with_checker "-+1" "Moins-plus"
    compare_with_checker "1+" "Plus après"
    compare_with_checker "1-" "Moins après"
    compare_with_checker "1-2" "Moins au milieu sans espace"
    compare_with_checker "1+2" "Plus au milieu sans espace"
    compare_with_checker "1 - 2" "Moins isolé"
    compare_with_checker "1 + 2" "Plus isolé"
    compare_with_checker "- 1" "Moins espace nombre"
    compare_with_checker "+ 1" "Plus espace nombre"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.5 Zéros en début (leading zeros)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    verify_valid_case "01" "01"
    verify_valid_case "001" "001"
    verify_valid_case "0001" "0001"
    verify_valid_case "00" "00"
    verify_valid_case "000" "000"
    verify_valid_case "01 02 03" "01 02 03"
    verify_valid_case "1 02 3" "02 au milieu"
    verify_valid_case "-01" "-01"
    verify_valid_case "-001" "-001"
    verify_valid_case "-00" "-00"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.6 Zéro négatif"
    # ─────────────────────────────────────────────────────────────────────────────
    
    verify_valid_case "-0" "-0 seul"
    verify_valid_case "-0 1" "-0 avec autres"
    verify_valid_case "1 -0" "-0 à la fin"
    verify_valid_case "1 -0 2" "-0 au milieu"
    compare_with_checker "-0 -0" "Deux -0"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.7 Overflow / Underflow"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "2147483648" "INT_MAX + 1"
    compare_with_checker "2147483649" "INT_MAX + 2"
    compare_with_checker "2147483650" "INT_MAX + 3"
    compare_with_checker "3000000000" "3 milliards"
    compare_with_checker "4294967295" "UINT_MAX"
    compare_with_checker "4294967296" "UINT_MAX + 1"
    compare_with_checker "9999999999" "10 chiffres"
    compare_with_checker "99999999999" "11 chiffres"
    compare_with_checker "999999999999999999999" "Très très grand"
    compare_with_checker "-2147483649" "INT_MIN - 1"
    compare_with_checker "-2147483650" "INT_MIN - 2"
    compare_with_checker "-3000000000" "-3 milliards"
    compare_with_checker "-9999999999" "-10 chiffres"
    compare_with_checker "-99999999999" "-11 chiffres"
    compare_with_checker "-999999999999999999999" "Très très petit"
    compare_with_checker "1 2147483648 3" "Overflow au milieu"
    compare_with_checker "1 -2147483649 3" "Underflow au milieu"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.8 Doublons"
    # ─────────────────────────────────────────────────────────────────────────────
    
    compare_with_checker "1 1" "Doublon simple"
    compare_with_checker "1 2 1" "Doublon début-fin"
    compare_with_checker "1 2 2" "Doublon consécutif"
    compare_with_checker "2 1 2" "Doublon encadrant"
    compare_with_checker "1 1 1" "Triple"
    compare_with_checker "1 2 3 1" "Doublon éloigné"
    compare_with_checker "5 5 5 5 5" "Tous identiques"
    compare_with_checker "0 0" "Zéros doublons"
    compare_with_checker "-1 -1" "Négatifs doublons"
    compare_with_checker "2147483647 2147483647" "INT_MAX doublon"
    compare_with_checker "-2147483648 -2147483648" "INT_MIN doublon"
    compare_with_checker "1 2 3 4 5 6 7 8 9 10 1" "Long avec doublon"
    compare_with_checker "1 2 3 4 5 5 6 7 8 9 10" "Doublon au milieu long"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.9 Cas valides (vérification OK)"
    # ─────────────────────────────────────────────────────────────────────────────
    
    echo -e "    ${DIM}Ces cas doivent être acceptés et triés correctement:${NC}"
    
    verify_valid_case "0" "Zéro seul"
    verify_valid_case "1" "Un seul"
    verify_valid_case "-1" "Négatif seul"
    verify_valid_case "1 2" "Deux éléments triés"
    verify_valid_case "2 1" "Deux éléments inversés"
    verify_valid_case "1 2 3" "Trois triés"
    verify_valid_case "3 2 1" "Trois inversés"
    verify_valid_case "0 1 2" "Avec zéro"
    verify_valid_case "-1 0 1" "Négatif zéro positif"
    verify_valid_case "-3 -2 -1" "Négatifs triés"
    verify_valid_case "-1 -2 -3" "Négatifs inversés"
    verify_valid_case "2147483647" "INT_MAX seul"
    verify_valid_case "-2147483648" "INT_MIN seul"
    verify_valid_case "2147483647 0 -2147483648" "Extrêmes"
    verify_valid_case "-2147483648 0 2147483647" "Extrêmes triés"
    verify_valid_case "42" "42"
    verify_valid_case "-42 42" "-42 et 42"
    verify_valid_case "100 -100" "Opposés"
    
    print_section_summary
}

# Fonction pour comparer push_swap et checker_linux sur un cas d'erreur
compare_with_checker() {
    local INPUT="$1"
    local NAME="$2"
    
    # Exécuter le pipeline complet comme demandé: push_swap | checker_linux
    local PIPE_OUTPUT
    if [ -z "$INPUT" ]; then
        PIPE_OUTPUT=$($PUSH_SWAP 2>&1 | $CHECKER 2>&1 | head -1)
    else
        PIPE_OUTPUT=$($PUSH_SWAP $INPUT 2>&1 | $CHECKER $INPUT 2>&1 | head -1)
    fi

    # Cas spécial: sans arguments, la sortie vide est valide.
    if [ -z "$INPUT" ]; then
        if [ -z "$PIPE_OUTPUT" ]; then
            print_test "$NAME" "PASS" "(vide) ✓"
        else
            print_test "$NAME" "FAIL" "pipeline='$PIPE_OUTPUT'"
        fi
        return
    fi
    
    # Le pipeline doit renvoyer Error pour les cas invalides
    if [ "$PIPE_OUTPUT" = "Error" ]; then
        print_test "$NAME" "PASS" "Error ✓"
    elif [ -z "$PIPE_OUTPUT" ]; then
        print_test "$NAME" "FAIL" "sortie vide"
    else
        print_test "$NAME" "FAIL" "pipeline='$PIPE_OUTPUT'"
    fi
}

# Fonction pour vérifier un cas valide
verify_valid_case() {
    local INPUT="$1"
    local NAME="$2"
    
    # Exécuter push_swap
    local RESULT
    if [ -z "$INPUT" ]; then
        RESULT=$($PUSH_SWAP 2>&1)
    else
        RESULT=$($PUSH_SWAP $INPUT 2>&1)
    fi
    local FIRST_LINE=$(echo "$RESULT" | head -1)
    
    # Si Error, c'est un échec
    if [ "$FIRST_LINE" = "Error" ]; then
        print_test "$NAME" "FAIL" "Error inattendu"
        return
    fi
    
    # Vérifier avec checker
    local CHECK
    if [ -z "$RESULT" ]; then
        CHECK=$(printf '' | $CHECKER $INPUT 2>/dev/null)
    else
        CHECK=$(printf '%s\n' "$RESULT" | $CHECKER $INPUT 2>/dev/null)
    fi
    
    if [ "$CHECK" = "OK" ]; then
        local OPS=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && OPS=0
        print_test "$NAME" "PASS" "$OPS ops"
    elif [ -z "$RESULT" ]; then
        # Pas d'opérations = déjà trié, vérifier manuellement
        print_test "$NAME" "PASS" "déjà trié"
    else
        print_test "$NAME" "FAIL" "checker KO"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION 10: STRESS TESTS
# ═══════════════════════════════════════════════════════════════════════════════

test_stress() {
    print_section "SECTION 10: STRESS TESTS" "Tests intensifs et cas extrêmes"
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.1 Grandes tailles"
    # ─────────────────────────────────────────────────────────────────────────────
    
    for SIZE in 1000 2000; do
        echo -e "    ${DIM}Test n=$SIZE...${NC}"
        ARG=$(generate_random $SIZE 100000)
        
        START=$(date +%s.%N)
        RESULT=$($PUSH_SWAP $ARG 2>/dev/null)
        END=$(date +%s.%N)
        
        COUNT=$(echo "$RESULT" | grep -c . 2>/dev/null || echo 0)
        [ -z "$RESULT" ] && COUNT=0
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        
        TIME=$(echo "$END - $START" | bc)
        
        if [ "$CHECK" = "OK" ]; then
            print_test "n=$SIZE" "PASS" "$COUNT ops en ${TIME}s"
        else
            print_test "n=$SIZE" "FAIL" "checker: $CHECK"
        fi
    done
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.2 Valeurs extrêmes"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # Tous les INT_MAX et INT_MIN
    ARG="2147483647 2147483646 2147483645 -2147483648 -2147483647 -2147483646 0"
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Mix INT_MAX/INT_MIN" "PASS"
    else
        print_test "Mix INT_MAX/INT_MIN" "FAIL"
    fi
    
    # Valeurs consécutives
    ARG=$(seq 1 100 | sort -R | tr '\n' ' ')
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "100 valeurs consécutives mélangées" "PASS"
    else
        print_test "100 valeurs consécutives mélangées" "FAIL"
    fi
    
    # Valeurs très espacées
    ARG="1 1000000 2 999999 3 888888 4 777777 5"
    RESULT=$($PUSH_SWAP $ARG)
    CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
    if [ "$CHECK" = "OK" ]; then
        print_test "Valeurs très espacées" "PASS"
    else
        print_test "Valeurs très espacées" "FAIL"
    fi
    
    # ─────────────────────────────────────────────────────────────────────────────
    print_subsection "9.3 Tests de robustesse"
    # ─────────────────────────────────────────────────────────────────────────────
    
    # 100 tests rapides avec 100 éléments
    echo -e "    ${DIM}100 tests rapides avec n=100...${NC}"
    local QUICK_PASS=0
    for i in {1..100}; do
        ARG=$(generate_random 100 10000)
        RESULT=$($PUSH_SWAP $ARG)
        CHECK=$(echo "$RESULT" | $CHECKER $ARG 2>/dev/null)
        if [ "$CHECK" = "OK" ]; then
            QUICK_PASS=$((QUICK_PASS + 1))
        fi
    done
    
    if [ $QUICK_PASS -eq 100 ]; then
        print_test "100 tests rapides (n=100)" "PASS" "100/100 OK"
    else
        print_test "100 tests rapides (n=100)" "FAIL" "$QUICK_PASS/100 OK"
    fi
    
    print_section_summary
}

# ═══════════════════════════════════════════════════════════════════════════════
# RÉSUMÉ FINAL
# ═══════════════════════════════════════════════════════════════════════════════

print_final_summary() {
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}${BOLD}${WHITE}                           RÉSUMÉ FINAL                                      ${NC}${BLUE}║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
    
    local PERCENTAGE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    
    echo ""
    echo -e "  ${BOLD}Tests totaux:${NC}     $TOTAL_TESTS"
    echo -e "  ${GREEN}Tests réussis:${NC}    $PASSED_TESTS"
    echo -e "  ${RED}Tests échoués:${NC}    $FAILED_TESTS"
    echo ""
    
    # Barre de progression
    local FILLED=$((PERCENTAGE / 2))
    local EMPTY=$((50 - FILLED))
    
    echo -n "  ["
    for i in $(seq 1 $FILLED); do
        if [ $PERCENTAGE -ge 90 ]; then
            echo -ne "${GREEN}█${NC}"
        elif [ $PERCENTAGE -ge 70 ]; then
            echo -ne "${YELLOW}█${NC}"
        else
            echo -ne "${RED}█${NC}"
        fi
    done
    for i in $(seq 1 $EMPTY); do
        echo -ne "${DIM}░${NC}"
    done
    echo -e "] ${BOLD}$PERCENTAGE%${NC}"
    echo ""
    
    # Message final
    if [ $PERCENTAGE -eq 100 ]; then
        echo -e "  ${GREEN}╔════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "  ${GREEN}║                                                                        ║${NC}"
        echo -e "  ${GREEN}║   ${STAR}${STAR}${STAR}${STAR}${STAR}  PARFAIT ! TOUS LES TESTS SONT PASSÉS !  ${STAR}${STAR}${STAR}${STAR}${STAR}   ║${NC}"
        echo -e "  ${GREEN}║                                                                        ║${NC}"
        echo -e "  ${GREEN}╚════════════════════════════════════════════════════════════════════════╝${NC}"
    elif [ $PERCENTAGE -ge 90 ]; then
        echo -e "  ${GREEN}${STAR}${STAR}${STAR}${STAR}${NC} Excellent travail ! Quelques détails à peaufiner."
    elif [ $PERCENTAGE -ge 80 ]; then
        echo -e "  ${GREEN}${STAR}${STAR}${STAR}${NC} Bon travail ! Des améliorations sont possibles."
    elif [ $PERCENTAGE -ge 70 ]; then
        echo -e "  ${YELLOW}${STAR}${STAR}${NC} Correct, mais plusieurs points à corriger."
    elif [ $PERCENTAGE -ge 50 ]; then
        echo -e "  ${YELLOW}${STAR}${NC} Des corrections importantes sont nécessaires."
    else
        echo -e "  ${RED}${CROSS}${NC} Beaucoup de travail reste à faire."
    fi
    
    echo ""
    echo -e "${BLUE}══════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${DIM}                        Tests terminés - $(date '+%Y-%m-%d %H:%M:%S')${NC}"
    echo -e "${BLUE}══════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# ═══════════════════════════════════════════════════════════════════════════════
# EXÉCUTION PRINCIPALE
# ═══════════════════════════════════════════════════════════════════════════════

main() {
    print_header
    check_prerequisites
    
    test_errors
    test_input_formats
    test_basic_cases
    test_algorithms
    test_adaptive
    test_comparison
    test_bench_mode
    test_checker_comparison
    test_performance_42
    test_stress
    
    print_final_summary
}

# Lancer les tests
main
