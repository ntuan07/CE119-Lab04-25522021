#----------------------------------------------------------------
# CE119 - Thuc hanh Kien truc May tinh - LAB 04 - TN3
# Ho va ten : Pham Nang Tuan
# MSSV      : 25522021
# Tham so   : d = 1, N = 25522021, a(1) = 41, b(1) = 4
#----------------------------------------------------------------

.data
div_pairs:
        .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25522021, 10              # N : 10
        .word 12345, 0                  # chia cho 0

utoa_vals:
        .word 0, 7, 10, 0xFFFFFFFF, 25522021, 1000000001

buf:    .space 16                       # vung dem >= 11 byte cho chuoi thap phan
sep:    .asciiz " / "
nl:     .asciiz "\n"

.text
.globl main
main:
        # --- Buoc 3.2: kiem thu divu_sw doi chieu voi divu ---
        la    $s0, div_pairs
        li    $s1, 5
d_loop:
        beq   $s1, $zero, u_start
        lw    $s2, 0($s0)               # so bi chia A
        lw    $s3, 4($s0)               # so chia B

        # 1. divu_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0                  # thuong
        move  $a1, $v1                  # so du
        jal   print_pair

        # 2. divu (phan cung, dang 2 toan hang)
        divu  $s2, $s3
        mflo  $a0                       # thuong
        mfhi  $a1                       # so du
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     d_loop

        # --- Buoc 3.3: kiem thu utoa doi chieu voi syscall 36 ---
u_start:
        la    $s0, utoa_vals
        li    $s1, 6
        la    $s4, buf
u_loop:
        beq   $s1, $zero, m_done
        lw    $s2, 0($s0)               # gia tri khong dau can doi
        move  $a0, $s2
        move  $a1, $s4
        jal   utoa

        # in chuoi do utoa tao ra
        move  $a0, $s4
        li    $v0, 4
        syscall

        # in " / "
        la    $a0, sep
        li    $v0, 4
        syscall

        # in lai gia tri bang syscall 36 (so nguyen khong dau)
        move  $a0, $s2
        li    $v0, 36
        syscall

        # xuong dong
        la    $a0, nl
        li    $v0, 4
        syscall

        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j     u_loop

m_done:
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   Tham so  : $a0 = so bi chia, $a1 = so chia (khong dau)
#   Tra ve   : $v0 = thuong, $v1 = so du
#              khi $a1 = 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   Thanh ghi: $t0-$t5, $v0, $v1 (thu tuc la, khong dung ngan xep)
#              so du 64 bit = ($t1:$t0), so chia 64 bit = ($t3:$t2), dem = $t4
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start      # kiem tra chia cho 0
        li    $v0, -1                   # 0xFFFFFFFF
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0                  # so du 64 bit: nua thap = so bi chia
        move  $t1, $zero                #               nua cao = 0
        move  $t2, $zero                # so chia 64 bit: nua thap = 0
        move  $t3, $a1                  #                 nua cao = so chia
        move  $v0, $zero                # thuong = 0
        li    $t4, 33                   # lap dung 33 buoc
du_loop:
        sll   $v0, $v0, 1               # dich trai thuong 1 bit
        sltu  $t5, $t1, $t3             # so sanh 64 bit: so du < so chia ?
        bne   $t5, $zero, du_next       # t1 < t3 -> khong tru
        bne   $t1, $t3, du_sub          # t1 > t3 -> tru duoc
        sltu  $t5, $t0, $t2             # t1 == t3 -> so sanh nua thap
        bne   $t5, $zero, du_next       # t0 < t2 -> khong tru
du_sub:
        sltu  $t5, $t0, $t2             # bit muon tu nua thap (A < B)
        subu  $t0, $t0, $t2             # so du = so du - so chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1               # dat bit 0 cua thuong bang 1
du_next:
        sll   $t5, $t3, 31              # dich phai so chia 64 bit 1 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5             # chuyen bit 0 nua cao sang bit 31 nua thap
        srl   $t3, $t3, 1
        addiu $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0                  # so du cuoi nam o nua thap ($t1 = 0)
        jr    $ra

#----------------------------------------------------------------
# rev_range: dao tai cho doan [l, r] trong chuoi (tai su dung LAB 03)
#   Tham so  : $a0 = dia chi chuoi, $a1 = chi so trai l, $a2 = chi so phai r
#   Tra ve   : khong
#   Thanh ghi: $t0-$t4 (thu tuc la, khong dung ngan xep)
#----------------------------------------------------------------
rev_range:
        slt   $t0, $a1, $a2             # neu l >= r thi khong can dao
        beq   $t0, $zero, rr_done
        addu  $t1, $a0, $a1             # con tro trai = base + l
        addu  $t2, $a0, $a2             # con tro phai = base + r
rr_loop:
        sltu  $t0, $t1, $t2             # trai < phai ?
        beq   $t0, $zero, rr_done
        lbu   $t3, 0($t1)
        lbu   $t4, 0($t2)
        sb    $t4, 0($t1)
        sb    $t3, 0($t2)
        addiu $t1, $t1, 1
        addiu $t2, $t2, -1
        j     rr_loop
rr_done:
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau 32 bit sang chuoi thap phan (dung divu_sw)
#   Tham so  : $a0 = gia tri khong dau, $a1 = dia chi vung dem (>= 11 byte)
#   Tra ve   : $v0 = so chu so; chuoi trong vung dem ket thuc bang byte 0
#   Thanh ghi: $ra, $s0-$s2 (cat vao khung 16 byte: 12($sp)=$ra, 8($sp)=$s0,
#              4($sp)=$s1, 0($sp)=$s2), $t0, $t1, $a0-$a2, $v0, $v1
#----------------------------------------------------------------
utoa:
        addiu $sp, $sp, -16             # cap khung ngan xep 16 byte
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0                  # gia tri con lai
        move  $s1, $a1                  # dia chi vung dem
        move  $s2, $zero                # dem so chu so
ut_loop:                                # do-while de gia tri 0 cho chuoi "0"
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0                  # thuong -> gia tri con lai
        addiu $t0, $v1, 48              # '0' + chu so du
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)             # ky tu ket thuc '\0'
        move  $a0, $s1                  # dao chuoi chu so [0, len-1]
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2                  # tra ve so chu so
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# utoa_hw: ban sao cua utoa, thay divu_sw bang lenh phan cung divu/mflo/mfhi
#   Tham so  : $a0 = gia tri khong dau, $a1 = dia chi vung dem (>= 11 byte)
#   Tra ve   : $v0 = so chu so; chuoi trong vung dem ket thuc bang byte 0
#   Thanh ghi: $ra, $s0-$s2 (cat vao khung 16 byte: 12($sp)=$ra, 8($sp)=$s0,
#              4($sp)=$s1, 0($sp)=$s2), $t0-$t2, $a0-$a2, $v0, $v1
#----------------------------------------------------------------
utoa_hw:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
uth_loop:
        li    $t2, 10
        divu  $s0, $t2                  # dang 2 toan hang (khong dung gia lenh 3 toan hang)
        mflo  $s0                       # thuong
        mfhi  $v1                       # so du
        addiu $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        bne   $s0, $zero, uth_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)
        move  $a0, $s1
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   Tham so  : $a0, $a1
#   Tra ve   : khong
#   Thanh ghi: $t9, $v0, $a0 (thu tuc la, khong goi thu tuc khac)
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34                   # in so nguyen dang hex
        syscall
        li    $a0, 32                   # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10                   # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
