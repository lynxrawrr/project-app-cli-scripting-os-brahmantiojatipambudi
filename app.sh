#!/bin/bash
# ===========================================
# Mini Project 1 -  LumosNote
# Lumoshive Academy - Brahmantio Jati Pambudi
# ===========================================

# ANSI Colors
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
CYAN="\033[36m"
BOLD="\033[1m"
RESET="\033[0m"

# Format angka menjadi Rupiah
format_rp() {
  local n="$1"

  if ! [[ "$n" =~ ^[0-9]+$ ]]; then
    echo "Rp 0"
    return
  fi

  local result=""
  local length=${#n}

  while (( length > 3 )); do
    result=".$(echo ${n: -3})$result"
    n=${n:0:length-3}
    length=${#n}
  done

  result="$n$result"
  echo "Rp $result"
}


# Data Storage
declare -a TX_ID
declare -a TX_TYPE
declare -a TX_AMOUNT
declare -a TX_CAT

NEXT_ID=1
BUDGET_OUT=0

# Menghentikan Program Sementara
pause() {
  echo
  read -p "$(echo -e "${CYAN}Tekan Enter untuk lanjut${RESET}")"
}

# Tambah Transaksi
add_transaction() {
  local type="$1"

  echo -e "${BOLD}${BLUE}Tambah Transaksi ($type)${RESET}"
  read -p "Nominal: Rp " amount
  read -p "Keterangan: " cat

  if [[ -z "$amount" ]]; then
    echo -e "${RED}Nominal tidak boleh kosong!${RESET}"
  elif ! [[ "$amount" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}Nominal harus berupa angka!${RESET}"
  else
    TX_ID+=("$NEXT_ID")
    TX_TYPE+=("$type")
    TX_AMOUNT+=("$amount")
    TX_CAT+=("$cat")
    NEXT_ID=$((NEXT_ID + 1))
    echo -e "${GREEN}Transaksi berhasil ditambahkan.${RESET}"
  fi

  pause
}


# Lihat Transaksi
list_transactions() {
  echo -e "${BOLD}${BLUE}Daftar Transaksi:${RESET}"

  if [[ ${#TX_ID[@]} -eq 0 ]]; then
    echo -e "${YELLOW}Belum ada transaksi.${RESET}"
    pause
    return
  fi

  echo -e "${BOLD}ID | TIPE | JUMLAH | KETERANGAN${RESET}"
  echo "-------------------------------------------"

  for i in "${!TX_ID[@]}"; do
    local rupiah=$(format_rp "${TX_AMOUNT[$i]}")
    echo -e "${TX_ID[$i]} | ${TX_TYPE[$i]} | ${rupiah} | ${TX_CAT[$i]}"
  done

  pause
}

# Hapus Transaksi
delete_transaction() {
  echo -e "${BOLD}${BLUE}Hapus Transaksi${RESET}"
  read -p "Masukkan ID: " id

  local index=-1

  for i in "${!TX_ID[@]}"; do
    if [[ "${TX_ID[$i]}" -eq "$id" ]]; then
      index="$i"
      break
    fi
  done

  if [[ "$index" -eq -1 ]]; then
    echo -e "${RED}ID tidak ditemukan.${RESET}"
  else
    unset "TX_ID[$index]" "TX_TYPE[$index]" "TX_AMOUNT[$index]" "TX_CAT[$index]"
    TX_ID=("${TX_ID[@]}")
    TX_TYPE=("${TX_TYPE[@]}")
    TX_AMOUNT=("${TX_AMOUNT[@]}")
    TX_CAT=("${TX_CAT[@]}")
    echo -e "${GREEN}Transaksi berhasil dihapus.${RESET}"
  fi

  pause
}

# Set Budget
set_budget() {
  echo -e "${BOLD}${BLUE}Set Budget Pengeluaran${RESET}"
  read -p "Masukkan budget: " b

  if [[ "$b" =~ ^[0-9]+$ ]]; then
    BUDGET_OUT="$b"
    echo -e "${GREEN}Budget diset: $(format_rp "$BUDGET_OUT")${RESET}"
  else
    echo -e "${RED}Harus angka!${RESET}"
  fi

  pause
}

# Ringkasan Laporan
report_summary() {
  local total_in=0
  local total_out=0

  for i in "${!TX_ID[@]}"; do
    if [[ "${TX_TYPE[$i]}" == "IN" ]]; then
      total_in=$((total_in + TX_AMOUNT[$i]))
    else
      total_out=$((total_out + TX_AMOUNT[$i]))
    fi
  done

  local saldo=$((total_in - total_out))

  echo -e "${BOLD}${BLUE}Ringkasan Laporan${RESET}"
  echo -e "Total IN   : ${GREEN}$(format_rp "$total_in")${RESET}"
  echo -e "Total OUT  : ${RED}$(format_rp "$total_out")${RESET}"
  echo -e "Saldo      : ${CYAN}$(format_rp "$saldo")${RESET}"

  if [[ "$BUDGET_OUT" -gt 0 ]]; then
    if [[ "$total_out" -ge "$BUDGET_OUT" ]]; then
      echo -e "${RED}\nIh Borosnya! Pengeluaran melebihi budget!${RESET}"
    else
      echo -e "${GREEN}\nMasih dalam budget Bro!.${RESET}"
    fi
  fi

  pause
}

# Menu Utama
while true; do
  echo -e "${BOLD}${BLUE}\n=========================${RESET}"
  echo -e "${BOLD}${BLUE}        LumosNote         ${RESET}"
  echo -e "${BOLD}${BLUE}=========================${RESET}"

  echo -e "${CYAN}1) Tambah Pemasukan${RESET}"
  echo -e "${CYAN}2) Tambah Pengeluaran${RESET}"
  echo -e "${CYAN}3) Lihat Transaksi${RESET}"
  echo -e "${CYAN}4) Hapus Transaksi${RESET}"
  echo -e "${CYAN}5) Set Budget${RESET}"
  echo -e "${CYAN}6) Laporan Ringkas${RESET}"
  echo -e "${CYAN}7) Keluar${RESET}"
  echo

  read -p "$(echo -e "${YELLOW}Pilih menu:${RESET} ")" menu

  if [[ "$menu" == "1" ]]; then
    add_transaction "IN"
  elif [[ "$menu" == "2" ]]; then
    add_transaction "OUT"
  elif [[ "$menu" == "3" ]]; then
    list_transactions
  elif [[ "$menu" == "4" ]]; then
    delete_transaction
  elif [[ "$menu" == "5" ]]; then
    set_budget
  elif [[ "$menu" == "6" ]]; then
    report_summary
  elif [[ "$menu" == "7" ]]; then
    echo -e "${YELLOW}Terima Kasih Telah Menggunakan LumosNote!${RESET}"
    exit 0
  else
    echo -e "${RED}Menu tidak valid!${RESET}"
    pause
  fi
done
