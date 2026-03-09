`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-07-15
// Module Name           : alpg_data_gen
// Project Name          : 
// Target Devices        : 
// Tool Versions         : Vivado 2020.2
// Description           : 
// 
// Dependencies          : 
// 
// Revision              :
//                        Revision v0.01 - File Created
// Additional Comments   : can gen drv,IO pin data gen need & drven
// 
//////////////////////////////////////////////////////////////////////////////////
module alpg_data_gen 
#(
    parameter FMT_NUM           = 9   ,
    parameter PE_DUT            = 16             
) 
(
    input                                clk                           ,            //@200M
    input                                rst                           , 
    input                                alpg_work_busy                ,
    //CFG
    input  [FMT_NUM-1:0]                 alpg_fmt                      ,  
    //pattern data
    input                                pattern_data                  ,
    //pattern timing
    input                                pat_a_clk                     ,
    input                                pat_b_clk                     ,
    input                                pat_c_clk                     ,
    input [2:0]                          pat_timing_dly0_bus           ,
    input                                pat_drv_en                    ,
    //output pin
    (*mark_debug="true"*)(*keep="true"*)output reg                           pat_dout        = 'd0          
);

//===================================================
//fmt gen
//===================================================
(*mark_debug="true"*)(*keep="true"*)reg nrza   = 'd0;
(*mark_debug="true"*)(*keep="true"*)reg i_nrza = 'd1;
reg nrzb   = 'd0;
reg i_nrzb = 'd1;
reg nrzc   = 'd0;
reg i_nrzc = 'd1;
reg rzo    = 'd0;   
reg i_rzo  = 'd1; 

always @(posedge pat_a_clk) 
begin
  nrza   <= pattern_data ;
  i_nrza <= ~pattern_data;
end

always @(posedge pat_b_clk) 
begin
  nrzb   <= pattern_data ;
  i_nrzb <= ~pattern_data;
end

always @(posedge pat_c_clk) 
begin
  nrzc   <= pattern_data ;
  i_nrzc <= ~pattern_data;  
end

always @(posedge pat_b_clk or posedge pat_c_clk) 
begin
  if(pat_c_clk)
  begin
    rzo <= 'd0;
    i_rzo <= 'd1;
  end
  else
  begin
    rzo   <= pattern_data ;
    i_rzo <= ~pattern_data;
  end
end
//===================================================
//pat dout sel
//===================================================
always @(*) 
begin
if(!alpg_work_busy)
  begin
    pat_dout = alpg_fmt[9];
  end
  else if(pat_drv_en)
  begin
    case(alpg_fmt[3:0])
      'd0:
      begin
        if(pat_timing_dly0_bus[0])
        begin
          pat_dout = pattern_data ;
        end
        else
        begin
          pat_dout = nrza ;    
        end
      end
      'd1:
      begin
        if(pat_timing_dly0_bus[1])
        begin
          pat_dout = pattern_data ;
        end
        else
        begin
          pat_dout = nrzb ; 
        end   
      end
      'd2:
      begin
        if(pat_timing_dly0_bus[2])
        begin
          pat_dout = pattern_data ;
        end
        else
        begin
          pat_dout = nrzc ;   
        end 
      end
      'd3:
      begin
        if(pat_timing_dly0_bus[1])
        begin
          //pat_dout = pattern_data && pat_b_clk && (!pat_c_clk) ;
          pat_dout = pat_b_clk ? pattern_data : (pat_c_clk ? 'd0 : pat_dout);
        end
        else
        begin
          pat_dout = rzo ;   
        end 
      end
      'd4:
      begin
        pat_dout = 'd0;
      end
      'd5:
      begin
        pat_dout = 'd1;
      end
      'd6:
      begin
        if(pat_timing_dly0_bus[0])
        begin
          pat_dout = ~pattern_data ;
        end
        else
        begin
          pat_dout = i_nrza ;    
        end    
      end
      'd7:
      begin
        if(pat_timing_dly0_bus[1])
        begin
          pat_dout = ~pattern_data ;
        end
        else
        begin
          pat_dout = i_nrzb ;  
        end    
      end
      'd8:
      begin
        if(pat_timing_dly0_bus[2])
        begin
          pat_dout = ~pattern_data ;
        end
        else
        begin
          pat_dout = i_nrzc ; 
        end    
      end
      'd9:
      begin
        if(pat_timing_dly0_bus[1])
        begin
          //pat_dout = (~pattern_data) && pat_b_clk && (!pat_c_clk)  ;
          pat_dout = pat_b_clk ? (~pattern_data) : (pat_c_clk ? 'd1 : pat_dout);
        end
        else
        begin
          pat_dout = i_rzo ; 
        end    
      end 
      default: 
      begin
        pat_dout <= alpg_fmt[9];
      end
    endcase
  end
  else
  begin
    pat_dout <= alpg_fmt[9];
  end
end

endmodule
