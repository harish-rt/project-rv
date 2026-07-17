module lsu_axi_bridge(data_req_o, data_addr_o, data_we_o, data_be_o, data_wdata_o, data_gnt_i, data_valid_i,
											data_err_i, data_rdata_i, clk,
											awvalid, awready, awaddr,
											wvalid, wdata, wstrb, wready,
											bvalid, bresp, bready,
											arvalid, araddr, arready,
											rvalid, rdata, rresp, rready, rst, data_wdata_intg_o, data_rdata_intg_i);
                      
    parameter EMPTY = 2'b11, WRITE = 2'b01, READ = 2'b00;
    parameter WIDTH = 4, DEPTH = 32;
											
		input [31:0]	data_addr_o, data_wdata_o, rdata;
		input [6:0]		data_wdata_intg_o;
		input [3:0]		data_be_o;
		input [1:0]		bresp, rresp;
		input         clk, rst, data_req_o, data_we_o, awready, wready, bvalid, arready, rvalid;
		
		output logic [31:0]	data_rdata_i, awaddr, wdata, araddr;
		output logic [6:0]  data_rdata_intg_i;
		output logic [3:0]	wstrb;
		output logic        data_gnt_i, data_valid_i, data_err_i, awvalid, wvalid, bready, arvalid, rready;
		
		logic [38:0] enc_data_o;
		logic [31:0] resp_reg, dec_data_o;
		logic	[6:0]	 dec_syndrome_o;
		logic	[1:0]	 dec_err_o;
    logic        aw_hs, resp_full;
		enum bit [1:0]{IDLE, WR_WAIT, RD_WAIT, GNT} present_state,next_state;
    enum bit [1:0]{INIT,WR_RESP,RD_RESP}   pre_state, nxt_state;
    
    logic we, rd, empty, full;
    logic [5:0] wr_ptr, rd_ptr;
    logic [WIDTH-1:0] data_in, data_out;
    
    logic  [WIDTH-1:0] resp_mem [DEPTH-1:0];
	 
	 	int i;

		prim_secded_inv_39_32_dec dec({data_wdata_intg_o,data_wdata_o},dec_data_o,dec_syndrome_o, dec_err_o);
		prim_secded_inv_39_32_enc enc(rdata,enc_data_o);
    
    //resp_fifo FIFO (clk,rst,we,rd,data_in,data_out,empty,full);
    
    assign data_out = resp_mem[rd_ptr[4:0]];
    assign full     = (wr_ptr[5] == !rd_ptr[5] && wr_ptr[4:0] == rd_ptr[4:0]) ? 1'b1 : 1'b0;
    assign empty    = (wr_ptr == rd_ptr) ? 1'b1 : 1'b0;
    
    always@(posedge clk) begin
      if(rst == 1'b1) begin
          for(i = 0; i<DEPTH; i++) begin
            resp_mem[i] <= EMPTY;
			    end
          wr_ptr  <= 6'd0;
          rd_ptr  <= 6'd0;
      end
      else begin
        if(we && !full) begin
          resp_mem[wr_ptr[4:0]] <= data_in;
          wr_ptr                <= wr_ptr + 1'b1;
        end
        if(rd) begin
          resp_mem[rd_ptr[4:0]] <= EMPTY;
          if(!empty) begin
            rd_ptr    <= rd_ptr + 1'b1;
          end
        end
        /*if(rd && !empty) begin
          rd_ptr    <= rd_ptr + 1'b1;
        end*/
      end
    end
    
    always @(posedge clk)
      begin
        if(rst == 1'b1) begin
          present_state <= IDLE;
          //pre_state		<= INIT;
		    end
        else begin
          present_state <= next_state;
          //pre_state		<= nxt_state;
		    end
      end
		
    // FSM --------- GRANT GENERATION
		always @(*)
			begin
				case(present_state)
					IDLE	: begin
                      we        = 1'b0;
                      aw_hs     = 1'b0;
                      data_gnt_i= 1'b0;
                      if(!full) begin
                        resp_full = 1'b0;
                        if(data_we_o == 1'b1)	begin     // WRITE
                          awvalid = data_req_o;
                          wvalid	= data_req_o;
                          arvalid = 1'b0;
                          araddr  = 32'd0;
                          awaddr  = data_addr_o;
                          wdata	  = dec_data_o;
                          wstrb	  = data_be_o;
                          if(data_req_o && awready && wready)	begin
                            next_state = GNT;
                          end
                          else if(awvalid && awready) begin
                            aw_hs = 1'b1;
                            next_state = WR_WAIT;
                          end
                          else if(data_req_o)
                            next_state = WR_WAIT;
                          else
                            next_state = IDLE;
                        end
                        else begin                      // READ
                          arvalid = data_req_o;
                          araddr	= data_addr_o;
                          awvalid = 1'b0;
                          wvalid	= 1'b0;
                          awaddr  = 32'd0;
                          wdata	  = 32'd0;
                          wstrb	  = 4'd0;
                          if(arready && data_req_o)	begin
                            next_state = GNT;
                          end
                          else begin
                            next_state = IDLE;
                          end
                        end
                      end
                      else begin
                        resp_full 	= 1'b1;
												next_state 	= IDLE;
                      end
									end
					
					WR_WAIT:begin
                    if(aw_hs && wready && wvalid) begin
                      awvalid = 1'b0;
                      next_state = GNT;
                    end
                    else if(aw_hs) begin
                      awvalid = 1'b0;
                      next_state = WR_WAIT;
                    end
                    else begin
                      awvalid = awvalid;
                      aw_hs   = awvalid & awready;
                      next_state = WR_WAIT;
                    end
                  end
          
          GNT   : begin
                    awvalid = 1'b0;
                    wvalid = 1'b0;
                    arvalid = 1'b0;
                    aw_hs  = 1'b0;
                    awaddr = 32'd0;
                    araddr	= 32'd0;
										wdata	 = 32'd0;
										wstrb	 = 4'd0;
                    data_gnt_i = 1'b1;
                    we = 1'b1;
                    data_in[1:0] = data_we_o ? 2'b01 : 2'b00;
										data_in[3:2] = dec_err_o;
                    next_state = IDLE;
                  end
          
          default : next_state = IDLE;
				endcase
			end

  /*always @(*) begin
    case(pre_state)
      INIT  : begin
                if(data_out[1:0] == WRITE && bvalid) begin
                  bready        = 1'b1;
                  rready        = 1'b0;
                  data_valid_i  = 1'b1;
				          data_rdata_intg_i = 'h2a;
				          data_rdata_i  = 32'hffff_ffff;
                  data_err_i    = (bresp == 2'b00) && (data_out[3:2] == 2'b00) ? 1'b0 : 1'b1;
                  rd            = 1'b1;
                  nxt_state     = INIT;
                end
                else if(data_out[1:0] == READ && rvalid) begin
                  rready        = 1'b1;
                  bready        = 1'b0;
                  rd            = 1'b1;
                  data_valid_i  = 1'b1;
                  data_rdata_i  = enc_data_o[31:0];
				          data_rdata_intg_i = enc_data_o[38:32];
                  data_err_i    = (rresp == 2'b00) ? 1'b0 : 1'b1;
                  nxt_state     = INIT;
                end
                else begin
                  bready        = 1'b0;
                  rready        = 1'b0;
                  data_valid_i  = 1'b0;
                  data_err_i    = 1'b0;
                  rd            = 1'b0;
				          data_rdata_intg_i  = 7'bx;
				          data_rdata_i 	= 32'hxx;
                  nxt_state     = INIT;
                end
              end
      default : nxt_state = INIT;
    endcase
  end*/

  always @(posedge clk)
      begin
        if(rst == 1'b1) begin
          //present_state <= IDLE;
          pre_state		<= INIT;
		    end
        else begin
          //present_state <= next_state;
          pre_state		<= nxt_state;
		    end
      end

   always @(*)
			begin
				case(pre_state)
					INIT: begin
                if(data_out[1:0] == WRITE && bvalid) begin
                  nxt_state     = WR_RESP;
                  bready        = 1'b0;
                  rready        = 1'b0;
                  data_valid_i  = 1'b0;
                  data_err_i    = 1'b0;
                  rd            = 1'b0;
				          data_rdata_intg_i  = 7'bx;
				          data_rdata_i 	= 32'hxx;
                end
                else if(data_out[1:0] == READ && rvalid) begin
                  nxt_state     = RD_RESP;
                  bready        = 1'b0;
                  rready        = 1'b0;
                  data_valid_i  = 1'b0;
                  data_err_i    = 1'b0;
                  rd            = 1'b0;
				          data_rdata_intg_i  = 7'bx;
				          data_rdata_i 	= 32'hxx;
                end
                else begin
                  bready        = 1'b0;
                  rready        = 1'b0;
                  data_valid_i  = 1'b0;
                  data_err_i    = 1'b0;
                  rd            = 1'b0;
				          data_rdata_intg_i  = 7'bx;
				          data_rdata_i 	= 32'hxx;
                  nxt_state     = INIT;
                end
              end

         WR_RESP: begin
                    bready        = 1'b1;
                    rready        = 1'b0;
                    data_valid_i  = 1'b1;
				            data_rdata_intg_i = 'h2a;
				            data_rdata_i  = 32'hffff_ffff;
                    data_err_i    = (bresp == 2'b00) && (data_out[3:2] == 2'b00) ? 1'b0 : 1'b1;
                    rd            = 1'b1;
                    nxt_state     = INIT;
                  end

         RD_RESP: begin
                    rready        = 1'b1;
                    bready        = 1'b0;
                    rd            = 1'b1;
                    data_valid_i  = 1'b1;
                    data_rdata_i  = enc_data_o[31:0];
				            data_rdata_intg_i = enc_data_o[38:32];
                    data_err_i    = (rresp == 2'b00) ? 1'b0 : 1'b1;
                    nxt_state     = INIT;
                  end

      default : nxt_state = INIT;
   endcase
 end


endmodule

