module ibex_obi2axi4lite
#(
//common for both intf
   parameter int ADDR_WIDTH 	= 32,
   parameter int DATA_WIDTH 	= 32,

//obi param
   parameter int OBI_INTG_WIDTH 	= 7)
(
 	ibex_mem_intf 	s_mem_intf,
 	axi4_lite_intf 	m_axi_intf,

 input  wire [13:0] 	time_out_i,
 output reg 		irq_o
);

  reg 			    grant, WVALID, AWVALID, RREADY, BREADY, ARVALID;
  reg [DATA_WIDTH-1:0] 	    WDATA, RDATA;
  reg [ADDR_WIDTH-1:0] 	    ARADDR, AWADDR;
  reg [OBI_INTG_WIDTH-1:0]  wintg;
  reg [1:0] 		    RRESP, BRESP;
  reg [(DATA_WIDTH>>3)-1:0] WSTRB;

  wire [1:0] 		    decoded_error;
  wire [DATA_WIDTH-1:0]     encoded_rdata, wdata;
  wire [OBI_INTG_WIDTH-1:0] rdata_intg, syndrome_wr;


  reg [2:0] grant_wr_trans;
  reg [1:0] grant_rd_trans;
  reg	    mem_transaction_on;
//  reg [1:0] mem_transaction_sync;

  reg [14:0] timeout_counter;

//grant
always @(posedge s_mem_intf.clk) 
  if( s_mem_intf.reset == 1) begin
	grant 		   <= 0;
	mem_transaction_on <= 0;
  end else begin
	if (s_mem_intf.request && s_mem_intf.grant && mem_transaction_on==0) begin
		grant 		   <= 0;
		mem_transaction_on <= 1;
	end else if(s_mem_intf.request && mem_transaction_on==0) begin
		grant 		   <= 1;
		mem_transaction_on <= 0;
	end else if(mem_transaction_on==0) begin
		grant 		   <= 1;
		mem_transaction_on <= 0;
	end else if(mem_transaction_on == 1 &&((grant_wr_trans[1:0]==2'b11 | grant_rd_trans[0]==1))) begin
		grant 		   <= 1;
		mem_transaction_on <= 0;
	end else if(mem_transaction_on == 1) begin
		grant		   <= 0;
		mem_transaction_on <= 1;
	end else begin
		grant 		   <= grant;
		mem_transaction_on <= mem_transaction_on;
	end
  end

//axi_Axvalid
always @(posedge m_axi_intf.ACLK) 
  if( m_axi_intf.ARESETn == 0) begin
	ARVALID <= 0;
	ARADDR  <= 0;
	AWVALID <= 0;
	AWADDR  <= 0;
	WVALID  <= 0;
	WDATA   <= 0;
	WSTRB   <= 0;
	wintg   <= 0;
	grant_rd_trans[0]<=0;
	grant_wr_trans[0]<=0;
	grant_wr_trans[1]<=0;
  end else begin
 	if (m_axi_intf.AWVALID && m_axi_intf.AWREADY && grant_wr_trans[0]==0) begin
		AWVALID <= 0;
		AWADDR  <= 0;
		AWADDR  <= AWADDR;
		grant_wr_trans[0]<=1;
	end else if(grant_wr_trans[1:0]==2'b11)begin
		AWVALID <= 0;
		AWADDR  <= AWADDR;
		grant_wr_trans[0]<=0;
	end else if(grant_wr_trans[0]==0 && s_mem_intf.we==1 && mem_transaction_on==0) begin
		AWVALID <= s_mem_intf.request;
		AWADDR  <= s_mem_intf.addr;
		grant_wr_trans[0] <= grant_wr_trans[0];
	end else begin
		AWVALID <= AWVALID;
		AWADDR  <= AWADDR;
		grant_wr_trans[0] <= grant_wr_trans[0];
	end

	if (m_axi_intf.WVALID && m_axi_intf.WREADY && grant_wr_trans[1]==0) begin	//wdata
		WVALID <= 0;
		WDATA  <= WDATA;
		WSTRB  <= WSTRB;
		grant_wr_trans[1]<=1;
	end else if(grant_wr_trans[1:0]==2'b11)begin
		WVALID <= 0;
		WDATA  <= WDATA;
		WSTRB  <= WSTRB;
		grant_wr_trans[1]<=0;
	end else if(grant_wr_trans[1]==0 && s_mem_intf.we==1 && mem_transaction_on==0)begin
		WVALID <= s_mem_intf.request;
		WDATA  <= s_mem_intf.wdata;
		WSTRB  <= s_mem_intf.be;
		wintg  <= s_mem_intf.wintg;
		grant_wr_trans[1] <= grant_wr_trans[1];
	end else if(grant_wr_trans[0]==1 && grant_wr_trans[1]==0 && mem_transaction_on==1)begin
		WVALID <= 1;
		WDATA  <= WDATA;
		WSTRB  <= WSTRB;
		grant_wr_trans[1]<=grant_wr_trans[1];
	end else begin 
		WVALID <= WVALID;
		WDATA  <= WDATA;
		WSTRB  <= WSTRB;
		grant_wr_trans[1]<=grant_wr_trans[1];
	end

	if (m_axi_intf.ARVALID && m_axi_intf.ARREADY && grant_rd_trans[0]==0) begin
		ARVALID <= 0;
		ARADDR  <= ARADDR;
		grant_rd_trans[0]<=1;
	end else if(grant_rd_trans[0]==1'b1)begin
		ARVALID <= 0;
		ARADDR  <= ARADDR;
		grant_rd_trans[0] <= 0;
	end else if(grant_rd_trans[0]==0 && s_mem_intf.we==0 && mem_transaction_on==0) begin
		ARVALID <= s_mem_intf.request;
		ARADDR  <= s_mem_intf.addr;
		grant_rd_trans[0] <= grant_rd_trans[0];
	end else begin 
		ARVALID <= ARVALID;
		ARADDR  <= ARADDR;
		grant_rd_trans[0] <= grant_rd_trans[0];
	end
  end
//axi resp collect 
always @(posedge m_axi_intf.ACLK) 
  if( m_axi_intf.ARESETn == 0) begin
	BREADY <= 0;
	RDATA  <= 0;
	RREADY <= 0;
	RRESP  <= 0;
	grant_rd_trans[1]<=0;
	grant_wr_trans[2]<=0;
  end else begin

	if (m_axi_intf.BVALID && m_axi_intf.BREADY && grant_wr_trans[2]==0) begin	//bresp
		BREADY<=0;
		BRESP<=m_axi_intf.BRESP;
		grant_wr_trans[2]<=1;
	end else if(grant_wr_trans[2]==1'b1)begin
		BREADY<=0;
		BRESP<=BRESP;
		grant_wr_trans[2]<=0;
	end else if(grant_wr_trans[2]==0)begin
		BREADY<=1;
		BRESP<=BRESP;
		grant_wr_trans[2]<=grant_wr_trans[2];
	end else begin 
		BREADY<=BREADY;
		BRESP<=BRESP;
		grant_wr_trans[2]<=grant_wr_trans[2];
	end
			
	if (m_axi_intf.RVALID && m_axi_intf.RREADY && grant_rd_trans[1]==0) begin	//rdata,rresp
		RDATA  <= m_axi_intf.RDATA;
		RRESP  <= m_axi_intf.RRESP;
		RREADY <= 0;
		grant_rd_trans[1]<=1;
	end else if(grant_rd_trans[1]==1'b1 )begin
		RDATA  <= RDATA;
		RRESP  <= RRESP;
		RREADY <= 0;
		grant_rd_trans[1]<=0;
	end else begin 
		RDATA <= RDATA;
		RRESP <= RRESP;
		if(grant_rd_trans[1]==0) RREADY <= 1;
		else			 		       				  RREADY <= RREADY;
		grant_rd_trans[1] <= grant_rd_trans[1];
	end
  end

assign m_axi_intf.ACLK 		= s_mem_intf.clk;
assign m_axi_intf.ARESETn 	= ~s_mem_intf.reset;

assign m_axi_intf.AWPROT	= '0;

assign m_axi_intf.WDATA		= wdata;
assign m_axi_intf.WSTRB		= WSTRB;

assign m_axi_intf.BREADY	= BREADY;

assign m_axi_intf.ARPROT	= '0;

assign m_axi_intf.RREADY	= RREADY;

assign m_axi_intf.AWADDR	= AWADDR;
assign m_axi_intf.ARADDR	= ARADDR;

assign m_axi_intf.AWVALID	= AWVALID;
assign m_axi_intf.ARVALID	= ARVALID;

assign m_axi_intf.WVALID	= WVALID;

assign s_mem_intf.grant 	= grant;

assign s_mem_intf.rvalid 	= grant_rd_trans[1] == 1'b1 ? grant_rd_trans[1] == 1'b1 : grant_wr_trans[2] == 1'b1;
assign s_mem_intf.rintg		= grant_rd_trans[1] == 1'b1 ? rdata_intg : 'h2A+syndrome_wr;
assign s_mem_intf.rdata		= grant_rd_trans[1] == 1'b1 ? encoded_rdata : '1;
assign s_mem_intf.error		= grant_rd_trans[1] == 1'b1 ? |RRESP : grant_wr_trans[2]==1'b1 ? ((|BRESP) || (|decoded_error)) : 0;

generate 
  if(DATA_WIDTH == 32 && OBI_INTG_WIDTH == 7) begin
	prim_secded_inv_39_32_dec w_dec_unit(.data_i({wintg,WDATA}),
                                    .data_o(wdata),
                                    .syndrome_o(syndrome_wr),
                                    .err_o(decoded_error));
	prim_secded_inv_39_32_enc r_enc_unit(.data_i(RDATA),
				     .data_o({rdata_intg,encoded_rdata}));
  end
endgenerate

//interrupt when timeout happens
always @(posedge s_mem_intf.clk) 
  if( s_mem_intf.reset == 1) begin
	irq_o		<= 0;
	timeout_counter <= 0;
  end else begin
	if(mem_transaction_on) begin
		if(irq_o==0) timeout_counter <= timeout_counter+1;
		else 	     timeout_counter <= timeout_counter	 ;

		if(timeout_counter>=time_out_i) irq_o <= 1	;
		else 				irq_o <= irq_o	;
	end else begin
		timeout_counter <= 0;
 	end
  end
/*
function bit [2:0] axsize_gen ();
  int bytes_per_lane = DATA_WIDTH >>3;
	if     (bytes_per_lane <=   4) return bytes_per_lane>>1;
	else if(bytes_per_lane ==   8) return 3'b011;
	else if(bytes_per_lane ==  16) return 3'b100;
	else if(bytes_per_lane ==  32) return 3'b101;
	else if(bytes_per_lane ==  64) return 3'b110;
	else if(bytes_per_lane == 128) return 3'b111;
	else return 'bx;
endfunction
*/
endmodule

