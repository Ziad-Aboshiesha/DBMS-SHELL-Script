#!/bin/bash

connected_db="none"
connected_table="none"

# =============================
# MAIN PROGRAM
# =============================
start_program(){
cat << EOF
=========================================
        SIMPLE DBMS SYSTEM
=========================================
EOF
}

start_menu(){
cat << EOF
1) Create Database
2) List Databases
3) Connect to Database
4) Drop Database
5) Exit
-----------------------------------------
EOF
read -p "Enter choice: " choice
case $choice in
    1) createDB ;;
    2) listDB ;;
    3) connectDB ;;
    4) dropDB ;;
    5) echo "Goodbye 👋"; exit 0 ;;
    *) echo "Invalid choice ❌" ;;
esac
}

# =============================
# DATABASE OPERATIONS
# =============================
createDB(){
    read -p "Enter database name: " dbname
    if [[ -d "$dbname" ]]; then
        echo "Database already exists ❌"
    else
        mkdir "$dbname"
        mkdir ".$dbname.meta"
        echo "Database created successfully ✅"
    fi
}

listDB(){
    if ! ls -d */ &>/dev/null; then
        echo "No databases found ❌"
    else
        echo "Available Databases:"
        ls -d */ | sed 's#/##'
    fi
}

connectDB(){
    listDB
    read -p "Enter database name to connect: " dbname
    if [[ -d "$dbname" ]]; then
        connected_db="$dbname"
        cd "$dbname" || return
        echo "Connected to database [$dbname] ✅"
        while true; do
            cat << EOF
-----------------------------------------
Database: $connected_db
-----------------------------------------
1) Create Table
2) List Tables
3) Drop Table
4) Connect Table
5) Back to Main Menu
6) Exit
-----------------------------------------
EOF
            read -p "Enter choice: " choice
            case $choice in
                1) createTable ;;
                2) listTables ;;
                3) dropTable ;;
                4) connectTable ;;
                5) cd ..; connected_db="none"; break ;;
                6) echo "Goodbye 👋"; exit 0 ;;
                *) echo "Invalid choice ❌" ;;
            esac
        done
    else
        echo "Database not found ❌"
    fi
}

dropDB(){
    listDB
    read -p "Enter database name to drop: " dbname
    if [[ -d "$dbname" ]]; then
        rm -r "$dbname" ".$dbname.meta"
        echo "Database deleted ✅"
    else
        echo "Database not found ❌"
    fi
}

# =============================
# TABLE MENU
# =============================
# tables_menu(){
# cat << EOF
# -----------------------------------------
# Database: $connected_db
# -----------------------------------------
# 1) Create Table
# 2) List Tables
# 3) Drop Table
# 4) Connect Table
# 5) Back to Main Menu
# 6) Exit
# -----------------------------------------
# EOF
# read -p "Enter choice: " choice
# case $choice in
#     1) createTable ;;
#     2) listTables ;;
#     3) dropTable ;;
#     4) connectTable ;;
#     5) cd ..; connected_db="none"; return ;;
#     6) echo "Goodbye 👋"; exit 0 ;;
#     *) echo "Invalid choice ❌" ;;
# esac
# }

# =============================
# TABLE OPERATIONS
# =============================
createTable(){
    read -p "Enter table name: " tname
    if [[ -f "$tname.tbl" ]]; then
        echo "Table already exists ❌"
        return
    fi

    read -p "Number of columns: " cols
    names=()
    types=()

    for ((i=1;i<=cols;i++)); do
        read -p "Column $i name: " cname
        echo "Choose datatype for $cname:"
        echo "1) int"
        echo "2) string"
        read -p "Choice: " dtype
        case $dtype in
            1) types+=("int") ;;
            2) types+=("string") ;;
            *) echo "Invalid type ❌"; ((i--)); continue ;;
        esac
        names+=("$cname")
    done

    echo "Choose Primary Key column:"
    select pk in "${names[@]}"; do
        [[ -n "$pk" ]] && break
    done
    pk_index=$(printf "%s\n" "${names[@]}" | grep -n "^$pk$" | cut -d: -f1)

    touch "$tname.tbl"
    meta="../.$connected_db.meta/$tname.meta"

    echo "$(IFS=:; echo "${names[*]}")" > "$meta"
    echo "$(IFS=:; echo "${types[*]}")" >> "$meta"
    echo "PK_INDEX=$pk_index" >> "$meta"

    echo "Table [$tname] created successfully ✅"
}

listTables(){
    if ! ls *.tbl &>/dev/null; then
        echo "No tables found ❌"
    else
        echo "Tables:"
        ls *.tbl | sed 's/.tbl//'
    fi
}

dropTable(){
    listTables
    read -p "Enter table name to drop: " tname
    if [[ -f "$tname.tbl" ]]; then
        rm "$tname.tbl" "../.$connected_db.meta/$tname.meta"
        echo "Table deleted ✅"
    else
        echo "Table not found ❌"
    fi
}

connectTable(){
    listTables
    read -p "Enter table name to connect: " tname
    if [[ -f "$tname.tbl" ]]; then
        connected_table="$tname"
        echo "Connected to table [$tname] ✅"
        while true; do
            cat << EOF
-----------------------------------------
Table: $connected_table
-----------------------------------------
1) Insert Row
2) Select All
3) Select Where
4) Update Row
5) Delete Row
6) Back
7) Exit
-----------------------------------------
EOF
            read -p "Enter choice: " choice
            case $choice in
                1) Insert ;;
                2) SelectAll ;;
                3) SelectWhere ;;
                4) Update ;;
                5) Delete ;;
                6) connected_table="none"; break ;;
                7) echo "Goodbye 👋"; exit 0 ;;
                *) echo "Invalid choice ❌" ;;
            esac
        done
    else
        echo "Table not found ❌"
    fi
}

# =============================
# TABLE CRUD MENU
# =============================
# table_menu()
# {
# cat << EOF
# -----------------------------------------
# Table: $connected_table
# -----------------------------------------
# 1) Insert Row
# 2) Select All
# 3) Select Where
# 4) Update Row
# 5) Delete Row
# 6) Back
# 7) Exit
# -----------------------------------------
# EOF
# read -p "Enter choice: " choice
# case $choice in
#     1) Insert ;;
#     2) SelectAll ;;
#     3) SelectWhere ;;
#     4) Update ;;
#     5) Delete ;;
#     6) connected_table="none"; return ;;
#     7) echo "Goodbye 👋"; exit 0 ;;
#     *) echo "Invalid choice ❌" ;;
# esac
# }

# =============================
# CRUD IMPLEMENTATION
# =============================
Insert(){
    table="$connected_table.tbl"
    meta="../.$connected_db.meta/$connected_table.meta"

    readarray -t meta_data < "$meta"
    IFS=: read -ra cols <<< "${meta_data[0]}"
    IFS=: read -ra types <<< "${meta_data[1]}"
    pk_index=${meta_data[2]#PK_INDEX=}
    pk_index=$((pk_index-1))

    values=()
    for i in "${!cols[@]}"; do
        while true; do
            read -p "Enter ${cols[$i]} (${types[$i]}): " val
            [[ "${types[$i]}" == "int" && "$val" =~ ^[0-9]+$ ]] && break
            [[ "${types[$i]}" == "string" && -n "$val" ]] && break
            echo "Invalid input ❌"
        done
        values+=("$val")
    done

    pk_val="${values[$pk_index]}"
    if awk -F: -v idx=$((pk_index+1)) -v val="$pk_val" '$idx==val' "$table" | grep -q .; then
        echo "Duplicate primary key ❌"
        return
    fi

    echo "$(IFS=:; echo "${values[*]}")" >> "$table"
    echo "Row inserted successfully ✅"
}

printTable(){
    meta="../.$connected_db.meta/$connected_table.meta"
    IFS=: read -ra headers <<< "$(sed -n '1p' "$meta")"
    printf "%-15s" "${headers[@]}"
    echo
    echo "--------------------------------------------"
    awk -F: '{for(i=1;i<=NF;i++) printf "%-15s",$i; print ""}'
}

SelectAll(){
    table="$connected_table.tbl"
    [[ ! -s "$table" ]] && echo "Table empty ❌" && return
    printTable < "$table"
}

SelectWhere(){
    table="$connected_table.tbl"
    meta="../.$connected_db.meta/$connected_table.meta"

    if [[ ! -s "$table" ]]; then
        echo "Table is empty ❌"
        return
    fi

    # Read column names
    IFS=: read -ra cols <<< "$(sed -n '1p' "$meta")"

    echo "Choose column to search by:"
    select col in "${cols[@]}"; do
        [[ -n "$col" ]] && break
    done

    read -p "Enter value to search: " val
    idx=$(printf "%s\n" "${cols[@]}" | grep -n "^$col$" | cut -d: -f1)

    # Print header
    printf "\n"
    printf "%-15s" "${cols[@]}"
    echo
    echo "--------------------------------------------"

    # Print matching rows
    awk -F: -v i="$idx" -v v="$val" '
    $i == v {
        for (j=1; j<=NF; j++)
            printf "%-15s", $j
        print ""
    }' "$table"

    echo
}


Delete(){
    meta="../.$connected_db.meta/$connected_table.meta"
    table="$connected_table.tbl"
    IFS=: read -ra cols <<< "$(sed -n '1p' "$meta")"

    echo "Choose column:"
    select col in "${cols[@]}"; do
        [[ -n "$col" ]] && break
    done
    read -p "Enter value to delete: " val
    idx=$(printf "%s\n" "${cols[@]}" | grep -n "^$col$" | cut -d: -f1)

    awk -F: -v i="$idx" -v v="$val" '$i!=v' "$table" > tmp && mv tmp "$table"
    echo "Row(s) deleted ✅"
}

Update(){
    meta="../.$connected_db.meta/$connected_table.meta"
    table="$connected_table.tbl"
    IFS=: read -ra cols <<< "$(sed -n '1p' "$meta")"

    echo "Choose WHERE column:"
    select wcol in "${cols[@]}"; do
        [[ -n "$wcol" ]] && break
    done
    read -p "Enter value: " wval

    echo "Choose column to UPDATE:"
    select scol in "${cols[@]}"; do
        [[ -n "$scol" ]] && break
    done
    read -p "Enter new value: " nval

    wi=$(printf "%s\n" "${cols[@]}" | grep -n "^$wcol$" | cut -d: -f1)
    si=$(printf "%s\n" "${cols[@]}" | grep -n "^$scol$" | cut -d: -f1)

    awk -F: -v OFS=: -v wi="$wi" -v si="$si" -v wv="$wval" -v nv="$nval" '
    { if($wi==wv) $si=nv; print }
    ' "$table" > tmp && mv tmp "$table"

    echo "Row updated ✅"
}

# =============================
# RUN
# =============================
start_program
while true; do
    start_menu
done
