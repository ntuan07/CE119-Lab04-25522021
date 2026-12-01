#----------------------------------------------------------------
# CE119 - Thuc hanh Kien truc May tinh - LAB 04 - TN2
# Ho va ten : Pham Nang Tuan
# MSSV      : 25522021
# Tham so   : d = 1, N = 25522021, x(1) = 7, y(1) = 12
#----------------------------------------------------------------

.data
pairs:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25522021, 25522021        # N * N
        .word -25522021, 25522021       # (-N) * N

.text
.globl main
main:
        la    $s0, pairs                # con tro mang cac cap (A, B)
        li    $s1, 5                    # so cap kiem thu
m_loop:
        beq   $s1, $zero, m_done
        lw    $s2, 0($s0)               # giu A qua cac loi goi jal
        lw    $s3, 4($s0)               # giu B qua cac loi goi jal

        # 1. multu_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1                  # nua cao
        move  $a1, $v0                  # nua thap
        jal   print_pair

        # 2. multu (phan cung doi chieu)
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # 3. mult_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1                  # nua cao
        move  $a1, $v0                  # nua thap
        jal   print_pair

        # 4. mult (phan cung doi chieu)
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     m_loop
m_done:
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit theo giai thuat dich-cong (32 vong)
#   Tham so  : $a0 = so bi nhan, $a1 = so nhan (khong dau)
#   Tra ve   : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
#   Thanh ghi: $t0-$t3, $a1, $v0, $v1 (thu tuc la, khong dung ngan xep)
#              so bi nhan 64 bit = ($t1:$t0), dem vong = $t2
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0                  # so bi nhan, nua thap
        move  $t1, $zero                # so bi nhan, nua cao = 0
        move  $v0, $zero                # tich, nua thap = 0
        move  $v1, $zero                # tich, nua cao = 0
        li    $t2, 32                   # dem 32 vong lap
mu_loop:
        andi  $t3, $a1, 1               # buoc 1: kiem tra bit 0 cua so nhan
        beq   $t3, $zero, mu_shift
        addu  $v0, $v0, $t0             # cong 64 bit: nua thap
        sltu  $t3, $v0, $t0             # bit nho C tu nua thap sang nua cao
        addu  $v1, $v1, $t1             # cong nua cao
        addu  $v1, $v1, $t3             # cong them bit nho C
mu_shift:
        srl   $t3, $t0, 31              # buoc 2: lay bit 31 cua nua thap truoc khi dich
        sll   $t1, $t1, 1               # dich trai nua cao so bi nhan
        or    $t1, $t1, $t3             # dua bit 31 vao bit 0 cua nua cao
        sll   $t0, $t0, 1               # dich trai nua thap so bi nhan
        srl   $a1, $a1, 1               # buoc 3: dich phai so nhan 1 bit
        addiu $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau 32 x 32 -> 64 bit (tach dau, goi multu_sw, doi dau 64 bit)
#   Tham so  : $a0, $a1 (co dau bu 2)
#   Tra ve   : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
#   Thanh ghi: $ra, $s0 (cat vao khung 8 byte: 4($sp)=$ra, 0($sp)=$s0),
#              $a0, $a1, $v0, $v1
#----------------------------------------------------------------
mult_sw:
        addiu $sp, $sp, -8              # cap khung ngan xep 8 byte
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        xor   $s0, $a0, $a1             # bit 31 cua $s0 = dau tich
        bgez  $a0, ms_a
        subu  $a0, $zero, $a0           # |A| (subu tranh tran voi -2^31)
ms_a:
        bgez  $a1, ms_b
        subu  $a1, $zero, $a1           # |B|
ms_b:
        jal   multu_sw
        bgez  $s0, ms_done              # tich khong am -> giu nguyen
        nor   $v0, $v0, $zero           # doi dau 64 bit: dao bit roi cong 1
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        bne   $v0, $zero, ms_done       # chi nho sang nua cao khi nua thap thanh 0
        addiu $v1, $v1, 1
ms_done:
        lw    $s0, 0($sp)               # khoi phuc thanh ghi va $sp
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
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
