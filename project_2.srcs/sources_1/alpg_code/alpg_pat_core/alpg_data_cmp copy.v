`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-07-09
// Module Name           : alpg_data_cmp
// Project Name          : 
// Target Devices        : 
// Tool Versions         : Vivado 2020.2
// Description           : 
// 
// Dependencies          : 
// 
// Revision              :
//                        Revision v0.01 - File Created
// Additional Comments   :
// 
//////////////////////////////////////////////////////////////////////////////////
module alpg_data_cmp
#(
    parameter BYTE_DW    = 8 ,
    parameter MOD_DW     = 2 , 
    parameter MSKTB_DW   = 8 ,
    parameter CMD_DW     = 4 ,
    parameter FBC_SUM_DW = 17,
    parameter MSTA_DW    = 23,
    parameter PSTA_DW    = 22,
    parameter DDR_DW     = 8
)
(
    input                                clk                           ,            //@200M
    input                                rst                           , 
    input                                alpg_start                    ,
    //CFG
    input      [MOD_DW-1:0]              cfg_alpg_run_mod              ,   //0:DUM;1:FBC;2:AFM
    input      [MSKTB_DW-1:0]            cfg_alpg_msktb                ,
    input                                cfg_alpg_me                   ,
    //TIMING
    input                                strb_pluse                    ,
    input                                base_rate_clk                 ,
    //PAT FUNC
    input                                pat_data_parse_vld            ,   
    input      [BYTE_DW-1:0]             d_reg                         ,
    input      [CMD_DW-1:0]              pattern_cmd                   ,
    input                                bit_reg                       ,
    input                                pattern_me                    ,
    input      [MSKTB_DW-1:0]            pattern_msktb                 ,
    //DDR DATA
    input      [DDR_DW-1:0]              dum_data                      ,
    //DUT din
    input                                dut_din                       ,
    //for ddr task
    output reg [FBC_SUM_DW-1:0]          fbc_cnt_lock      = 'd0       ,
    output reg                           fbc_cnt_lock_vld  = 'd0       ,
    output reg [BYTE_DW-1:0]             fsr_out_lock      = 'd0       ,
    output reg                           fsr_out_lock_vld  = 'd0       ,
    //pat task
    output reg                           match_done        = 'd0       ,
    //CMP DATA
    output reg                           cmp_rslt_md       = 'd1       ,
    output reg                           mflg_out          = 'd1       ,
    output reg [FBC_SUM_DW-1:0]          fbc_cnt           = 'd0       ,
    output reg [BYTE_DW-1:0]             fsr_out           = 'd0    
);

localparam ST_DW = 4;

localparam IDLE       = 0;
localparam MATCH      = 1;
localparam R          = 2;
localparam MR         = 3;
localparam MR_R       = 4;
localparam MS_R       = 5;
localparam MATCH_WAIT = 6;
localparam CMP_END    = 7;

reg [ST_DW-1:0] crt_st = IDLE;
reg [ST_DW-1:0] nxt_st = IDLE;

reg   cmp_done           = 'd0;
wire  strb_pluse_r            ;

always @(posedge clk) 
begin
  if(rst)
  begin
    crt_st <= IDLE;
  end
  else
  begin
    crt_st <= nxt_st;
  end
end

always @(*) 
begin
  case (crt_st)
    IDLE:
    begin
      if(pattern_cmd == 'd3)
      begin
        nxt_st = MATCH;
      end
      else if(pattern_cmd == 'd2)
      begin
        nxt_st = R;
      end
      else if(pattern_cmd == 'd4)
      begin
        nxt_st = MR;
      end
      else if(pattern_cmd == 'd6)
      begin
        nxt_st = MR_R;
      end
      else if(pattern_cmd == 'd7)
      begin
        nxt_st = MS_R;
      end
      else  
      begin
        nxt_st = IDLE;
      end
    end   
    MATCH:
    begin
      if(cmp_done)
      begin
        nxt_st = MATCH_WAIT;
      end
      else 
      begin
        nxt_st = MATCH;
      end
    end 
    R:
    begin
      if(cmp_done)
      begin
        nxt_st = CMP_END;
      end
      else
      begin
        nxt_st = R;
      end
    end      
    MR:
    begin
      if(cmp_done)
      begin
        nxt_st = CMP_END;
      end
      else
      begin
        nxt_st = MR;
      end
    end     
    MR_R:
    begin
      if(cmp_done)
      begin
        nxt_st = CMP_END;
      end
      else
      begin
        nxt_st = MR_R;
      end
    end   
    MS_R:
    begin
      if(cmp_done)
      begin
        nxt_st = CMP_END;
      end
      else
      begin
        nxt_st = MS_R;
      end
    end   
    MATCH_WAIT:
    begin
      //if(pattern_cmd_lock != 'd3)
      if(pat_data_parse_vld)
      begin
        nxt_st = CMP_END;
      end
      else
      begin
        nxt_st = MATCH_WAIT;
      end
    end 
    CMP_END 
    default:
    begin
      nxt_st = IDLE;
    end 
  endcase
end

always @(posedge clk) 
begin
  if(bit_reg)
  begin
    cmp_done <= (shift_bit_cnt == 'd8);
  end
  else 
  begin
    cmp_done <= strb_pluse_r && ((crt_st > IDLE) && (crt_st < MATCH_WAIT));
  end
end





























reg   base_rate_clk_d1      = 'd0;
wire  base_rate_clk_r            ;
reg   strb_pluse_d1         = 'd0;
wire  strb_pluse_r               ;
wire  strb_pluse_f               ;
reg   pat_data_parse_vld_d1 = 'd0;
reg   pat_data_parse_vld_d2 = 'd0;
reg   pat_data_parse_vld_d3 = 'd0;
reg   pat_data_parse_vld_d4 = 'd0;

always @(posedge clk) 
begin
  pat_data_parse_vld_d1 <= pat_data_parse_vld;
  pat_data_parse_vld_d2 <= pat_data_parse_vld_d1;   
  pat_data_parse_vld_d3 <= pat_data_parse_vld_d2;   
  pat_data_parse_vld_d4 <= pat_data_parse_vld_d3;
end

always @(posedge clk) 
begin
  base_rate_clk_d1   <= base_rate_clk      ;
  strb_pluse_d1      <= strb_pluse         ;
end

assign base_rate_clk_r = base_rate_clk && (!base_rate_clk_d1);
assign strb_pluse_r    = strb_pluse && (!strb_pluse_d1)      ;
assign strb_pluse_f    = (!strb_pluse) && strb_pluse_d1      ;

//cmd lock
reg [CMD_DW-1:0] pattern_cmd_lock = 'd0;

always @(posedge clk) 
begin
  if(base_rate_clk_r)
  begin
    pattern_cmd_lock <= pattern_cmd;
  end
  else
  begin
    pattern_cmd_lock <= pattern_cmd_lock;
  end
end

//==========================================================================
//------------------------expected data select
//==========================================================================
wire [BYTE_DW-1:0] exp_data ;

assign exp_data = (pattern_cmd == 'd7) ? dum_data : d_reg;

//==========================================================================
//-------pattern msktb(match)/expected_data shift for serial compare--------
//==========================================================================
//cmp flag gen
(*mark_debug="true"*)(*keep="true"*)reg other_cmp_shift_flag = 'd0;
(*mark_debug="true"*)(*keep="true"*)reg match_shift_flag     = 'd0;
(*mark_debug="true"*)(*keep="true"*)reg pattern_other_cmp_flag = 'd0;
(*mark_debug="true"*)(*keep="true"*)reg [3:0]          shift_bit_cnt      = 'd0;你                                                                      

always @(posedge strb_pluse) 
begin
  pattern_other_cmp_flag <= (pattern_cmd_lock == 'd2) || (pattern_cmd_lock == 'd4) || (pattern_cmd_lock == 'd6) || (pattern_cmd_lock == 'd7);    
end

always @(posedge clk) 
begin
  if(cmp_done && strb_pluse_f)
  begin
    other_cmp_shift_flag <= 'd0;
  end
  else if(strb_pluse_f)
  begin
    other_cmp_shift_flag <= (pattern_cmd_lock == 'd2) || (pattern_cmd_lock == 'd4) || (pattern_cmd_lock == 'd6) || (pattern_cmd_lock == 'd7);    
  end
  else
  begin
    other_cmp_shift_flag <= other_cmp_shift_flag;
  end
end

always @(posedge clk) 
begin
  if(shift_bit_cnt > 'd7)
  begin
    match_shift_flag <= 'd0;
  end
  else if(pattern_cmd_lock == 'd3)
  begin 
    match_shift_flag <= 'd1;
  end
  else
  begin
    match_shift_flag <= match_shift_flag;
  end
end

//for match msktb shift
(*mark_debug="true"*)(*keep="true"*)reg [MSKTB_DW-1:0] pat_msktb_shift    = 'd0;

always @(posedge clk) 
begin
  if(shift_bit_cnt == 'd0)
  begin
    pat_msktb_shift <= pattern_msktb;
  end
  else if(match_shift_flag && strb_pluse_f && (shift_bit_cnt < 'd8))  
  begin
    pat_msktb_shift <= {1'b1,pat_msktb_shift[MSKTB_DW-1:1]};
  end
  else
  begin
    pat_msktb_shift <= pat_msktb_shift;
  end  
end

//shift bit cnt gen
always @(posedge clk) 
begin
  if((pattern_cmd_lock == 'd3) && pat_data_parse_vld_d1)                            //match need wait 3us
  begin
    shift_bit_cnt <= 'd0;    
  end
  else if(pattern_other_cmp_flag && (cmp_done) && strb_pluse_r)
  begin
    shift_bit_cnt <= 'd0;
  end
  else if((other_cmp_shift_flag || match_shift_flag) && (shift_bit_cnt < 'd8) && strb_pluse_r)
  begin
    shift_bit_cnt <= shift_bit_cnt + 'd1;
  end
  else 
  begin
    shift_bit_cnt <= shift_bit_cnt;
  end
end

//exp data shift for cmp
reg [BYTE_DW-1:0] exp_data_shift        = 'd0;

always @(posedge clk) 
begin
  if((other_cmp_shift_flag || match_shift_flag))
  begin
    if(shift_bit_cnt == 'd0)     
    begin
      exp_data_shift <= exp_data;  
    end
    else if(strb_pluse_f && (shift_bit_cnt < 'd8))  
    begin
      exp_data_shift <= {1'b0,exp_data_shift[BYTE_DW-1:1]};
    end
    else
    begin
      exp_data_shift <= exp_data_shift;
    end
  end
  else
  begin
    exp_data_shift <= exp_data_shift;
  end  
end

//==========================================================================
//-----------------------data cmp,gen mflg/fsr/fbc--------------------------
//==========================================================================
reg cmp_rslt = 'd1;

always @(posedge clk) 
begin
  if(alpg_start)
  begin
    cmp_rslt <= 'd1;
  end
  else if((pattern_other_cmp_flag || (match_shift_flag && (!pat_msktb_shift[0]))) && strb_pluse_r)
  begin
    cmp_rslt <= (dut_din == exp_data_shift[0]);
  end  
  else
  begin
    cmp_rslt <= cmp_rslt;
  end  
end

//gen mflg_out
always @(posedge clk) 
begin
  if(alpg_start)
  begin
    mflg_out <= 'd1;
  end
  else if(pattern_cmd_lock == 'd3)
  begin
    mflg_out <= mflg_out & cmp_rslt; 
  end
  else
  begin
    mflg_out <= mflg_out;
  end
end

//gen fsr_out
reg fsr_flag = 'd0;
reg fsr_store_flag = 'd0;

always @(posedge strb_pluse) 
begin
  fsr_flag <= (pattern_cmd_lock == 'd4) || (pattern_cmd_lock == 'd6);
  fsr_store_flag <= ((pattern_cmd_lock == 'd4) && (cfg_alpg_run_mod == 'd0)) || (pattern_cmd_lock == 'd6);
  //fsr_flag <= (pattern_cmd_lock == 'd4) || (pattern_cmd_lock == 'd6) || (pattern_cmd_lock == 'd2);  //fake
end

always @(posedge strb_pluse) 
begin
  if(fsr_flag)
  begin
    fsr_out <= {cmp_rslt,fsr_out[BYTE_DW-1:1]};
  end
  else
  begin
    fsr_out <= fsr_out;
  end     
end

//FSR LOCK
reg               fsr_store_flag_d1  = 'd0;
//reg [BYTE_DW-1:0] fsr_out_lock = 'd0;

always @(posedge clk) 
begin
  fsr_store_flag_d1 <= fsr_store_flag;
end

always @(posedge clk) 
begin
  if(fsr_store_flag_d1 && (shift_bit_cnt == 'd0) && strb_pluse_r)
  begin
    fsr_out_lock <= fsr_out;
    fsr_out_lock_vld <= 'd1;
  end
  else
  begin
    fsr_out_lock <= fsr_out_lock;
    fsr_out_lock_vld <= 'd0;
  end
end

//gen fbc_cnt
reg  fbc_flag   = 'd0;
reg  strb_pluse_r_d1= 'd0;

always @(posedge clk) 
begin
  strb_pluse_r_d1 <= strb_pluse_r;
end

always @(posedge strb_pluse) 
begin
  fbc_flag   <= (match_shift_flag && (!pat_msktb_shift[0]) && pattern_me) || ((pattern_cmd_lock == 'd2) && (cfg_alpg_run_mod == 'd1));
end

always @(posedge clk) 
begin
  if((pattern_cmd_lock > 'd7) && (!fbc_flag))
  begin
    fbc_cnt <= 'd0;
  end
  else if(fbc_flag && (!cmp_rslt) && strb_pluse_r_d1)
  begin
    fbc_cnt <= fbc_cnt + 'd1;
  end  
  else
  begin
    fbc_cnt <= fbc_cnt;
  end   
end

always @(posedge clk) 
begin
  if((pattern_cmd_lock > 'd7) && (!fbc_flag) && strb_pluse_r)
  begin
    fbc_cnt_lock <= fbc_cnt;
    fbc_cnt_lock_vld <= 'd1;
  end
  else
  begin
    fbc_cnt_lock <= fbc_cnt_lock;
    fbc_cnt_lock_vld <= 'd0;
  end
end

always @(posedge clk) 
begin
  if(alpg_start)
  begin
    cmp_rslt_md <= 'd1;
  end
  else
  begin
    cmp_rslt_md <= cmp_rslt_md & cmp_rslt;
  end
end

endmodule