#----------------------------------------------------------------
# CE119 - Thuc hanh Kien truc May tinh - LAB 04 - TN1
# Ho va ten : Pham Nang Tuan
# MSSV      : 25522021
# Tham so   : d = 1, N = 25522021, P(1) = (0xFFFFFFF0, 0x00000020)
#----------------------------------------------------------------

.data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFFFFF0, 0x00000020    # P(1) voi d = 1

.text
.globl main
main:
        la    $s0, pairs                # con tro mang cac cap (A, B)
        li    $s1, 5                    # so cap can kiem thu
m_loop:
        beq   $s1, $zero, m_done
        lw    $a0, 0($s0)               # A
        lw    $a1, 4($s0)               # B
        jal   add_flags
        move  $a0, $v0                  # tong 32 bit
        move  $a1, $v1                  # ma co C + 2*V
        jal   print_pair
        addiu $s0, $s0, 8               # sang cap tiep theo (2 word = 8 byte)
        addiu $s1, $s1, -1
        j     m_loop
m_done:
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# add_flags: cong hai so 32 bit, tinh co nho C (khong dau) va tran V (co dau)
#   Tham so  : $a0 = A, $a1 = B
#   Tra ve   : $v0 = 32 bit thap cua A + B, $v1 = C + 2*V (0..3)
#   Thanh ghi: $t0-$t2, $v0, $v1 (thu tuc la, khong dung ngan xep)
#----------------------------------------------------------------
add_flags:
        addu  $v0, $a0, $a1             # tong 32 bit, khong phat sinh ngoai le
        sltu  $t0, $v0, $a0             # C = 1 neu tong (khong dau) < A
        xor   $t1, $a0, $v0             # bit 31 = 1 neu dau A khac dau tong
        xor   $t2, $a1, $v0             # bit 31 = 1 neu dau B khac dau tong
        and   $t1, $t1, $t2             # bit 31 = 1 neu ca A, B khac dau tong
        srl   $t1, $t1, 31              # V o bit 0
        sll   $t1, $t1, 1               # 2*V o bit 1
        or    $v1, $t0, $t1             # $v1 = C + 2*V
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
