`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-07-23
// Module Name           : alpg_clk_gen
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
module alpg_clk_gen 
#(
    parameter TIMING_DW         = 22              
) 
(
    input                          sys_clk                   ,            
    input                          sys_rst                   ,            
    input                          clk_200M_45               ,            
    input                          clk_200M_90               ,            
    input                          clk_200M_135              , 
    input                          alpg_start                ,   
    input                          alpg_done                 ,        
    input                          pat_data_parse_vld        ,
    input      [TIMING_DW-1:0]     pattern_data_rate         ,
    input      [TIMING_DW-1:0]     pat_timing_cfg            ,
    input                          base_timing_flag          ,
    output reg                     pattern_clk         = 'dz  
);

localparam ST_DW = 4;

localparam IDLE         = 0 ;
localparam WAIT         = 1 ;
localparam TIMING_DLY   = 2 ;
localparam TIMING_GEN   = 3 ;
localparam TIMING_END   = 4 ;
    
reg [ST_DW-1:0]     crt_st = IDLE ;
reg [ST_DW-1:0]     nxt_st = IDLE ;
reg                 timing_dly_end        = 'd0;
reg [TIMING_DW-1:0] pat_timing_cfg_lock   = 'd0;
reg                 alpg_done_rdy         = 'd0;
reg                 timong_gen_end        = 'd0;

always @(posedge sys_clk) 
begin
  if(sys_rst)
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
      if(alpg_start)
      begin
        nxt_st = WAIT;
      end  
      else
      begin
        nxt_st = IDLE;
      end  
    end
    WAIT:
    begin
      if(pat_data_parse_vld)
      begin
        nxt_st = TIMING_DLY;
      end
      else 
      begin
        nxt_st = WAIT;
      end
    end
    TIMING_DLY:
    begin
      if(base_timing_flag)
      begin
        nxt_st = TIMING_GEN;
      end
      else if(timing_dly_end)
      begin
        nxt_st = TIMING_GEN;
      end  
      else 
      begin
        nxt_st = TIMING_DLY;
      end
    end
    TIMING_GEN:
    begin
      //if(alpg_done)
      if(timong_gen_end)
      begin
        nxt_st = TIMING_END;
      end  
      else
      begin
        nxt_st = TIMING_GEN;
      end 
    end
    TIMING_END:
    begin
      nxt_st = IDLE;  
    end
    default:
    begin
      nxt_st = IDLE;         
    end 
  endcase  
end

reg [TIMING_DW-1:0] pat_data_rate_pre     = 'd0;
reg                 pat_data_parse_vld_d1 = 'd0;
reg [TIMING_DW-1:0] pat_data_rate_lock    = 'd0;
//reg [TIMING_DW-1:0] pat_timing_cfg_lock   = 'd0;
reg [TIMING_DW-1:0] pat_data_rate_lock_d1 = 'd0;
reg [TIMING_DW-1:0] pat_data_rate_lock_d2 = 'd0;
reg [TIMING_DW-1:0] base_crd_cnt          = 'd0;
reg [TIMING_DW-1:0] timing_dly_cnt        = 'd0;
reg [2:0]           run_clk_num           = 'd0;
reg                 run_clk_cnt_flag      = 'd0;

always @(posedge sys_clk) 
begin
  if(pat_data_parse_vld)
  begin
    pat_data_rate_pre <= pattern_data_rate;
  end
  else  
  begin
    pat_data_rate_pre <= pat_data_rate_pre;
  end
end

always @(posedge sys_clk) 
begin
  pat_data_parse_vld_d1 <= pat_data_parse_vld;
  //run_clk_cnt_flag <= (crt_st == TIMING_GEN) && pat_data_parse_vld && (pattern_data_rate == pat_data_rate_pre);
end

always @(posedge sys_clk) 
begin
  if(alpg_done)
  begin
    run_clk_cnt_flag <= 'd0;
  end
  else if((crt_st == WAIT) && pat_data_parse_vld)
  begin
    run_clk_cnt_flag <= 'd1;
  end
  else if((crt_st == TIMING_GEN) && pat_data_parse_vld)
  begin
    run_clk_cnt_flag <= (pattern_data_rate == pat_data_rate_pre);
  end
  else
  begin
    run_clk_cnt_flag <= run_clk_cnt_flag;
  end
end

always @(posedge sys_clk) 
begin
  if(!run_clk_cnt_flag)
  begin
    run_clk_num <= 'd0;
  end
  else if((base_crd_cnt == pat_data_rate_lock[TIMING_DW-3:0] - 'd1))
  begin
    if((pattern_data_rate[TIMING_DW-1:TIMING_DW-2] == 'd2) && (run_clk_num == 'd1))
    begin
      run_clk_num <= 'd0;
    end
    else if((pattern_data_rate[TIMING_DW-1:TIMING_DW-2] != 'd0) && (run_clk_num == 'd3))
    begin
      run_clk_num <= 'd0;
    end
    else
    begin
      run_clk_num <= run_clk_num + 'd1;
    end
  end
  else
  begin
    run_clk_num <= run_clk_num;    
  end
end

wire [3:0] fine_bus;

assign fine_bus = {pattern_data_rate[TIMING_DW-1:TIMING_DW-2], pat_timing_cfg[TIMING_DW-1:TIMING_DW-2]};

always @(posedge sys_clk) 
begin
  if((crt_st == WAIT) && pat_data_parse_vld)
  begin
    pat_data_rate_lock <= pattern_data_rate;
  end
  else if((crt_st == TIMING_GEN) && (base_crd_cnt == pat_data_rate_lock[TIMING_DW-3:0] - 'd1))
  begin
    if((run_clk_num == 'd3) && ((fine_bus == 'b0100) || (fine_bus == 'b1100) || (fine_bus == 'b1101) || (fine_bus == 'b1110)))
    begin
      pat_data_rate_lock <= pattern_data_rate + 'd1;
      //pat_timing_cfg_lock <= pat_timing_cfg + 'd1 + 'd3 +'d4 ;  
    end
    else if((run_clk_num == 'd2) && ((fine_bus == 'b0101) || (fine_bus == 'b1100) || (fine_bus == 'b1101) || (fine_bus == 'b1111)))
    begin
      pat_data_rate_lock <= pattern_data_rate + 'd1;
      //pat_timing_cfg_lock <= pat_timing_cfg + 'd1 + 'd3 +'d4 ; 
    end
    else if((run_clk_num == 'd1) && ((fine_bus == 'b0110) || (fine_bus == 'b1000) || (fine_bus == 'b1001) || (fine_bus == 'b1100) || (fine_bus == 'b1110) || (fine_bus == 'b1111)))
    begin
      pat_data_rate_lock <= pattern_data_rate + 'd1;
      //pat_timing_cfg_lock <= pat_timing_cfg + 'd1 + 'd3 +'d4 ;  
    end
    else if((run_clk_num == 'd0) && ((fine_bus == 'b0111) || (fine_bus > 'b1100) || (fine_bus == 'b1010) || (fine_bus == 'b1011)))
    //else if((run_clk_num == 'd0) && ((fine_bus > 'b1100) || (fine_bus == 'b1010) || (fine_bus == 'b1011)))
    begin
      pat_data_rate_lock <= pattern_data_rate + 'd1;
      //pat_timing_cfg_lock <= pat_timing_cfg + 'd1 + 'd3 +'d4 ;  
    end
    else
    begin
      pat_data_rate_lock <= pattern_data_rate;
      //pat_timing_cfg_lock <= pat_timing_cfg + 'd3 +'d4 ;  //add 7 clk for sync pattern data
    end
  end
  else
  begin
    pat_data_rate_lock  <= pat_data_rate_lock ;
    //pat_timing_cfg_lock <= pat_timing_cfg_lock;
  end
end

always @(posedge sys_clk) 
begin
  if(((crt_st == WAIT) && pat_data_parse_vld) || (crt_st == TIMING_GEN) && (base_crd_cnt == pat_data_rate_lock[TIMING_DW-3:0] - 'd1))
  begin
    //pat_data_rate_lock  <= pattern_data_rate;
    
    //if(pat_timing_cfg[TIMING_DW-1:TIMING_DW-2] != 'd0)
    if(fine_bus != 'd0)
    begin
      pat_timing_cfg_lock <= pat_timing_cfg + 'd3 +'d4 ;  //add 3 clk for sync pattern data 
    end
    else
    begin
      pat_timing_cfg_lock <= pat_timing_cfg + 'd2 + 'd4 ;  //add 2 clk for sync pattern data 
    end
  end
  else
  begin
    //pat_data_rate_lock  <= pat_data_rate_lock ;
    pat_timing_cfg_lock <= pat_timing_cfg_lock;
  end  
end

always @(posedge sys_clk) 
begin
  if (base_crd_cnt == pat_data_rate_lock_d2[TIMING_DW-3:0] - 'd1) 
  begin
    base_crd_cnt <= 'd0;
  end
  else if(crt_st == TIMING_GEN)
  begin
    base_crd_cnt <= base_crd_cnt + 'd1;
  end  
  else
  begin
    base_crd_cnt <= 'd0;
  end  
end

always @(posedge sys_clk) 
begin
  if(crt_st == TIMING_DLY)
  begin
    timing_dly_cnt <= timing_dly_cnt + 'd1;
  end  
  else
  begin
    timing_dly_cnt <= 'd0;
  end  
end

always @(posedge sys_clk) 
begin
  if(timong_gen_end)
  begin
    alpg_done_rdy <= 'd0;
  end
  else if(alpg_done)
  begin
    alpg_done_rdy <= 'd1;
  end
  else
  begin
    alpg_done_rdy <= alpg_done_rdy;
  end
end

always @(posedge sys_clk) 
begin
  timing_dly_end <= (timing_dly_cnt == (pat_timing_cfg_lock[TIMING_DW-3:0] - 'd1));
  timong_gen_end <= alpg_done_rdy && (base_crd_cnt == pat_data_rate_lock_d2[TIMING_DW-3:0] - 'd1);
end

//base clk gen
wire base_crd_clk     ;
wire basef_crd_clk    ;
reg  div_flag    = 'd0;
wire base_div_end     ;
wire basef_div_end    ;
wire base_clk_r       ;
wire basef_clk_r      ;

always @(posedge sys_clk) 
begin
  div_flag <= (crt_st == TIMING_GEN);
end

reg[TIMING_DW-3:0] base_cfg_div  = 'd0;
reg[TIMING_DW-3:0] basef_cfg_div = 'd0;

always @(posedge sys_clk) 
begin
  base_cfg_div  <= pat_data_rate_lock[TIMING_DW-3:0];
  basef_cfg_div <= pat_data_rate_lock[TIMING_DW-3:0];
end

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base_clk_div (
  .clk          (sys_clk          ),
  .rst          (sys_rst          ),
  .cfg_div      (base_cfg_div     ),
  .div_flag     (div_flag         ),
  .div_end_flag (base_div_end     ),
  .div_clk_r    (base_clk_r       ),
  .div_clk      (base_crd_clk     )
);

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
basef_clk_div (
  .clk          (~sys_clk          ),
  .rst          (sys_rst           ),
  .cfg_div      (basef_cfg_div     ),
  .div_flag     (div_flag          ),
  .div_end_flag (basef_div_end     ),
  .div_clk_r    (basef_clk_r       ),
  .div_clk      (basef_crd_clk     )
);

always @(posedge sys_clk) 
begin
  pat_data_rate_lock_d1 <= pat_data_rate_lock   ;
  pat_data_rate_lock_d2 <= pat_data_rate_lock_d1;
end

//use in 1.25ns broadening
wire base45_crd_clk;
wire base45f_crd_clk;
wire base45_div_end;
wire base45f_div_end;
wire base45_clk_r   ;
wire base45f_clk_r  ;

reg[TIMING_DW-3:0] base45_cfg_div  = 'd0;
reg[TIMING_DW-3:0] base45f_cfg_div = 'd0;

always @(posedge sys_clk) 
begin
  base45_cfg_div  <= pat_data_rate_lock[TIMING_DW-3:0];
  base45f_cfg_div <= pat_data_rate_lock[TIMING_DW-3:0];
end

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base45_clk_div (
  .clk          (clk_200M_45     ),
  .rst          (sys_rst         ),
  .cfg_div      (base45_cfg_div  ),
  .div_flag     (div_flag        ),
  .div_end_flag (base45_div_end  ),
  .div_clk_r    (base45_clk_r    ),
  .div_clk      (base45_crd_clk  )
);

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base45f_clk_div (
  .clk          (~clk_200M_45     ),
  .rst          (sys_rst          ),
  .cfg_div      (base45f_cfg_div  ),
  .div_flag     (div_flag         ),
  .div_end_flag (base45f_div_end  ),
  .div_clk_r    (base45f_clk_r    ),
  .div_clk      (base45f_crd_clk  )
);

//use in 2.5ns broadening
wire base90_crd_clk ;
wire base90f_crd_clk;
wire base90_div_end ;
wire base90f_div_end;
wire base90_clk_r   ;
wire base90f_clk_r  ;

reg[TIMING_DW-3:0] base90_cfg_div  = 'd0;
reg[TIMING_DW-3:0] base90f_cfg_div = 'd0;

always @(posedge sys_clk) 
begin
  base90_cfg_div  <= pat_data_rate_lock[TIMING_DW-3:0];
  base90f_cfg_div <= pat_data_rate_lock[TIMING_DW-3:0];
end

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base90_clk_div (
  .clk          (clk_200M_90     ),
  .rst          (sys_rst         ),
  .cfg_div      (base90_cfg_div  ),
  .div_flag     (div_flag        ),
  .div_end_flag (base90_div_end  ),
  .div_clk_r    (base90_clk_r    ),
  .div_clk      (base90_crd_clk  )
);

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base90f_clk_div (
  .clk          (~clk_200M_90     ),
  .rst          (sys_rst          ),
  .cfg_div      (base90f_cfg_div  ),
  .div_flag     (div_flag         ),
  .div_end_flag (base90f_div_end  ), 
  .div_clk_r    (base90f_clk_r    ), 
  .div_clk      (base90f_crd_clk  )
);

//use in 3.75ns broadening
wire base135_crd_clk ;
wire base135f_crd_clk;
wire base135_div_end ;
wire base135f_div_end ;
wire base135_clk_r    ;
wire base135f_clk_r   ;

reg[TIMING_DW-3:0] base135_cfg_div  = 'd0;
reg[TIMING_DW-3:0] base135f_cfg_div = 'd0;

always @(posedge sys_clk) 
begin
  base135_cfg_div  <= pat_data_rate_lock[TIMING_DW-3:0];
  base135f_cfg_div <= pat_data_rate_lock[TIMING_DW-3:0];
end

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base135_clk_div (
  .clk         (clk_200M_135     ),
  .rst         (sys_rst          ),
  .cfg_div     (base135_cfg_div  ),
  .div_flag    (div_flag         ),
  .div_end_flag(base135_div_end  ),
  .div_clk_r   (base135_clk_r    ),
  .div_clk     (base135_crd_clk  )
);

clk_div # (
  .DIV_DW(TIMING_DW-2)
)
base135f_clk_div (
  .clk         (~clk_200M_135     ),
  .rst         (sys_rst           ),
  .cfg_div     (base135f_cfg_div  ),
  .div_flag    (div_flag          ),
  .div_end_flag(base135f_div_end  ),
  .div_clk_r   (base135f_clk_r    ),
  .div_clk     (base135f_crd_clk  )
);

reg base90f_crd_clk_d1;
reg base90_crd_clk_d1 ;
reg base45_crd_clk_d1 ;
reg base_crd_clk_d1   ;
reg basef_crd_clk_d1  ;

always @(negedge clk_200M_90) 
begin
  base90f_crd_clk_d1 <= base90f_crd_clk; 
  base90_crd_clk_d1  <= base90_crd_clk ; 
  base45_crd_clk_d1  <= base45_crd_clk ; 
  base_crd_clk_d1    <= base_crd_clk   ;
  basef_crd_clk_d1   <= basef_crd_clk  ;
end

wire [2:0] pat_sel;

assign pat_sel = run_clk_num;

always @(*) 
begin
  case(pat_data_rate_lock_d2[TIMING_DW-1:TIMING_DW-2])
  'd0:
  begin
    if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd0)
    begin
      pattern_clk = base45_clk_r;
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd1)
    begin
      pattern_clk = base135_crd_clk;
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd2)
    begin
      pattern_clk = base45f_crd_clk;
    end
    else
    begin
      pattern_clk = base135f_crd_clk;
    end    
  end
  'd1:
  begin
    if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd0)
    begin
      case (pat_sel)
        'd0:pattern_clk = base45_clk_r;
        'd1:pattern_clk = base135_clk_r;
        'd2:pattern_clk = base45f_clk_r;
        'd3:pattern_clk = base135f_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd1)
    begin
      case (pat_sel)
        'd0:pattern_clk = base135_clk_r;
        'd1:pattern_clk = base45f_clk_r;
        'd2:pattern_clk = base135f_clk_r;
        'd3:pattern_clk = base45_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd2)
    begin
      case (pat_sel)
        'd0:pattern_clk = base45f_clk_r;
        'd1:pattern_clk = base135f_clk_r;
        'd2:pattern_clk = base45_clk_r;
        'd3:pattern_clk = base135_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
    else
    begin
      case (pat_sel)
        'd0:pattern_clk = base135f_clk_r;
        'd1:pattern_clk = base45_clk_r;
        'd2:pattern_clk = base135_clk_r;
        'd3:pattern_clk = base45f_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
  end
  'd2: 
  begin
    if((pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd0) || (pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd2))
    begin
      case (pat_sel)
        'd0:pattern_clk = base45_clk_r;
        'd1:pattern_clk = base45f_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
    else
    begin
      case (pat_sel)
        'd0:pattern_clk = base90_clk_r;
        'd1:pattern_clk = base90f_clk_r;
        default: pattern_clk = pattern_clk;
      endcase
    end
  end
  'd3:
  begin
    if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd0)
    begin
      case (pat_sel)
      'd0:pattern_clk = base45_clk_r;
      'd1:pattern_clk = base135f_clk_r;
      'd2:pattern_clk = base45f_clk_r;
      'd3:pattern_clk = base135_clk_r;
      default: pattern_clk = pattern_clk;
      endcase
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd1)
    begin
      case (pat_sel)
      'd0:pattern_clk = base90_clk_r;
      'd1:pattern_clk = base_clk_r;
      'd2:pattern_clk = base90f_clk_r;
      'd3:pattern_clk = basef_clk_r;
      default: pattern_clk = pattern_clk;
      endcase
    end
    else if(pat_timing_cfg_lock[TIMING_DW-1:TIMING_DW-2] == 'd2)
    begin
      case (pat_sel)
      'd0:pattern_clk = base135_clk_r;
      'd1:pattern_clk = base45_clk_r;
      'd2:pattern_clk = base135f_clk_r;
      'd3:pattern_clk = base45f_clk_r;
      default: pattern_clk = pattern_clk;
      endcase
    end
    else
    begin
      case (pat_sel)
      'd0:pattern_clk = basef_clk_r;
      'd1:pattern_clk = base90_clk_r;
      'd2:pattern_clk = base_clk_r;
      'd3:pattern_clk = base90f_clk_r;
      default: pattern_clk = pattern_clk;
      endcase
    end
  end
  default:
  begin
    pattern_clk = pattern_clk;
  end
  endcase
end

endmodule
