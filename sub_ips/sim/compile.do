vlib work
vlib lib
vlib lib/axi4_lite_mem
vlib lib/core_perif
vlib lib/lsu_bridge
vlib lib/ibex2axi_bridge
vlib lib/spi_mem
vlib lib/core_wrapper

vmap axi4_lite_mem lib/axi4_lite_mem
vmap core_perif lib/core_perif
vmap ibex2axi_bridge lib/ibex2axi_bridge
vmap spi_mem lib/spi_mem
vmap core_wrapper lib/core_wrapper

vlog -work ibex2axi_bridge "../ibex_mem2axi_bridge/rtl/axi_intf.sv" \
"../ibex_mem2axi_bridge/rtl/axi_lite_intf.sv" \
"../ibex_mem2axi_bridge/rtl/lsu_axi_bridge.sv" \
"../ibex_mem2axi_bridge/rtl/ibex_obi2axi4lite.sv"

vlog -work axi4_lite_mem "../axi4_lite_memory_unit/rtl/axi4_lite_memory_unit.sv"

vlog -work core_perif -v2k5 "../core_perif/rtl/src_v/uart_lite_defs.v" \
"../core_perif/rtl/src_v/uart_lite.v" \
"../core_perif/rtl/src_v/timer_defs.v" \
"../core_perif/rtl/src_v/timer.v" \
"../core_perif/rtl/src_v/spi_lite_defs.v" \
"../core_perif/rtl/src_v/spi_lite.v" \
"../core_perif/rtl/src_v/gpio_defs.v" \
"../core_perif/rtl/src_v/gpio.v" \
"../core_perif/rtl/src_v/irq_ctrl_defs.v" \
"../core_perif/rtl/src_v/irq_ctrl.v" \
"../core_perif/rtl/src_v/axi4lite_dist.v" \
"../core_perif/rtl/src_v/core_soc.v"

vlog -work spi_mem -v2k5 "+incdir+../spi_mem/" \
"../spi_mem/ram.v" \
"../spi_mem/spi_logic.v" \
"../spi_mem/rtl.v"

