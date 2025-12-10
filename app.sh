#!/bin/bash																										#!/bin/bash

   CYAN="\e[36m"
   HIJAU="\e[32m"
   KUNING="\e[33m"
   MERAH="\e[31m"
   BOLD="\e[1m"
   RESET="\e[0m"

declare -A antrian
declare -a urutan

tambah_antrian() {
    echo -e "${BIRU}${BOLD}=== Tambah Antrian ===${RESET}"

    read -p "Masukkan nama pelanggan: " nama

    antrian["$nama"]="menunggu"
    urutan+=("$nama")

    echo -e "${HIJAU}✓ Antrian ditambahkan:${RESET} ${BOLD}$nama${RESET}"
    echo -e "${KUNING}Total antrian sekarang:${RESET} ${#urutan[@]}"
}

lihat_daftar() {
    echo -e "${CYAN}${BOLD}"
    echo "==============================="
    echo "          DAFTAR ANTRIAN"
    echo "==============================="
    echo -e "${RESET}"

    if [[ ${#urutan[@]} -eq 0 ]]; then
        echo -e "${RED}Belum ada antrian.${RESET}"
        return
    fi

    i=1
    for nama in "${urutan[@]}"; do
        
        status="${antrian[$nama]}"

        # warna berdasarkan status
        case $status in
            "Menunggu"|"menunggu") 
                status_color="\e[33m";;  # kuning
            "Diproses"|"Sedang Diproses") 
                status_color="\e[36m";;  # cyan
            "Selesai") 
                status_color="\e[32m";;  # hijau
            *) 
                status_color="\e[0m";;   # default
        esac

        echo -e "${BOLD}$i.${RESET} $nama - ${status_color}${status}${RESET}"
        ((i++))
    done
}

panggil_antrian() {
    if [[ ${#urutan[@]} -eq 0 ]]; then
        echo -e "${RED}Antrian kosong!${RESET}"
        return
    fi

    for nama in "${urutan[@]}"; do
        if [[ "${antrian[$nama]}" == "menunggu" ]]; then
            echo -e "${CYAN}${BOLD}Panggilan :${RESET} $nama"
            antrian["$nama"]="Sedang Diproses"
            return
        fi
    done

    echo -e "${YELLOW}Tidak ada antrian yang menunggu!${RESET}"
}

ubah_status() {
   local nomor_cari status status_teks

   read -p "Masukkan nomor urut data yang akan diubah: " nomor_cari
   read -p "Ubah Status [1). Diproses 2). Menunggu 3). Selesai] :" status

   case $status in
      1)
        status_teks="Diproses"
        ;;
      2)
        status_teks="Menunggu"
        ;;
      3)
        status_teks="Selesai"
        ;;
      *)
        return 1
        ;;
   esac

   local INDEKS=$((nomor_cari - 1))

   nama="${urutan[$INDEKS]}"

   if [[ -z "$nama" ]]; then
      echo "Nomor antrian tidak valid!"
      return
   fi

   antrian["$nama"]="$status_teks"
}

hapus_antrian() {
    echo -e "\e[1;34m=== Hapus Antrian ===\e[0m"
    read -p "Masukkan nomor yang ingin dihapus dari antrian: " nomor

    indeks=$((nomor - 1))

    if [[ $indeks -lt 0 || $indeks -ge ${#urutan[@]} ]]; then
        echo "Nomor antrian tidak valid!"
        return
    fi

    nama="${urutan[$indeks]}"

    echo -e "\e[33mMenghapus: ${urutan[$nomor]}\e[0m"

    # Hapus dari associative array
    unset antrian["$nama"]

    echo -e "\e[32m[SUKSES]\e[0m Antrian berhasil dihapus."

    # Hapus dari array urutan & rapatkan ulang
    urutan=("${urutan[@]:0:$indeks}" "${urutan[@]:$((indeks + 1))}")
}

while true; do
   echo -e "${CYAN}${BOLD}"
   echo "==============================="
   echo "        MENU ANTRIAN"
   echo "==============================="
   echo -e "${RESET}"

   echo -e "${KUNING}1.${RESET} Tambah Antrian"
   echo -e "${KUNING}2.${RESET} Lihat Daftar Antrian"
   echo -e "${KUNING}3.${RESET} Panggil Antrian"
   echo -e "${KUNING}4.${RESET} Ubah Status"
   echo -e "${KUNING}5.${RESET} Hapus Antrian"
   echo -e "${KUNING}6.${RESET} Keluar"

   echo -ne "${BOLD}Pilih menu: ${RESET}"
   read menu

   case $menu in
      1)
         tambah_antrian
         ;;
      2)
         lihat_daftar
         ;;
      3)
         panggil_antrian
         ;;
      4)
         ubah_status
         ;;
      5)
         hapus_antrian
         ;;
      6)
         echo -e "${HIJAU}Terima kasih!${RESET}"
         exit 0
         ;;
      *)
         echo -e "${MERAH}Input salah! Coba lagi.${RESET}"
         ;;
   esac

   echo ""
done
