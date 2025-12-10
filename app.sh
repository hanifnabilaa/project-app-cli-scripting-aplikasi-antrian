#!/bin/bash																										#!/bin/bash

# deklarasi warna untuk custom di tampilan
CYAN="\e[36m"
HIJAU="\e[32m"
KUNING="\e[33m"
MERAH="\e[31m"
BOLD="\e[1m"
RESET="\e[0m"

# deklarasi tipe data array asosiatif (string bebas) untuk menyimpan data dan status
declare -A antrian
# deklarasi tipe data array indeks untuk menyimpan urutan
declare -a urutan

# fungsi untuk menambahkan antrian
tambah_antrian() {
    echo -e "${BIRU}${BOLD}=== Tambah Antrian ===${RESET}"

    read -p "Masukkan nama pelanggan: " nama

    # data yang ditambahkan secara default dengan status "menunggu"
    antrian["$nama"]="menunggu"
    # lalu data tersebut dimasukkan ke variable array agar urut indeksnya
    urutan+=("$nama")

    echo -e "${HIJAU}✓ Antrian ditambahkan:${RESET} ${BOLD}$nama${RESET}"
    echo -e "${KUNING}Total antrian sekarang:${RESET} ${#urutan[@]}"
}

# fungsi untuk melihat daftar antrian yang telah ditambahkan
lihat_daftar() {
    echo -e "${CYAN}${BOLD}"
    echo "==============================="
    echo "          DAFTAR ANTRIAN"
    echo "==============================="
    echo -e "${RESET}"

    # melakukan pengecekan, dari jumlah elemen yang ada di variable urutan apakah nilainya 0 (kosong)
    if [[ ${#urutan[@]} -eq 0 ]]; then
        echo -e "${RED}Belum ada antrian.${RESET}"
        return
    fi

    # inisiasi variable i = 1 
    i=1
    for nama in "${urutan[@]}"; do
        
        # mendapatan nilai status untuk ditampilkan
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

        # menampilkan output
        echo -e "${BOLD}$i.${RESET} $nama - ${status_color}${status}${RESET}"
        ((i++))
    done
}

# fungsi untuk memanggil antrian
panggil_antrian() {
    # melakukan pengecekan apakah variable urutan = 0
    if [[ ${#urutan[@]} -eq 0 ]]; then
        echo -e "${RED}Antrian kosong!${RESET}"
        return
    fi

    # mencari urutan index pertama yang statusnya adalah menunggu, maka akan dipanggil
    for nama in "${urutan[@]}"; do
        if [[ "${antrian[$nama]}" == "menunggu" ]]; then
            echo -e "${CYAN}${BOLD}Panggilan :${RESET} $nama"
            antrian["$nama"]="Sedang Diproses" # statusnya otomatis diubah menjadi "sedang diproses"
            return
        fi
    done

    # apabila ternyata dicari tidak ada yang statusnya menunggu maka tampilkan
    echo -e "${YELLOW}Tidak ada antrian yang menunggu!${RESET}"
}

# fungsi untuk mengubah status
ubah_status() {
   local nomor_cari status status_teks

   read -p "Masukkan nomor urut data yang akan diubah: " nomor_cari
   read -p "Ubah Status [1). Diproses 2). Menunggu 3). Selesai] :" status

    # masukkan status sesuai nilainya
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

    # dikurangi 1 karena index dimulai dari 0
   local INDEKS=$((nomor_cari - 1))

   nama="${urutan[$INDEKS]}"

    # melakukan pengecekan apakah panjang string = 0 (artinya apakah datanya kosong)
   if [[ -z "$nama" ]]; then
      echo "Nomor antrian tidak valid!"
      return
   fi

    # ubah statusnya sesuai inputan
   antrian["$nama"]="$status_teks"
}

# fungsi untuk menghapus antrian
hapus_antrian() {
    echo -e "\e[1;34m=== Hapus Antrian ===\e[0m"
    read -p "Masukkan nomor yang ingin dihapus dari antrian: " nomor

    # karena index dimulai dari 0 maka nilai dikurangi 1
    indeks=$((nomor - 1))

    # (-lt) adalah less than (kurang dari), (-ge) adalah greater than (lebih dari)
    # apabila index kurang dari 0 atau lebih dari jumlah urutan maka akan error (tidak valid)
    if [[ $indeks -lt 0 || $indeks -ge ${#urutan[@]} ]]; then
        echo "Nomor antrian tidak valid!"
        return
    fi

    # mengambil data berdasarkan index disimpan ke variable nama
    nama="${urutan[$indeks]}"

    echo -e "\e[33mMenghapus: ${urutan[$nomor]}\e[0m"

    # Hapus dari associative array
    unset antrian["$nama"]

    echo -e "\e[32m[SUKSES]\e[0m Antrian berhasil dihapus."

    # Hapus dari array urutan & rapatkan ulang
    # Mengambil semua elemen dari array urutan mulai dari indeks 0 hingga (tetapi tidak termasuk) indeks $indeks
    # Mengambil semua elemen dari array urutan mulai dari indeks setelah elemen yang ingin dihapus, yaitu dari indeks $((indeks + 1)) hingga akhir array.
    # Mengambil bagian kiri dan bagian kanan dari index yang dihapus, lalu digabungkan
    urutan=("${urutan[@]:0:$indeks}" "${urutan[@]:$((indeks + 1))}")
}

# untuk menampilkan menu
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
