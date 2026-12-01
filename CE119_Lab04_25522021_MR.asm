#----------------------------------------------------------------
# CE119 - Thuc hanh Kien truc May tinh - LAB 04 - PHAN MO RONG (MR)
# Ho va ten : Pham Nang Tuan
# MSSV      : 25522021
# Tham so   : d = 1, N = 25522021
#----------------------------------------------------------------

.data
div_pairs:
        .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1

itoa_vals:
        .word 0, 7, -7, 2147483647, 0x80000000, 25522021, -25522021

buf:    .space 16                       # vung dem >= 12 byte cho so co dau
hdr1:   .asciiz "--- div_sw vs div (thuong, so du) ---\n"
hdr2:   .asciiz "--- itoa / syscall 1 ---\n"
comma:  .asciiz ", "
vs_sep: .asciiz "  |  "
sl_sep: .asciiz " / "
nl:     .asciiz "\n"

.text
.globl main
main:
        # --- 1. Kiem thu div_sw doi chieu voi lenh div cua MARS ---
        la    $a0, hdr1
        li    $v0, 4
        syscall

        la    $s0, div_pairs
        li    $s1, 5
d_loop:
        beq   $s1, $zero, i_start
        lw    $s2, 0($s0)               # A (co dau)
        lw    $s3, 4($s0)               # B (co dau)

        # div_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw
        move  $s4, $v0                  # thuong phan mem
        move  $s5, $v1                  # so du phan mem

        move  $a0, $s4
        li    $v0, 1
        syscall
        la    $a0, comma
        li    $v0, 4
        syscall
        move  $a0, $s5
        li    $v0, 1
        syscall

        la    $a0, vs_sep
        li    $v0, 4
        syscall

        # div (phan cung, dang 2 toan hang)
        div   $s2, $s3
        mflo  $a0                       # thuong phan cung
        li    $v0, 1
        syscall
        la    $a0, comma
        li    $v0, 4
        syscall
        mfhi  $a0                       # so du phan cung
        li    $v0, 1
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     d_loop

        # --- 2. Kiem thu itoa doi chieu voi syscall 1 ---
i_start:
        la    $a0, hdr2
        li    $v0, 4
        syscall

        la    $s0, itoa_vals
        li    $s1, 7
        la    $s4, buf
i_loop:
        beq   $s1, $zero, m_done
        lw    $s2, 0($s0)
        move  $a0, $s2
        move  $a1, $s4
        jal   itoa

        move  $a0, $s4                  # chuoi do itoa tao ra
        li    $v0, 4
        syscall
        la    $a0, sl_sep
        li    $v0, 4
        syscall
        move  $a0, $s2                  # doi chieu bang syscall 1
        li    $v0, 1
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall

        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j     i_loop

m_done:
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   Tham so  : $a0 = so bi chia, $a1 = so chia (khong dau)
#   Tra ve   : $v0 = thuong, $v1 = so du
#              khi $a1 = 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   Thanh ghi: $t0-$t5, $v0, $v1 (thu tuc la, khong dung ngan xep)
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0
        move  $t1, $zero
        move  $t2, $zero
        move  $t3, $a1
        move  $v0, $zero
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1
        sltu  $t5, $t1, $t3
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2
        subu  $t0, $t0, $t2
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1
du_next:
        sll   $t5, $t3, 31
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addiu $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0
        jr    $ra

#----------------------------------------------------------------
# div_sw: chia co dau 32 bit (tach dau, goi divu_sw, so du cung dau so bi chia)
#   Tham so  : $a0 = so bi chia, $a1 = so chia (co dau bu 2)
#   Tra ve   : $v0 = thuong, $v1 = so du
#              khi $a1 = 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   Thanh ghi: $ra, $s0, $s1 (cat vao khung 12 byte: 8($sp)=$ra, 4($sp)=$s0,
#              0($sp)=$s1), $t0, $a0, $a1, $v0, $v1
#----------------------------------------------------------------
div_sw:
        bne   $a1, $zero, ds_start
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
ds_start:
        addiu $sp, $sp, -12             # cap khung ngan xep 12 byte
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        move  $s0, $a0                  # luu so bi chia goc
        move  $s1, $a1                  # luu so chia goc
        bgez  $a0, ds_a
        subu  $a0, $zero, $a0           # |A| khong dau (subu tranh tran -2^31)
ds_a:
        bgez  $a1, ds_b
        subu  $a1, $zero, $a1           # |B| khong dau
ds_b:
        jal   divu_sw
        xor   $t0, $s0, $s1             # hai so trai dau -> doi dau thuong
        bgez  $t0, ds_r
        subu  $v0, $zero, $v0
ds_r:
        bgez  $s0, ds_done              # so du cung dau voi so bi chia
        subu  $v1, $zero, $v1
ds_done:
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

#----------------------------------------------------------------
# rev_range: dao tai cho doan [l, r] trong chuoi (tai su dung LAB 03)
#   Tham so  : $a0 = dia chi chuoi, $a1 = chi so trai l, $a2 = chi so phai r
#   Tra ve   : khong
#   Thanh ghi: $t0-$t4 (thu tuc la, khong dung ngan xep)
#----------------------------------------------------------------
rev_range:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rr_done
        addu  $t1, $a0, $a1
        addu  $t2, $a0, $a2
rr_loop:
        sltu  $t0, $t1, $t2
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
# utoa: doi so khong dau 32 bit sang chuoi thap phan
#   Tham so  : $a0 = gia tri khong dau, $a1 = dia chi vung dem (>= 11 byte)
#   Tra ve   : $v0 = so chu so; chuoi ket thuc bang byte 0
#   Thanh ghi: $ra, $s0-$s2 (cat vao khung 16 byte: 12($sp)=$ra, 8($sp)=$s0,
#              4($sp)=$s1, 0($sp)=$s2), $t0, $t1, $a0-$a2, $v0, $v1
#----------------------------------------------------------------
utoa:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addiu $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        bne   $s0, $zero, ut_loop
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
# itoa: doi so co dau 32 bit sang chuoi thap phan (ghi '-' neu am roi goi utoa)
#   Tham so  : $a0 = gia tri co dau, $a1 = dia chi vung dem (>= 12 byte)
#   Tra ve   : $v0 = do dai chuoi (ke ca dau '-'); chuoi ket thuc bang byte 0
#   Thanh ghi: $ra, $s0 (cat vao khung 8 byte: 4($sp)=$ra, 0($sp)=$s0),
#              $t0, $a0, $a1, $v0
#----------------------------------------------------------------
itoa:
        addiu $sp, $sp, -8              # cap khung ngan xep 8 byte
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        move  $s0, $zero                # 0 neu khong am, 1 neu am
        bgez  $a0, it_pos
        li    $t0, 45                   # ky tu '-'
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1               # dich con tro vung dem qua dau '-'
        subu  $a0, $zero, $a0           # -(-2^31) = 0x80000000 (dung khi khong dau)
        li    $s0, 1
it_pos:
        jal   utoa
        addu  $v0, $v0, $s0
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra
