# Peripheral Address
.set CDMA, 0x70000000
.set INTC, 0x70001000


.section .text
.globl _start
.option norvc
j debug_rom
j debug_exception
.align 7
.option rvc
_start:
h0_start:
                  li x30, 0x40001106
                  csrw 0x301, x30     # MISA
kernel_sp:        
                  la x7, kernel_stack_end

trap_vec_init:    
                  la x30, mtvec_handler
                  ori x30, x30, 1     # MTVEC[1:0] = 1(Vector Mode)
                  csrw 0x305, x30     # MTVEC

pmp_setup:        
                  csrwi 0x747, 4      # mseccfg = 4 (Machine Security Configuration)
                  la x2, main         # x2 = 80003770 <main>
                  li x30, 0x0
                  add x2, x2, x30
                  srli x2, x2, 2      # x2 = 20000ddc;
                  csrw 0x3b0, x2      # pmpaddr0 = 0x20000ddc, reg0 = [0x0 - 0x80003770] (PMP Address Register)
                  la x2, main
                  li x30, 0x11111111
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b1, x2      # pmpaddr1 = 0x24445220, reg1 = [0x80003770 - 0x91114880]
                  la x2, main
                  li x30, 0x22222222
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b2, x2      # pmpaddr2 = 0x28889664, reg1 = [0x91114880 - 0xa2225992]
                  la x2, main
                  li x30, 0x33333333  
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b3, x2      # pmpaddr3 = 0x2cccdaa8, reg1 = [0xa2225992 - 0xb3336aa3]
                  li x2, 0xf0f0f0f
                  csrw 0x3a0, x2      # pmpcfg0 = {pmp3cfg, pmp2cfg, pmp1cfg, pmp0cfg}, pmp0cfg = 8'b0 0 0 0 1 1 1 1
                  la x2, main         #                                                              | \ / \ / | | |
                  li x30, 0x44444444  #                                                              L  0   A  X W R
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b4, x2      # pmpaddr4 = 0x31111eed, reg1 = [0xb3336aa3 - 0xc4447bb4]
                  la x2, main
                  li x30, 0x55555555
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b5, x2      # pmpaddr5 = 0x35556331, reg1 = [0xc4447bb4 - 0xd5558cc5]
                  la x2, main
                  li x30, 0x66666666
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b6, x2      # # pmpaddr5 = 0x35556331, reg1 = [0xc4447bb4 - 0xd5558cc5]
                  la x2, main
                  li x30, 0x77777777
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b7, x2
                  li x2, 0xf0f0f0f
                  csrw 0x3a1, x2
                  la x2, main
                  li x30, 0x88888888
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b8, x2
                  la x2, main
                  li x30, 0x99999999
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3b9, x2
                  la x2, main
                  li x30, 0xaaaaaaaa
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3ba, x2
                  la x2, main
                  li x30, 0xbbbbbbbb
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3bb, x2
                  li x2, 0xf0f0f0f
                  csrw 0x3a2, x2
                  la x2, main
                  li x30, 0xcccccccc
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3bc, x2
                  la x2, main
                  li x30, 0xdddddddd
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3bd, x2
                  la x2, main
                  li x30, 0xeeeeeeee
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3be, x2
                  la x2, main
                  li x30, 0xffffffff
                  add x2, x2, x30
                  srli x2, x2, 2
                  csrw 0x3bf, x2        # pmpaddr15 
                  li x2, 0xf0f0f0f
                  csrw 0x3a3, x2        # pmpcfg3 PMP Configuration Register

mepc_setup:       
                  la x30, init
                  csrw 0x341, x30

custom_csr_setup: 
                  csrwi 0x7c0, 1

init_machine_mode:
                  li x30, 0x5dc018f2        # li x30, 0x1880
                  csrw 0x300, x30           # MSTATUS
                  li x30, 0x3d95afbb        # li x30, 0x0888
                  csrw 0x304, x30           # MIE
                  li x31, 0x8ffffffc        # x31 = Signature Address
                  li x30, 0x300             # x30 = MSTATUS Address
                  slli x30, x30, 8
                  addi x30, x30, 0x3        
                  sw x30, 0(x31)
                  csrr x30, 0x300
                  sw x30, 0(x31)
                  li x31, 0x8ffffffc
                  li x30, 0x304
                  slli x30, x30, 8
                  addi x30, x30, 0x3
                  sw x30, 0(x31)
                  csrr x30, 0x304
                  sw x30, 0(x31)
                  mret

axi_intr_ctrl_setup:
                  li t0, CDMA
                  li t1, INTC
                  sw t0, 0x168(t1)    # IVAR_26 = CDMA_addr
                  li t6, 0x3
                  sw t6, 0x1c(t1)     # MER = 'b11
                  li t6, 0xffffffff
                  sw t6, 0x8(t1)      # IER = 32'hffff_ffff
                  sw x0, 0x20(t1)     # IMR = 0
                  li t6, 26           # CDMA Index = 26
                  sw t6, 0x18(t1)     # IVR = CDMA Index
                  ret

axi_cdma_init:    
                  li t0, CDMA
                  li t1, 2
                  sw t1, 0x04(t0)
                  ret
                  
init:             
                  jal ra, axi_intr_ctrl_setup
                  jal ra, axi_cdma_init
                  li x0, 0x80000000
                  li x1, 0xf46b9f66
                  li x2, 0xe
                  li x3, 0x0
                  li x4, 0x0
                  li x5, 0x3140331b
                  li x6, 0xce105c1a
                  li x8, 0x0
                  li x9, 0x0
                  li x10, 0xfb499409
                  li x11, 0x1b5308f0
                  li x12, 0x80000000
                  li x13, 0xfea08a42
                  li x14, 0xf5c65890
                  li x15, 0x0
                  li x17, 0x0
                  li x18, 0x80000000
                  li x19, 0x0
                  li x20, 0x80000000
                  li x21, 0xf032cc77
                  li x22, 0xd
                  li x23, 0xd
                  li x24, 0xf7ad4880
                  li x25, 0x0
                  li x26, 0x80000000
                  li x27, 0x199ee2a9
                  li x28, 0x0
                  li x29, 0xc
                  li x30, 0x80000000
                  li x31, 0x0
                  la x16, user_stack_end
                  li x31, 0x8ffffffc
                  li x30, 0x0
                  slli x30, x30, 8
                  addi x30, x30, 0x0
                  sw x30, 0(x31)
                  j main
# Routines
test_done:        
                  li x31, 0x8ffffff8
                  li x30, 0x0
                  slli x30, x30, 8
                  addi x30, x30, 0x1
                  sw x30, 0(x31)
                  ecall

test_fail:        
                  li x31, 0x8ffffff8
                  li x30, 0x1
                  slli x30, x30, 8
                  addi x30, x30, 0x1
                  sw x30, 0(x31)
                  ecall

cdma_driver:      
          addi x16, x16, -20    # Making Space for Stack
          sw t0, 0(x16)
          sw t1, 4(x16)
          sw t6, 8(x16)
          sw t3, 12(x16)
          sw ra, 16(x16)
          la t0, CDMA
1:                
          lw t1, 0x04(t0)       # t1 = CDMA_SR
          li t6, 0x7772         # t6 = 0x7772
          and t3, t1, t6        # CDMA_SR & t6
          li t6, 2
          bne t3, t6, 1b        # IDLE !=1 Repeat
          bne a0,x0,2f          # Branch to SG mode if (a0 == 1)
# Normal Mode
          sw a2, 0x0(t0)        # CDMA_CR[12] & [14] = 1(ERR & IRQ En) #3li t6, 0x00005000     
          sw a3, 0x18(t0)       # SA = a3
          sw a4, 0x20(t0)       # DA = a4
          sw a5, 0x28(t0)       # BTT = a5
          j 3f
# SG Mode
2:                
          sw x0, 0x00(t0)       # Resetting the Control Register
          li t1, 0x8
          sw t1, 0x00(t0)       # CR SG mode toggle
          sw a5, 0x08(t0)       # CD = a5
          sw a2, 0x00(t0)       # CR = a2
          sw a7, 0x10(t0)       # TD_LSB = a7
          sw x0, 0x14(t0)       # TD_MSB = 0
# Stack restore
3:
          lw t0, 0(x16)         # Load back the Values of Temp Registers from Stack
          lw t1, 4(x16)
          lw t6, 8(x16)
          lw t3, 12(x16)
          lw ra, 16(x16)
          addi x16, x16, 20
          ret
          
mmode_intr_vector_1:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_2:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_3:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_4:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_5:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_6:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_7:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_8:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_9:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_10:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_11:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6         # Corestatus = HANDLING_IRQ
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)      # 
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300       # 0x300 = CSR_MSTATUS
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)      # Indicating TB that Signature address is being updated with CSR REGISTERS value
          csrr x30, 0x300     # Reading the value of CSR_MSTATUS reg
          sw x30, 0(x31)      # Updating CSR_MSTATUS value into Signature Address
          li x31, 0x8ffffffc
          li x30, 0x342       # 0x342 = CSR_MCAUSE
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)      # Indicating TB
          csrr x30, 0x342     # Reading  CSR_MCAUSE
          sw x30, 0(x31)      # Updating CSR_MCAUSE into Signature Address
          li x31, 0x8ffffffc
          li x30, 0x304       # 0x342 = CSR_MIE
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)      # Indicating TB
          csrr x30, 0x304     # Reading  CSR_MIE
          sw x30, 0(x31)      # Updating CSR_MIE into Signature Address
          li t0, INTC
          lw t1, 0x18(t0)     # t1 = IVR 
          slli t1, t1, 2      # t1 = IVR * 4
          la t6, axi_intr_vec # t6 = addr of axi_intr_vec
          add t1, t1, t6      # t1 = t6 + (IVR * 4)
          jalr ra, t1, 0      # Jump to intr handler(cdma_intr_handler)
          lw t1, 0x18(t0)     # t1 = IVR
          li t6, 0x01         # t6 = 1
          sll t6, t6, t1      # t6 << IVR
          sw t6, 0xC(t0)      # IAR[IVR] = 1
          li x31, 0x8ffffffc
          li x30, 0x344       # 0x344 = CSR_MIP
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)      # Indicating TB
          csrr x30, 0x344     # Reading  CSR_MIP
          sw x30, 0(x31)      # Updating CSR_MIP into Signature Address
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_12:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_13:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_14:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_15:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_16:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_17:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_18:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_19:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_20:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_21:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_22:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_23:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_24:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_25:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_26:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_27:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_28:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_29:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_30:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

mmode_intr_vector_31:
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x6
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x342 # MCAUSE
          srli x30, x30, 0x1f
          beqz x30, 1f
          li x31, 0x8ffffffc
          li x30, 0x300
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x300
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x304
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x304
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x344
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x344
          sw x30, 0(x31)
          j mmode_intr_handler
          1: la x2, test_done
          jalr x0, x2, 0

.align           8
mtvec_handler:    
          .option norvc;
          j mmode_exception_handler
          j mmode_intr_vector_1
          j mmode_intr_vector_2
          j mmode_intr_vector_3
          j mmode_intr_vector_4
          j mmode_intr_vector_5
          j mmode_intr_vector_6
          j mmode_intr_vector_7
          j mmode_intr_vector_8
          j mmode_intr_vector_9
          j mmode_intr_vector_10
          j mmode_intr_vector_11
          j mmode_intr_vector_12
          j mmode_intr_vector_13
          j mmode_intr_vector_14
          j mmode_intr_vector_15
          j mmode_intr_vector_16
          j mmode_intr_vector_17
          j mmode_intr_vector_18
          j mmode_intr_vector_19
          j mmode_intr_vector_20
          j mmode_intr_vector_21
          j mmode_intr_vector_22
          j mmode_intr_vector_23
          j mmode_intr_vector_24
          j mmode_intr_vector_25
          j mmode_intr_vector_26
          j mmode_intr_vector_27
          j mmode_intr_vector_28
          j mmode_intr_vector_29
          j mmode_intr_vector_30
          j mmode_intr_vector_31
          .option rvc;

mmode_exception_handler:
          csrr x30, 0x342 # MCAUSE
          addi x7, x7, -4
          sw  x16, (x7)
          add x16, x7, zero
          addi x16, x16, -128
          sw  x1, 4(x16)
          sw  x2, 8(x16)
          sw  x3, 12(x16)
          sw  x4, 16(x16)
          sw  x5, 20(x16)
          sw  x6, 24(x16)
          sw  x7, 28(x16)
          sw  x8, 32(x16)
          sw  x9, 36(x16)
          sw  x10, 40(x16)
          sw  x11, 44(x16)
          sw  x12, 48(x16)
          sw  x13, 52(x16)
          sw  x14, 56(x16)
          sw  x15, 60(x16)
          sw  x16, 64(x16)
          sw  x17, 68(x16)
          sw  x18, 72(x16)
          sw  x19, 76(x16)
          sw  x20, 80(x16)
          sw  x21, 84(x16)
          sw  x22, 88(x16)
          sw  x23, 92(x16)
          sw  x24, 96(x16)
          sw  x25, 100(x16)
          sw  x26, 104(x16)
          sw  x27, 108(x16)
          sw  x28, 112(x16)
          sw  x29, 116(x16)
          sw  x30, 120(x16)
          sw  x31, 124(x16)
          add x7, x16, zero
          li x31, 0x8ffffffc
          li x30, 0x8
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          csrr x30, 0x341 # MEPC
          csrr x30, 0x342 # MCAUSE
          li x31, 0x3 # BREAKPOINT
          beq x30, x31, ebreak_handler
          li x31, 0x8 # ECALL_UMODE
          beq x30, x31, ecall_handler
          li x31, 0x9 # ECALL_SMODE
          beq x30, x31, ecall_handler
          li x31, 0xb # ECALL_MMODE
          beq x30, x31, ecall_handler
          li x31, 0x1
          beq x30, x31, instr_fault_handler
          li x31, 0x5
          beq x30, x31, load_fault_handler
          li x31, 0x7
          beq x30, x31, store_fault_handler
          li x31, 0xc
          beq x30, x31, pt_fault_handler
          li x31, 0xd
          beq x30, x31, pt_fault_handler
          li x31, 0xf
          beq x30, x31, pt_fault_handler
          li x31, 0x2 # ILLEGAL_INSTRUCTION
          beq x30, x31, illegal_instr_handler
          csrr x31, 0x343 # MTVAL
          1: la x2, test_done
          jalr x1, x2, 0

ecall_handler:    
          li x31, 0x8ffffffc
          li x30, 0xb00
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb00
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb80
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb80
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb03
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb03
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb83
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb83
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb04
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb04
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb84
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb84
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb05
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb05
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb85
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb85
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb06
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb06
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb86
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb86
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb07
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb07
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb87
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb87
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb08
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb08
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb88
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb88
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb09
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb09
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb89
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb89
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb0a
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb0a
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb8a
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb8a
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb0b
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb0b
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb8b
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb8b
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb0c
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb0c
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0xb8c
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0xb8c
          sw x30, 0(x31)
          la x30, _start
          sw x0, 0(x30)
          sw x1, 4(x30)
          sw x2, 8(x30)
          sw x3, 12(x30)
          sw x4, 16(x30)
          sw x5, 20(x30)
          sw x6, 24(x30)
          sw x7, 28(x30)
          sw x8, 32(x30)
          sw x9, 36(x30)
          sw x10, 40(x30)
          sw x11, 44(x30)
          sw x12, 48(x30)
          sw x13, 52(x30)
          sw x14, 56(x30)
          sw x15, 60(x30)
          sw x16, 64(x30)
          sw x17, 68(x30)
          sw x18, 72(x30)
          sw x19, 76(x30)
          sw x20, 80(x30)
          sw x21, 84(x30)
          sw x22, 88(x30)
          sw x23, 92(x30)
          sw x24, 96(x30)
          sw x25, 100(x30)
          sw x26, 104(x30)
          sw x27, 108(x30)
          sw x28, 112(x30)
          sw x29, 116(x30)
          sw x30, 120(x30)
          sw x31, 124(x30)
          csrr  x30, 0x341
          addi  x30, x30, 4
          csrw  0x341, x30
          mret

instr_fault_handler:
          li x31, 0x8ffffffc
          li x30, 0x9
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x30, 0
          mv x18, x30
          li x9, 0
          0: mv x30, x18
          mv x2, x30
          li x2, 0
          beq x30, x2, 1f
          li x2, 1
          beq x30, x2, 2f
          li x2, 2
          beq x30, x2, 3f
          li x2, 3
          beq x30, x2, 4f
          li x2, 4
          beq x30, x2, 5f
          li x2, 5
          beq x30, x2, 6f
          li x2, 6
          beq x30, x2, 7f
          li x2, 7
          beq x30, x2, 8f
          li x2, 8
          beq x30, x2, 9f
          li x2, 9
          beq x30, x2, 10f
          li x2, 10
          beq x30, x2, 11f
          li x2, 11
          beq x30, x2, 12f
          li x2, 12
          beq x30, x2, 13f
          li x2, 13
          beq x30, x2, 14f
          li x2, 14
          beq x30, x2, 15f
          li x2, 15
          beq x30, x2, 16f
          1: csrr x31, 0x3b0
          csrr x4, 0x3a0
          j 17f
          2: csrr x31, 0x3b1
          csrr x4, 0x3a0
          j 17f
          3: csrr x31, 0x3b2
          csrr x4, 0x3a0
          j 17f
          4: csrr x31, 0x3b3
          csrr x4, 0x3a0
          j 17f
          5: csrr x31, 0x3b4
          csrr x4, 0x3a1
          j 17f
          6: csrr x31, 0x3b5
          csrr x4, 0x3a1
          j 17f
          7: csrr x31, 0x3b6
          csrr x4, 0x3a1
          j 17f
          8: csrr x31, 0x3b7
          csrr x4, 0x3a1
          j 17f
          9: csrr x31, 0x3b8
          csrr x4, 0x3a2
          j 17f
          10: csrr x31, 0x3b9
          csrr x4, 0x3a2
          j 17f
          11: csrr x31, 0x3ba
          csrr x4, 0x3a2
          j 17f
          12: csrr x31, 0x3bb
          csrr x4, 0x3a2
          j 17f
          13: csrr x31, 0x3bc
          csrr x4, 0x3a3
          j 17f
          14: csrr x31, 0x3bd
          csrr x4, 0x3a3
          j 17f
          15: csrr x31, 0x3be
          csrr x4, 0x3a3
          j 17f
          16: csrr x31, 0x3bf
          csrr x4, 0x3a3
          j 17f
          17: li x13, 4
          slli x30, x18, 30
          srli x30, x30, 30
          sub x2, x13, x30
          addi x2, x2, -1
          slli x2, x2, 3
          sll x13, x4, x2
          slli x30, x30, 3
          add x2, x2, x30
          srl x13, x13, x2
          slli x2, x13, 27
          srli x2, x2, 30
          beqz x2, 20f
          li x30, 1
          beq x2, x30, 21f
          li x30, 2
          beq x2, x30, 24f
          li x30, 3
          beq x2, x30, 25f
          la x30, test_done
          jalr x0, x30, 0
          18: mv x30, x18
          mv x9, x31
          addi x30, x30, 1
          mv x18, x30
          li x31, 16
          ble x31, x30, 19f
          j 0b
          19: csrr x30, 0x747
          andi x30, x30, 2
          bnez x30, 27f
          la x30, test_done
          jalr x0, x30, 0
          20: j 18b
          21: mv x30, x18
          csrr x2, 0x343
          srli x2, x2, 2
          bnez x30, 22f
          bltz x2, 18b
          j 23f
          22: bgtu x9, x2, 18b
          23: bleu x31, x2, 18b
          j 26f
          24: csrr x30, 0x343
          srli x30, x30, 2
          slli x2, x31, 2
          srli x2, x2, 2
          bne x30, x2, 18b
          j 26f
          25: csrr x30, 0x343
          srli x30, x30, 2
          srli x30, x30, 0
          slli x30, x30, 0
          slli x2, x31, 2
          srli x2, x2, 2
          srli x2, x2, 0
          slli x2, x2, 0
          bne x30, x2, 18b
          j 26f
          26: csrr x2, 0x747
          andi x2, x2, 1
          bnez x2, 27f
          andi x2, x13, 128
          bnez x2, 27f
          j 29f
          27: la x30, test_done
          jalr x0, x30, 0
          29: ori x13, x13, 4
          li x2, 30
          sll x30, x18, x2
          srl x30, x30, x2
          slli x2, x30, 3
          sll x13, x13, x2
          or x4, x4, x13
          mv x30, x18
          srli x30, x30, 2
          beqz x30, 30f
          li x2, 1
          beq x30, x2, 31f
          li x2, 2
          beq x30, x2, 32f
          li x2, 3
          beq x30, x2, 33f
          30: csrw 0x3a0, x4
          j 34f
          31: csrw 0x3a1, x4
          j 34f
          32: csrw 0x3a2, x4
          j 34f
          33: csrw 0x3a3, x4
          34: nop
          add x16, x7, zero
          lw  x1, 4(x16)
          lw  x2, 8(x16)
          lw  x3, 12(x16)
          lw  x4, 16(x16)
          lw  x5, 20(x16)
          lw  x6, 24(x16)
          lw  x7, 28(x16)
          lw  x8, 32(x16)
          lw  x9, 36(x16)
          lw  x10, 40(x16)
          lw  x11, 44(x16)
          lw  x12, 48(x16)
          lw  x13, 52(x16)
          lw  x14, 56(x16)
          lw  x15, 60(x16)
          lw  x16, 64(x16)
          lw  x17, 68(x16)
          lw  x18, 72(x16)
          lw  x19, 76(x16)
          lw  x20, 80(x16)
          lw  x21, 84(x16)
          lw  x22, 88(x16)
          lw  x23, 92(x16)
          lw  x24, 96(x16)
          lw  x25, 100(x16)
          lw  x26, 104(x16)
          lw  x27, 108(x16)
          lw  x28, 112(x16)
          lw  x29, 116(x16)
          lw  x30, 120(x16)
          lw  x31, 124(x16)
          addi x16, x16, 128
          add x7, x16, zero
          lw  x16, (x7)
          addi x7, x7, 4
          mret

load_fault_handler:
          li x31, 0x8ffffffc
          li x30, 0xb
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x30, 0
          mv x18, x30
          li x9, 0
          0: mv x30, x18
          mv x2, x30
          li x2, 0
          beq x30, x2, 1f
          li x2, 1
          beq x30, x2, 2f
          li x2, 2
          beq x30, x2, 3f
          li x2, 3
          beq x30, x2, 4f
          li x2, 4
          beq x30, x2, 5f
          li x2, 5
          beq x30, x2, 6f
          li x2, 6
          beq x30, x2, 7f
          li x2, 7
          beq x30, x2, 8f
          li x2, 8
          beq x30, x2, 9f
          li x2, 9
          beq x30, x2, 10f
          li x2, 10
          beq x30, x2, 11f
          li x2, 11
          beq x30, x2, 12f
          li x2, 12
          beq x30, x2, 13f
          li x2, 13
          beq x30, x2, 14f
          li x2, 14
          beq x30, x2, 15f
          li x2, 15
          beq x30, x2, 16f
          1: csrr x31, 0x3b0
          csrr x4, 0x3a0
          j 17f
          2: csrr x31, 0x3b1
          csrr x4, 0x3a0
          j 17f
          3: csrr x31, 0x3b2
          csrr x4, 0x3a0
          j 17f
          4: csrr x31, 0x3b3
          csrr x4, 0x3a0
          j 17f
          5: csrr x31, 0x3b4
          csrr x4, 0x3a1
          j 17f
          6: csrr x31, 0x3b5
          csrr x4, 0x3a1
          j 17f
          7: csrr x31, 0x3b6
          csrr x4, 0x3a1
          j 17f
          8: csrr x31, 0x3b7
          csrr x4, 0x3a1
          j 17f
          9: csrr x31, 0x3b8
          csrr x4, 0x3a2
          j 17f
          10: csrr x31, 0x3b9
          csrr x4, 0x3a2
          j 17f
          11: csrr x31, 0x3ba
          csrr x4, 0x3a2
          j 17f
          12: csrr x31, 0x3bb
          csrr x4, 0x3a2
          j 17f
          13: csrr x31, 0x3bc
          csrr x4, 0x3a3
          j 17f
          14: csrr x31, 0x3bd
          csrr x4, 0x3a3
          j 17f
          15: csrr x31, 0x3be
          csrr x4, 0x3a3
          j 17f
          16: csrr x31, 0x3bf
          csrr x4, 0x3a3
          j 17f
          17: li x13, 4
          slli x30, x18, 30
          srli x30, x30, 30
          sub x2, x13, x30
          addi x2, x2, -1
          slli x2, x2, 3
          sll x13, x4, x2
          slli x30, x30, 3
          add x2, x2, x30
          srl x13, x13, x2
          slli x2, x13, 27
          srli x2, x2, 30
          beqz x2, 20f
          li x30, 1
          beq x2, x30, 21f
          li x30, 2
          beq x2, x30, 24f
          li x30, 3
          beq x2, x30, 25f
          la x30, test_done
          jalr x0, x30, 0
          18: mv x30, x18
          mv x9, x31
          addi x30, x30, 1
          mv x18, x30
          li x31, 16
          ble x31, x30, 19f
          j 0b
          19: csrr x30, 0x747
          andi x30, x30, 2
          bnez x30, 27f
          la x30, test_done
          jalr x0, x30, 0
          20: j 18b
          21: mv x30, x18
          csrr x2, 0x343
          srli x2, x2, 2
          bnez x30, 22f
          bltz x2, 18b
          j 23f
          22: bgtu x9, x2, 18b
          23: bleu x31, x2, 18b
          j 26f
          24: csrr x30, 0x343
          srli x30, x30, 2
          slli x2, x31, 2
          srli x2, x2, 2
          bne x30, x2, 18b
          j 26f
          25: csrr x30, 0x343
          srli x30, x30, 2
          srli x30, x30, 0
          slli x30, x30, 0
          slli x2, x31, 2
          srli x2, x2, 2
          srli x2, x2, 0
          slli x2, x2, 0
          bne x30, x2, 18b
          j 26f
          26: csrr x2, 0x747
          andi x2, x2, 1
          bnez x2, 27f
          andi x2, x13, 128
          bnez x2, 27f
          j 29f
          27: csrr x30, 0x341
          la x2, main
          bge x30, x2, 40f
          la x30, test_done
          jalr x0, x30, 0
          40: lw x30, 0(x30)
          li x2, 3
          and x30, x30, x2
          beq x30, x2, 28f
          csrr x30, 0x341
          addi x30, x30, 2
          csrw 0x341, x30
          j 34f
          28: csrr x30, 0x341
          addi x30, x30, 4
          csrw 0x341, x30
          j 34f
          29: ori x13, x13, 1
          li x2, 30
          sll x30, x18, x2
          srl x30, x30, x2
          slli x2, x30, 3
          sll x13, x13, x2
          or x4, x4, x13
          mv x30, x18
          srli x30, x30, 2
          beqz x30, 30f
          li x2, 1
          beq x30, x2, 31f
          li x2, 2
          beq x30, x2, 32f
          li x2, 3
          beq x30, x2, 33f
          30: csrw 0x3a0, x4
          j 34f
          31: csrw 0x3a1, x4
          j 34f
          32: csrw 0x3a2, x4
          j 34f
          33: csrw 0x3a3, x4
          34: nop
          add x16, x7, zero
          lw  x1, 4(x16)
          lw  x2, 8(x16)
          lw  x3, 12(x16)
          lw  x4, 16(x16)
          lw  x5, 20(x16)
          lw  x6, 24(x16)
          lw  x7, 28(x16)
          lw  x8, 32(x16)
          lw  x9, 36(x16)
          lw  x10, 40(x16)
          lw  x11, 44(x16)
          lw  x12, 48(x16)
          lw  x13, 52(x16)
          lw  x14, 56(x16)
          lw  x15, 60(x16)
          lw  x16, 64(x16)
          lw  x17, 68(x16)
          lw  x18, 72(x16)
          lw  x19, 76(x16)
          lw  x20, 80(x16)
          lw  x21, 84(x16)
          lw  x22, 88(x16)
          lw  x23, 92(x16)
          lw  x24, 96(x16)
          lw  x25, 100(x16)
          lw  x26, 104(x16)
          lw  x27, 108(x16)
          lw  x28, 112(x16)
          lw  x29, 116(x16)
          lw  x30, 120(x16)
          lw  x31, 124(x16)
          addi x16, x16, 128
          add x7, x16, zero
          lw  x16, (x7)
          addi x7, x7, 4
          mret

store_fault_handler:
          li x31, 0x8ffffffc
          li x30, 0xc
          slli x30, x30, 8
          addi x30, x30, 0x0
          sw x30, 0(x31)
          li x31, 0x8ffffffc
          li x30, 0x342
          slli x30, x30, 8
          addi x30, x30, 0x3
          sw x30, 0(x31)
          csrr x30, 0x342
          sw x30, 0(x31)
          li x30, 0
          mv x18, x30
          li x9, 0
          0: mv x30, x18
          mv x2, x30
          li x2, 0
          beq x30, x2, 1f
          li x2, 1
          beq x30, x2, 2f
          li x2, 2
          beq x30, x2, 3f
          li x2, 3
          beq x30, x2, 4f
          li x2, 4
          beq x30, x2, 5f
          li x2, 5
          beq x30, x2, 6f
          li x2, 6
          beq x30, x2, 7f
          li x2, 7
          beq x30, x2, 8f
          li x2, 8
          beq x30, x2, 9f
          li x2, 9
          beq x30, x2, 10f
          li x2, 10
          beq x30, x2, 11f
          li x2, 11
          beq x30, x2, 12f
          li x2, 12
          beq x30, x2, 13f
          li x2, 13
          beq x30, x2, 14f
          li x2, 14
          beq x30, x2, 15f
          li x2, 15
          beq x30, x2, 16f
          1: csrr x31, 0x3b0
          csrr x4, 0x3a0
          j 17f
          2: csrr x31, 0x3b1
          csrr x4, 0x3a0
          j 17f
          3: csrr x31, 0x3b2
          csrr x4, 0x3a0
          j 17f
          4: csrr x31, 0x3b3
          csrr x4, 0x3a0
          j 17f
          5: csrr x31, 0x3b4
          csrr x4, 0x3a1
          j 17f
          6: csrr x31, 0x3b5
          csrr x4, 0x3a1
          j 17f
          7: csrr x31, 0x3b6
          csrr x4, 0x3a1
          j 17f
          8: csrr x31, 0x3b7
          csrr x4, 0x3a1
          j 17f
          9: csrr x31, 0x3b8
          csrr x4, 0x3a2
          j 17f
          10: csrr x31, 0x3b9
          csrr x4, 0x3a2
          j 17f
          11: csrr x31, 0x3ba
          csrr x4, 0x3a2
          j 17f
          12: csrr x31, 0x3bb
          csrr x4, 0x3a2
          j 17f
          13: csrr x31, 0x3bc
          csrr x4, 0x3a3
          j 17f
          14: csrr x31, 0x3bd
          csrr x4, 0x3a3
          j 17f
          15: csrr x31, 0x3be
          csrr x4, 0x3a3
          j 17f
          16: csrr x31, 0x3bf
          csrr x4, 0x3a3
          j 17f
          17: li x13, 4
          slli x30, x18, 30
          srli x30, x30, 30
          sub x2, x13, x30
          addi x2, x2, -1
          slli x2, x2, 3
          sll x13, x4, x2
          slli x30, x30, 3
          add x2, x2, x30
          srl x13, x13, x2
          slli x2, x13, 27
          srli x2, x2, 30
          beqz x2, 20f
          li x30, 1
          beq x2, x30, 21f
          li x30, 2
          beq x2, x30, 24f
          li x30, 3
          beq x2, x30, 25f
          la x30, test_done
          jalr x0, x30, 0
          18: mv x30, x18
          mv x9, x31
          addi x30, x30, 1
          mv x18, x30
          li x31, 16
          ble x31, x30, 19f
          j 0b
          19: csrr x30, 0x747
          andi x30, x30, 2
          bnez x30, 27f
          la x30, test_done
          jalr x0, x30, 0
          20: j 18b
          21: mv x30, x18
          csrr x2, 0x343
          srli x2, x2, 2
          bnez x30, 22f
          bltz x2, 18b
          j 23f
          22: bgtu x9, x2, 18b
          23: bleu x31, x2, 18b
          j 26f
          24: csrr x30, 0x343
          srli x30, x30, 2
          slli x2, x31, 2
          srli x2, x2, 2
          bne x30, x2, 18b
          j 26f
          25: csrr x30, 0x343
          srli x30, x30, 2
          srli x30, x30, 0
          slli x30, x30, 0
          slli x2, x31, 2
          srli x2, x2, 2
          srli x2, x2, 0
          slli x2, x2, 0
          bne x30, x2, 18b
          j 26f
          26: csrr x2, 0x747
          andi x2, x2, 1
          bnez x2, 27f
          andi x2, x13, 128
          bnez x2, 27f
          j 29f
          27: csrr x30, 0x341
          lw x30, 0(x30)
          li x2, 3
          and x30, x30, x2
          beq x30, x2, 28f
          csrr x30, 0x341
          addi x30, x30, 2
          csrw 0x341, x30
          j 34f
          28: csrr x30, 0x341
          addi x30, x30, 4
          csrw 0x341, x30
          j 34f
          29: ori x13, x13, 3
          li x2, 30
          sll x30, x18, x2
          srl x30, x30, x2
          slli x2, x30, 3
          sll x13, x13, x2
          or x4, x4, x13
          mv x30, x18
          srli x30, x30, 2
          beqz x30, 30f
          li x2, 1
          beq x30, x2, 31f
          li x2, 2
          beq x30, x2, 32f
          li x2, 3
          beq x30, x2, 33f
          30: csrw 0x3a0, x4
          j 34f
          31: csrw 0x3a1, x4
          j 34f
          32: csrw 0x3a2, x4
          j 34f
          33: csrw 0x3a3, x4
          34: nop
          add x16, x7, zero
          lw  x1, 4(x16)
          lw  x2, 8(x16)
          lw  x3, 12(x16)
          lw  x4, 16(x16)
          lw  x5, 20(x16)
          lw  x6, 24(x16)
          lw  x7, 28(x16)
          lw  x8, 32(x16)
          lw  x9, 36(x16)
          lw  x10, 40(x16)
          lw  x11, 44(x16)
          lw  x12, 48(x16)
          lw  x13, 52(x16)
          lw  x14, 56(x16)
          lw  x15, 60(x16)
          lw  x16, 64(x16)
          lw  x17, 68(x16)
          lw  x18, 72(x16)
          lw  x19, 76(x16)
          lw  x20, 80(x16)
          lw  x21, 84(x16)
          lw  x22, 88(x16)
          lw  x23, 92(x16)
          lw  x24, 96(x16)
          lw  x25, 100(x16)
          lw  x26, 104(x16)
          lw  x27, 108(x16)
          lw  x28, 112(x16)
          lw  x29, 116(x16)
          lw  x30, 120(x16)
          lw  x31, 124(x16)
          addi x16, x16, 128
          add x7, x16, zero
          lw  x16, (x7)
          addi x7, x7, 4
          mret

cdma_intr_handler:
                  addi x16, x16, -16
                  sw t0, 0(x16)
                  sw t1, 4(x16)
                  sw x30, 8(x16)
                  sw x31, 12(x16)

                  li t0, INTC
                  lw x30, 0x18(t0)      # x30 = IVR
                  li x31, 0x8ffffffc
                  slli x30, x30, 8      # x30[31:8] = IVR
                  addi x30, x30, 4      # x30[7:0] = IRQ_STATUS
                  sw x30, 0(x31)        # Mem[Signature Address] = IVR & IRQ_STATUS
                  li t0, CDMA
                  lw x30, 0x04(t0)      # x30 = CDMA SR
                  sw x30, 0(x31)        # Mem[Signature Address] = CDMA SR
                  li t1, 0x7000         # IOC, Err, Delay IRQ = 3'b111
                  sw t1, 0x04(t0)       # CDMA SR = 0x7000
                  sw t1, 0x04(t0)

                  lw t0, 0(x16)
                  lw t1, 4(x16)
                  lw x30, 8(x16)
                  lw x31, 12(x16)
                  addi x16, x16, 16
                  ret
axi_dist_handler:
                  ret

.align           8
axi_intr_vec:    
                  .option norvc;
                  .skip 104
                  j cdma_intr_handler
                  j axi_dist_handler
                  /*j axi_intr_vector_2
                  j axi_intr_vector_3
                  j axi_intr_vector_4
                  j axi_intr_vector_5
                  j axi_intr_vector_6
                  j axi_intr_vector_7
                  j axi_intr_vector_8
                  j axi_intr_vector_9
                  */
                  .option rvc



.align 2
main:             
                  csrrwi       s7, 0x340, 18
                  slli         a1, t6, 9
                  slli         a1, t6, 9
                  sltu         a3, s2, a3
                  c.xor        a5, a2
                  c.lui        s0, 18
                  c.nop
                  csrrc        t4, 0x340, t1
                  c.addi       a2, 28
                  csrrc        t4, 0x340, t1
                   srai         a1, s2, 6
                  srl          s7, s4, s5
                  sltu         a3, t0, ra
                  mul          s10, t2, a4
                  mul          s10, t2, a4
                  sltu         a3, t0, ra
                  c.sub        a1, a5
                  xor          a5, t5, s5
                  c.mv         s1, tp
                  auipc        t1, 575166
                  c.srli       s1, 16
                  c.and        a4, a2
                  li           a4, 0x200
                  #sw           a4, 0x200(x0)
                  li t3, 0x90001000
                  sw a4, 0x0(t3)
                  li a0, 0                # SG_MODE = 0
                  li a2, 0x00005000       # CDMA CR = 
                  li a3, 0x80000000       # CDMA SA = 0x8000_0000
                  li a4, 0x90000000       # CDMA DA = 0x9000_0000
                  li a5, 500              # CDMA BTT = 0
                  li a7, 0                # CDMA TD = 0
                  jal ra, cdma_driver     # Branch to cdma_driver label


                  li x1, 0x80000000
                  #li t3, 50
               1: lw t0, 0x2(x1)    # 0x800037d6 + 4
                  lw t1, 0x6(x1)    # 0x800037d6 + 8
                  lw t6, 0xa(x1)
                  lw t3, 0xe(x1)   # fault
                  lw t4, 0x12(x1)
                  lw t0, 0x16(x1)
                  lw t6, 0x1a(x1)
                  lw t3, 0x1e(x1)
                  lw t4, 0x22(x1)
                  #addi t3, t3, -1
                  nop
                  nop
                  nop
                  nop
                  nop
                  #bne x0, t3, 1b
                  li t3, 0x90001000
                  lw t3, 0x0(t3)
                  bne x0, t3, 1b
                  j test_done
                  
write_tohost:     
                  sw gp, tohost, t5

_exit:            
                  j write_tohost

debug_rom:        
                  dret

debug_exception:  
                  dret

instr_end:        
                  nop
.section .data
.align 6; .global tohost; tohost: .dword 0;
.align 6; .global fromhost; fromhost: .dword 0;
.section .region_0,"aw",@progbits;
region_0:
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f
.word 0x40414243, 0x44454647, 0x48494a4b, 0x4c4d4e4f, 0x50515253, 0x54555657, 0x58595a5b, 0x5c5d5e5f
.word 0x60616263, 0x64656667, 0x68696a6b, 0x6c6d6e6f, 0x70717273, 0x74757677, 0x78797a7b, 0x7c7d7e7f
.word 0x80818283, 0x84858687, 0x88898a8b, 0x8c8d8e8f, 0x90919293, 0x94959697, 0x98999a9b, 0x9c9d9e9f
.word 0xa0a1a2a3, 0xa4a5a6a7, 0xa8a9aaab, 0xacadaeaf, 0xb0b1b2b3, 0xb4b5b6b7, 0xb8b9babb, 0xbcbdbebf
.word 0xc0c1c2c3, 0xc4c5c6c7, 0xc8c9cacb, 0xcccdcecf, 0xd0d1d2d3, 0xd4d5d6d7, 0xd8d9dadb, 0xdcdddedf
.word 0xe0e1e2e3, 0xe4e5e6e7, 0xe8e9eaeb, 0xecedeeef, 0xf0f1f2f3, 0xf4f5f6f7, 0xf8f9fafb, 0xfcfdfeff
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f
.word 0x40414243, 0x44454647, 0x48494a4b, 0x4c4d4e4f, 0x50515253, 0x54555657, 0x58595a5b, 0x5c5d5e5f
.word 0x60616263, 0x64656667, 0x68696a6b, 0x6c6d6e6f, 0x70717273, 0x74757677, 0x78797a7b, 0x7c7d7e7f
.word 0x80818283, 0x84858687, 0x88898a8b, 0x8c8d8e8f, 0x90919293, 0x94959697, 0x98999a9b, 0x9c9d9e9f
.word 0xa0a1a2a3, 0xa4a5a6a7, 0xa8a9aaab, 0xacadaeaf, 0xb0b1b2b3, 0xb4b5b6b7, 0xb8b9babb, 0xbcbdbebf
.word 0xc0c1c2c3, 0xc4c5c6c7, 0xc8c9cacb, 0xcccdcecf, 0xd0d1d2d3, 0xd4d5d6d7, 0xd8d9dadb, 0xdcdddedf
.word 0xe0e1e2e3, 0xe4e5e6e7, 0xe8e9eaeb, 0xecedeeef, 0xf0f1f2f3, 0xf4f5f6f7, 0xf8f9fafb, 0xfcfdfeff
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f
.word 0x40414243, 0x44454647, 0x48494a4b, 0x4c4d4e4f, 0x50515253, 0x54555657, 0x58595a5b, 0x5c5d5e5f
.word 0x60616263, 0x64656667, 0x68696a6b, 0x6c6d6e6f, 0x70717273, 0x74757677, 0x78797a7b, 0x7c7d7e7f
.word 0x80818283, 0x84858687, 0x88898a8b, 0x8c8d8e8f, 0x90919293, 0x94959697, 0x98999a9b, 0x9c9d9e9f
.word 0xa0a1a2a3, 0xa4a5a6a7, 0xa8a9aaab, 0xacadaeaf, 0xb0b1b2b3, 0xb4b5b6b7, 0xb8b9babb, 0xbcbdbebf
.word 0xc0c1c2c3, 0xc4c5c6c7, 0xc8c9cacb, 0xcccdcecf, 0xd0d1d2d3, 0xd4d5d6d7, 0xd8d9dadb, 0xdcdddedf
.word 0xe0e1e2e3, 0xe4e5e6e7, 0xe8e9eaeb, 0xecedeeef, 0xf0f1f2f3, 0xf4f5f6f7, 0xf8f9fafb, 0xfcfdfeff
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f

.section .region_1,"aw",@progbits;
region_1:
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f
.word 0x40414243, 0x44454647, 0x48494a4b, 0x4c4d4e4f, 0x50515253, 0x54555657, 0x58595a5b, 0x5c5d5e5f
.word 0x60616263, 0x64656667, 0x68696a6b, 0x6c6d6e6f, 0x70717273, 0x74757677, 0x78797a7b, 0x7c7d7e7f
.word 0x80818283, 0x84858687, 0x88898a8b, 0x8c8d8e8f, 0x90919293, 0x94959697, 0x98999a9b, 0x9c9d9e9f
.word 0xa0a1a2a3, 0xa4a5a6a7, 0xa8a9aaab, 0xacadaeaf, 0xb0b1b2b3, 0xb4b5b6b7, 0xb8b9babb, 0xbcbdbebf
.word 0xc0c1c2c3, 0xc4c5c6c7, 0xc8c9cacb, 0xcccdcecf, 0xd0d1d2d3, 0xd4d5d6d7, 0xd8d9dadb, 0xdcdddedf
.word 0xe0e1e2e3, 0xe4e5e6e7, 0xe8e9eaeb, 0xecedeeef, 0xf0f1f2f3, 0xf4f5f6f7, 0xf8f9fafb, 0xfcfdfeff
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f
.word 0x20212223, 0x24252627, 0x28292a2b, 0x2c2d2e2f, 0x30313233, 0x34353637, 0x38393a3b, 0x3c3d3e3f
.word 0x40414243, 0x44454647, 0x48494a4b, 0x4c4d4e4f, 0x50515253, 0x54555657, 0x58595a5b, 0x5c5d5e5f
.word 0x60616263, 0x64656667, 0x68696a6b, 0x6c6d6e6f, 0x70717273, 0x74757677, 0x78797a7b, 0x7c7d7e7f
.word 0x80818283, 0x84858687, 0x88898a8b, 0x8c8d8e8f, 0x90919293, 0x94959697, 0x98999a9b, 0x9c9d9e9f
.word 0xa0a1a2a3, 0xa4a5a6a7, 0xa8a9aaab, 0xacadaeaf, 0xb0b1b2b3, 0xb4b5b6b7, 0xb8b9babb, 0xbcbdbebf
.word 0xc0c1c2c3, 0xc4c5c6c7, 0xc8c9cacb, 0xcccdcecf, 0xd0d1d2d3, 0xd4d5d6d7, 0xd8d9dadb, 0xdcdddedf
.word 0xe0e1e2e3, 0xe4e5e6e7, 0xe8e9eaeb, 0xecedeeef, 0xf0f1f2f3, 0xf4f5f6f7, 0xf8f9fafb, 0xfcfdfeff
.word 0x00010203, 0x04050607, 0x08090a0b, 0x0c0d0e0f, 0x10111213, 0x14151617, 0x18191a1b, 0x1c1d1e1f

.section .user_stack,"aw",@progbits;
.align 2
user_stack_start:
.rept 4999
.4byte 0x0
.endr
user_stack_end:
.4byte 0x0
.align 2
kernel_instr_start:
.text
ebreak_handler:   
                  li x31, 0x8ffffffc
                  li x30, 0xd
                  slli x30, x30, 8
                  addi x30, x30, 0x0
                  sw x30, 0(x31)
                  li x31, 0x8ffffffc
                  li x30, 0x342
                  slli x30, x30, 8
                  addi x30, x30, 0x3
                  sw x30, 0(x31)
                  csrr x30, 0x342
                  sw x30, 0(x31)
                  csrr  x30, 0x341
                  addi  x30, x30, 4
                  csrw  0x341, x30
                  add x16, x7, zero
                  lw  x1, 4(x16)
                  lw  x2, 8(x16)
                  lw  x3, 12(x16)
                  lw  x4, 16(x16)
                  lw  x5, 20(x16)
                  lw  x6, 24(x16)
                  lw  x7, 28(x16)
                  lw  x8, 32(x16)
                  lw  x9, 36(x16)
                  lw  x10, 40(x16)
                  lw  x11, 44(x16)
                  lw  x12, 48(x16)
                  lw  x13, 52(x16)
                  lw  x14, 56(x16)
                  lw  x15, 60(x16)
                  lw  x16, 64(x16)
                  lw  x17, 68(x16)
                  lw  x18, 72(x16)
                  lw  x19, 76(x16)
                  lw  x20, 80(x16)
                  lw  x21, 84(x16)
                  lw  x22, 88(x16)
                  lw  x23, 92(x16)
                  lw  x24, 96(x16)
                  lw  x25, 100(x16)
                  lw  x26, 104(x16)
                  lw  x27, 108(x16)
                  lw  x28, 112(x16)
                  lw  x29, 116(x16)
                  lw  x30, 120(x16)
                  lw  x31, 124(x16)
                  addi x16, x16, 128
                  add x7, x16, zero
                  lw  x16, (x7)
                  addi x7, x7, 4
                  mret

illegal_instr_handler:
                  li x31, 0x8ffffffc
                  li x30, 0xa
                  slli x30, x30, 8
                  addi x30, x30, 0x0
                  sw x30, 0(x31)
                  li x31, 0x8ffffffc
                  li x30, 0x342
                  slli x30, x30, 8
                  addi x30, x30, 0x3
                  sw x30, 0(x31)
                  csrr x30, 0x342
                  sw x30, 0(x31)
                  csrr  x30, 0x341
                  addi  x30, x30, 4
                  csrw  0x341, x30
                  add x16, x7, zero
                  lw  x1, 4(x16)
                  lw  x2, 8(x16)
                  lw  x3, 12(x16)
                  lw  x4, 16(x16)
                  lw  x5, 20(x16)
                  lw  x6, 24(x16)
                  lw  x7, 28(x16)
                  lw  x8, 32(x16)
                  lw  x9, 36(x16)
                  lw  x10, 40(x16)
                  lw  x11, 44(x16)
                  lw  x12, 48(x16)
                  lw  x13, 52(x16)
                  lw  x14, 56(x16)
                  lw  x15, 60(x16)
                  lw  x16, 64(x16)
                  lw  x17, 68(x16)
                  lw  x18, 72(x16)
                  lw  x19, 76(x16)
                  lw  x20, 80(x16)
                  lw  x21, 84(x16)
                  lw  x22, 88(x16)
                  lw  x23, 92(x16)
                  lw  x24, 96(x16)
                  lw  x25, 100(x16)
                  lw  x26, 104(x16)
                  lw  x27, 108(x16)
                  lw  x28, 112(x16)
                  lw  x29, 116(x16)
                  lw  x30, 120(x16)
                  lw  x31, 124(x16)
                  addi x16, x16, 128
                  add x7, x16, zero
                  lw  x16, (x7)
                  addi x7, x7, 4
                  mret

pt_fault_handler: 
                  li x31, 0x8ffffffc
                  li x30, 0x8
                  slli x30, x30, 8
                  addi x30, x30, 0x0
                  sw x30, 0(x31)
                  nop

.align 2
mmode_intr_handler:
                  csrr  x30, 0x300 # MSTATUS;
                  csrr  x30, 0x304 # MIE;
                  csrr  x30, 0x344 # MIP;
                  csrrc x30, 0x344, x30 # MIP;
                  li x31, 0x8ffffffc
                  li x30, 0x7       # IRQ_Finished
                  slli x30, x30, 8
                  addi x30, x30, 0x0
                  sw x30, 0(x31)
                  li x30, 0x90001000      # Break the Loop in main       
                  sw x0, 0x0(x30)
                  add x16, x7, zero
                  lw  x1, 4(x16)
                  lw  x2, 8(x16)
                  lw  x3, 12(x16)
                  lw  x4, 16(x16)
                  lw  x5, 20(x16)
                  lw  x6, 24(x16)
                  lw  x7, 28(x16)
                  lw  x8, 32(x16)
                  lw  x9, 36(x16)
                  lw  x10, 40(x16)
                  lw  x11, 44(x16)
                  lw  x12, 48(x16)
                  lw  x13, 52(x16)
                  lw  x14, 56(x16)
                  lw  x15, 60(x16)
                  lw  x16, 64(x16)
                  lw  x17, 68(x16)
                  lw  x18, 72(x16)
                  lw  x19, 76(x16)
                  lw  x20, 80(x16)
                  lw  x21, 84(x16)
                  lw  x22, 88(x16)
                  lw  x23, 92(x16)
                  lw  x24, 96(x16)
                  lw  x25, 100(x16)
                  lw  x26, 104(x16)
                  lw  x27, 108(x16)
                  lw  x28, 112(x16)
                  lw  x29, 116(x16)
                  lw  x30, 120(x16)
                  lw  x31, 124(x16)
                  addi x16, x16, 128
                  add x7, x16, zero
                  lw  x16, (x7)
                  addi x7, x7, 4
                  mret;

kernel_instr_end: nop
.section .kernel_stack,"aw",@progbits;
.align 2
kernel_stack_start:
.rept 3999
.4byte 0x0
.endr
kernel_stack_end:
.4byte 0x0
