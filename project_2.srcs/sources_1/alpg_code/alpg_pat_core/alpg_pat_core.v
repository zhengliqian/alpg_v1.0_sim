`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-07-19
// Module Name           : alpg_pat_core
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
module alpg_pat_core 
#(
  parameter FMT_NUM    = 9   ,
  parameter PE_DUT     = 16  ,
  parameter BYTE_DW    = 8   ,
  parameter MOD_DW     = 2   , 
  parameter MSKTB_DW   = 8   ,
  parameter CMD_DW     = 4   ,
  parameter FBC_SUM_DW = 17  ,
  parameter MSTA_DW    = 23  ,
  parameter PSTA_DW    = 22  ,
  parameter DDR_AW     = 18  ,  
  parameter DDR_DW     = 32     
) 
(
  input                                clk                           ,            //@200M
  input                                rst                           ,
  input                                alpg_start                    , 
  input                                alpg_restart                  , 
  input                                alpg_work_busy                ,
  input                                alpg_done                     ,
  //CFG
  input  [FMT_NUM-1:0]                 cfg_alpg_fmt_c0               ,
  input  [FMT_NUM-1:0]                 cfg_alpg_fmt_c1               ,
  input  [FMT_NUM-1:0]                 cfg_alpg_fmt_d0               ,
  input  [MOD_DW-1:0]                  cfg_alpg_run_mod              ,   //0:DUM;1:FBC;2:AFM
  input  [MSKTB_DW-1:0]                cfg_alpg_msktb                ,
  input                                cfg_alpg_me                   ,
  //pattern data to pe io pin      
  input  [PE_DUT-1:0]                  pattern_data_bus              ,
  input                                pattern_we                    ,
  input                                pattern_ck                    ,
  //pat func data
  input                                pat_data_parse_vld            ,   
  input  [BYTE_DW*PE_DUT-1:0]          d_reg_bus                     ,
  input  [CMD_DW-1:0]                  pattern_cmd                   ,
  input                                bit_reg                       ,
  input                                pattern_me                    ,
  input  [MSKTB_DW-1:0]                pattern_msktb                 ,
  output                               mflg_reg                      ,
  //ddr data
  input  [4*DDR_DW-1:0]                dum_data                      ,
  //pattern timing
  input                                base_rate_clk                 ,
  input                                strb_pluse                    ,
  input                                pat_a_clk_d0                  ,
  input                                pat_b_clk_d0                  ,
  input                                pat_c_clk_d0                  ,
  input                                pat_a_clk_d1                  ,
  input                                pat_b_clk_d1                  ,
  input                                pat_c_clk_d1                  ,
  input                                pat_a_clk_io                  ,
  input                                pat_b_clk_io                  ,
  input                                pat_c_clk_io                  ,
  input                                pat_drv_r                     ,
  input                                pat_drv_f                     ,
  input [10:0]                         pat_timing_dly0_bus           ,
  //to ddr task
  input  [MSTA_DW-1:0]                 msta_reg                      ,
  input  [PSTA_DW-1:0]                 psta_reg                      ,
  //output                               pat_wr_req                    ,
  output     [DDR_AW-1:0]              pat_wr_ddr_addr               ,
  output                               pat_wr_ddr_addr_vld           ,
  output                               pat_wr_ddr_addr_vld_last      ,
  output     [DDR_DW-1:0]              pat_wr_ddr_data               ,
  output                               pat_wr_ddr_data_vld           ,
  //PE pin
  input  [PE_DUT-1:0]                  dut_din                       ,
  output [PE_DUT-1:0]                  pat_drv0_bus                  ,   
  output [PE_DUT-1:0]                  pat_drv1_bus                  ,   
  output [PE_DUT-1:0]                  pat_dio_bus                   ,
  //cmp result
  output [4-1:0]                  cmp_rslt                      ,
  output [4-1:0]                  mflg_bus                      ,
  output [FBC_SUM_DW*4-1:0]       fbc_cnt_bus                   ,
  output [BYTE_DW*4-1:0]          fsr_out_bus
);
//==========================================================================
//------------------------wr cmp data in ddr--------------------------------
//==========================================================================
localparam WR_DATA_NUM = 1;               //4DUT*8bit = 4*32bit = 1 DDR data

reg [CMD_DW-1:0] pattern_cmd_lock = 'd0;
(* MARK_DEBUG="true" *)(*keep="true"*)reg [CMD_DW-1:0] pattern_cmd_lock_d1 = 'd0;
reg   strb_pluse_d1         = 'd0;
(* MARK_DEBUG="true" *)(*keep="true"*)wire  strb_pluse_r               ;
reg [MSTA_DW-1:0]                 msta_reg_lock_d1 = 'd0;
reg [MSTA_DW-1:0]                 msta_reg_lock = 'd0;

always @(posedge clk) 
begin
  strb_pluse_d1 <= strb_pluse ;
//  pattern_cmd_lock_d1 <= pattern_cmd_lock;
end

assign strb_pluse_r = strb_pluse && (!strb_pluse_d1) ;

always @(posedge clk) 
begin
  if(strb_pluse_r)
  begin
    pattern_cmd_lock <= pattern_cmd;
    pattern_cmd_lock_d1 <= pattern_cmd_lock;
    msta_reg_lock <= msta_reg;
    msta_reg_lock_d1 <= msta_reg_lock;
  end
  else begin
    pattern_cmd_lock <= pattern_cmd_lock;
    pattern_cmd_lock_d1 <= pattern_cmd_lock_d1;
    msta_reg_lock <= msta_reg_lock;
    msta_reg_lock_d1 <= msta_reg_lock_d1;
  end
end

wire [FBC_SUM_DW*4-1:0] fbc_cnt_lock_bus;
wire [3:0]              fbc_cnt_lock_vld_bus;
wire [BYTE_DW*4-1:0]    fsr_out_lock_bus;
wire [3:0]              fsr_out_lock_vld_bus;
reg       wr_fbc_req  = 'd0;
reg       wr_fsr_req  = 'd0;
reg [2:0] wr_data_cnt = 'd0;

always @(posedge clk) 
begin
  if(wr_data_cnt == 'd2)
  begin
    wr_fbc_req <= 'd0;
  end
  else if(fbc_cnt_lock_vld_bus[0])
  begin
    wr_fbc_req <= 'd1;
  end
  else 
  begin
    wr_fbc_req <= wr_fbc_req;
  end
end

always @(posedge clk) 
begin
//  if(((pattern_cmd_lock_d1 == 'd4) && (cfg_alpg_run_mod == 'd0)) || (pattern_cmd_lock_d1 == 'd6))
//  begin
    wr_fsr_req <= fsr_out_lock_vld_bus[0];
//  end
//  else
//  begin
//    wr_fsr_req <= 1'b0;
//  end
end

wire              cmp_addr_pro_full       ;
wire              cmp_addr_fifo_empty     ;
wire              cmp_fifo_rd_en          ;
reg               cmp_fifo_wr_en     = 'd0;
wire [DDR_AW-1:0] cmp_store_addr          ;
reg  [DDR_AW-1:0] cmp_store_addr_pre = 'd0;
(* MARK_DEBUG="true" *)(*keep="true"*)reg  [DDR_DW-1:0] cmp_store_data     = 'd0;

reg cmp_fifo_rd_rdy = 'd0;
reg [3:0] rd_wait_cnt = 'd0;
reg       rd_wait_flag = 'd0;

always @(posedge clk) 
begin
  if(cmp_addr_fifo_empty)
  begin
    cmp_fifo_rd_rdy <= 1'b0; 
  end
  else if(cmp_addr_pro_full || alpg_done)
  begin
    cmp_fifo_rd_rdy <= 1'b1;
  end
  else
  begin
    cmp_fifo_rd_rdy <= cmp_fifo_rd_rdy;
  end 
end

always @(posedge clk) 
begin
  if(rd_wait_cnt == 'd3)
  begin
    rd_wait_flag <= 'd0;
  end  
  else if(cmp_fifo_rd_en)
  begin
    rd_wait_flag <= 'd1;
  end
  else
  begin
    rd_wait_flag <= rd_wait_flag;
  end
end

always @(posedge clk) 
begin
  if(rd_wait_cnt == 'd3)
  begin
    rd_wait_cnt <= 'd0;
  end
  else if(cmp_fifo_rd_en || rd_wait_flag)
  begin
    rd_wait_cnt <= rd_wait_cnt + 'd1;
  end
  else 
  begin
    rd_wait_cnt <= rd_wait_cnt;
  end
end

assign cmp_fifo_rd_en = cmp_fifo_rd_rdy &&(!cmp_addr_fifo_empty) && (rd_wait_cnt == 'd0);

//always @(posedge clk) 
//begin
//  cmp_store_addr <= (msta_reg[MSTA_DW-1:0] << 'd2);
//  cmp_fifo_wr_en <= wr_fsr_req || wr_fbc_req;
//end

always @(posedge clk) 
begin
  if(wr_fbc_req)
  begin
    wr_data_cnt <= wr_data_cnt + 'd1;
  end
  else
  begin
    wr_data_cnt <= 'd0; 
  end
end

reg [MSTA_DW-1:0] cmp_store_msta = 'd0;
reg [MSTA_DW-1:0] cmp_store_msta_d1 = 'd0;

always @(posedge clk) 
begin
  cmp_store_msta <= msta_reg_lock_d1;
  cmp_store_msta_d1 <= cmp_store_msta;
end

always @(posedge clk) 
begin
  if(wr_fsr_req || (wr_fbc_req && (wr_data_cnt == 'd0)))
  begin
    cmp_store_addr_pre <= {{(DDR_AW-MSTA_DW){1'b0}},cmp_store_msta_d1};
    cmp_fifo_wr_en <= 'd1;
  end
  else if(wr_fbc_req && (wr_data_cnt < 'd3))
  begin
    cmp_store_addr_pre <= cmp_store_addr_pre + 'd1;
    cmp_fifo_wr_en <= 'd1;
  end
  else
  begin
    cmp_store_addr_pre <= cmp_store_addr_pre;
    cmp_fifo_wr_en <= 'd0;
  end
end

assign cmp_store_addr = cmp_store_addr_pre << 2;

reg [FBC_SUM_DW-1:0] fbc_cnt_lock_bus_array[0:3];

always @(posedge clk) 
begin
  if(fbc_cnt_lock_vld_bus[0])
  begin
    fbc_cnt_lock_bus_array[0] <= fbc_cnt_lock_bus[FBC_SUM_DW-1:0];
    fbc_cnt_lock_bus_array[1] <= fbc_cnt_lock_bus[FBC_SUM_DW*2-1:FBC_SUM_DW];
    fbc_cnt_lock_bus_array[2] <= fbc_cnt_lock_bus[FBC_SUM_DW*3-1:FBC_SUM_DW*2];
    fbc_cnt_lock_bus_array[3] <= fbc_cnt_lock_bus[FBC_SUM_DW*4-1:FBC_SUM_DW*3];
  end
  else if(wr_fbc_req)
  begin
    fbc_cnt_lock_bus_array[0] <= {8'd0,fbc_cnt_lock_bus[FBC_SUM_DW-1:8]};
    fbc_cnt_lock_bus_array[1] <= {8'd0,fbc_cnt_lock_bus[FBC_SUM_DW*2-1:FBC_SUM_DW+8]};
    fbc_cnt_lock_bus_array[2] <= {8'd0,fbc_cnt_lock_bus[FBC_SUM_DW*3-1:FBC_SUM_DW*2+8]};
    fbc_cnt_lock_bus_array[3] <= {8'd0,fbc_cnt_lock_bus[FBC_SUM_DW*4-1:FBC_SUM_DW*3+8]};
  end
  else
  begin
    fbc_cnt_lock_bus_array[0] <= fbc_cnt_lock_bus_array[0];
    fbc_cnt_lock_bus_array[1] <= fbc_cnt_lock_bus_array[1];
    fbc_cnt_lock_bus_array[2] <= fbc_cnt_lock_bus_array[2];
    fbc_cnt_lock_bus_array[3] <= fbc_cnt_lock_bus_array[3];
  end
end

always @(posedge clk) 
begin
  if(wr_fsr_req)
  begin
    cmp_store_data <= fsr_out_lock_bus;
  end
  else if(wr_fbc_req)
  begin
    cmp_store_data <= {fbc_cnt_lock_bus_array[3][7:0],
                       fbc_cnt_lock_bus_array[2][7:0],
                       fbc_cnt_lock_bus_array[1][7:0],
                       fbc_cnt_lock_bus_array[0][7:0]};
  end
  else
  begin
    cmp_store_data <= cmp_store_data;
  end
end

reg cmp_fifo_rd_en_d1 = 'd0;

always @(posedge clk) 
begin
  cmp_fifo_rd_en_d1 <= cmp_fifo_rd_en;
end

assign pat_wr_ddr_addr_vld_last = cmp_fifo_rd_en_d1 && (!cmp_fifo_rd_en) && cmp_addr_fifo_empty;

localparam CMP_FIFO_DEEP = 1024;
localparam PRO_FULL = 800;

wire cpm_addr_fifo_full ;
wire cpm_data_fifo_empty;
wire cpm_data_fifo_full ;

xpm_fifo_sync #(
   .DOUT_RESET_VALUE   ("0"                           ),           // String
   .ECC_MODE           ("no_ecc"                      ),           // String
   .FIFO_MEMORY_TYPE   ("auto"                        ),           // String
   .FIFO_READ_LATENCY  (1                             ),           // DECIMAL
   .FIFO_WRITE_DEPTH   (CMP_FIFO_DEEP                 ),           // DECIMAL
   .FULL_RESET_VALUE   (0                             ),           // DECIMAL
   .PROG_EMPTY_THRESH  (10                            ),           // DECIMAL
   .PROG_FULL_THRESH   (PRO_FULL                      ),           // DECIMAL
   .RD_DATA_COUNT_WIDTH($clog2(CMP_FIFO_DEEP)+1       ),           // DECIMAL
   .READ_DATA_WIDTH    (DDR_AW                        ),           // DECIMAL
   .READ_MODE          ("std"                         ),           // String
   .SIM_ASSERT_CHK     (0                             ),           // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   .USE_ADV_FEATURES   ("1707"                        ),           // String
   .WAKEUP_TIME        (0                             ),           // DECIMAL
   .WRITE_DATA_WIDTH   (DDR_AW                        ),           // DECIMAL
   .WR_DATA_COUNT_WIDTH($clog2(CMP_FIFO_DEEP)+1       )            // DECIMAL
)
cmp_addr_fifo (
   .almost_empty (                       ),                     // 1-bit output
   .almost_full  (                       ),                     // 1-bit output
   .data_valid   (pat_wr_ddr_addr_vld    ),                     // 1-bit output
   .dbiterr      (                       ),                     // 1-bit output
   .dout         (pat_wr_ddr_addr        ),                     // READ_DATA_WIDTH-bit output
   .empty        (cmp_addr_fifo_empty    ),                     // 1-bit output
   .full         (cpm_addr_fifo_full     ),                     // 1-bit output
   .overflow     (                       ),                     // 1-bit output
   .prog_empty   (                       ),                     // 1-bit output
   .prog_full    (cmp_addr_pro_full      ),                     // 1-bit output
   .rd_data_count(                       ),                     // RD_DATA_COUNT_WIDTH-bit output
   .rd_rst_busy  (                       ),                     // 1-bit output
   .sbiterr      (                       ),                     // 1-bit output
   .underflow    (                       ),                     // 1-bit output
   .wr_ack       (                       ),                     // 1-bit output
   .wr_data_count(                       ),                     // WR_DATA_COUNT_WIDTH-bit output
   .wr_rst_busy  (                       ),                     // 1-bit output
   .din          (cmp_store_addr         ),                     // WRITE_DATA_WIDTH-bit input
   .injectdbiterr(1'b0                   ),                     // 1-bit input
   .injectsbiterr(1'b0                   ),                     // 1-bit input
   .rd_en        (cmp_fifo_rd_en         ),                     // 1-bit input
   .rst          (rst                    ),                     // 1-bit input
   .sleep        (1'b0                   ),                     // 1-bit input
   .wr_clk       (clk                    ),                     // 1-bit input
   .wr_en        (cmp_fifo_wr_en         )                      // 1-bit input
);

wire cmp_data_rd_vld;
reg cmp_data_rd_vld_d1 = 'd0;
reg cmp_data_rd_vld_d2 = 'd0;
reg cmp_data_rd_vld_d3 = 'd0;

always @(posedge clk) 
begin
  cmp_data_rd_vld_d1 <= cmp_data_rd_vld;
  cmp_data_rd_vld_d2 <= cmp_data_rd_vld_d1;
  cmp_data_rd_vld_d3 <= cmp_data_rd_vld_d2;
end

assign pat_wr_ddr_data_vld = cmp_data_rd_vld || cmp_data_rd_vld_d1 || cmp_data_rd_vld_d2 || cmp_data_rd_vld_d3;

xpm_fifo_sync #(
   .DOUT_RESET_VALUE   ("0"                           ),           // String
   .ECC_MODE           ("no_ecc"                      ),           // String
   .FIFO_MEMORY_TYPE   ("auto"                        ),           // String
   .FIFO_READ_LATENCY  (1                             ),           // DECIMAL
   .FIFO_WRITE_DEPTH   (CMP_FIFO_DEEP                 ),           // DECIMAL
   .FULL_RESET_VALUE   (0                             ),           // DECIMAL
   .PROG_EMPTY_THRESH  (10                            ),           // DECIMAL
   .PROG_FULL_THRESH   (PRO_FULL                      ),           // DECIMAL
   .RD_DATA_COUNT_WIDTH($clog2(CMP_FIFO_DEEP)+1       ),           // DECIMAL
   .READ_DATA_WIDTH    (DDR_DW                        ),           // DECIMAL
   .READ_MODE          ("std"                         ),           // String
   .SIM_ASSERT_CHK     (0                             ),           // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   .USE_ADV_FEATURES   ("1707"                        ),           // String
   .WAKEUP_TIME        (0                             ),           // DECIMAL
   .WRITE_DATA_WIDTH   (DDR_DW                        ),           // DECIMAL
   .WR_DATA_COUNT_WIDTH($clog2(CMP_FIFO_DEEP)+1       )            // DECIMAL
)
cmp_data_fifo (
   .almost_empty (                            ),                     // 1-bit output
   .almost_full  (                            ),                     // 1-bit output
   .data_valid   (cmp_data_rd_vld             ),                     // 1-bit output
   .dbiterr      (                            ),                     // 1-bit output
   .dout         (pat_wr_ddr_data             ),                     // READ_DATA_WIDTH-bit output
   .empty        (cpm_data_fifo_empty         ),                     // 1-bit output
   .full         (cpm_data_fifo_full          ),                     // 1-bit output
   .overflow     (                            ),                     // 1-bit output
   .prog_empty   (                            ),                     // 1-bit output
   .prog_full    (                            ),                     // 1-bit output
   .rd_data_count(                            ),                     // RD_DATA_COUNT_WIDTH-bit output
   .rd_rst_busy  (                            ),                     // 1-bit output
   .sbiterr      (                            ),                     // 1-bit output
   .underflow    (                            ),                     // 1-bit output
   .wr_ack       (                            ),                     // 1-bit output
   .wr_data_count(                            ),                     // WR_DATA_COUNT_WIDTH-bit output
   .wr_rst_busy  (                            ),                     // 1-bit output
   .din          (cmp_store_data              ),                     // WRITE_DATA_WIDTH-bit input
   .injectdbiterr(1'b0                        ),                     // 1-bit input
   .injectsbiterr(1'b0                        ),                     // 1-bit input
   .rd_en        (cmp_fifo_rd_en              ),                     // 1-bit input
   .rst          (rst                         ),                     // 1-bit input
   .sleep        (1'b0                        ),                     // 1-bit input
   .wr_clk       (clk                         ),                     // 1-bit input
   .wr_en        (cmp_fifo_wr_en              )                      // 1-bit input
);
//==========================================================================
//------------------------data gen & data cmp-------------------------------
//==========================================================================
wire pat_drv0;
wire pat_drv1;

alpg_data_gen # (
  .FMT_NUM(FMT_NUM),
  .PE_DUT (PE_DUT )
)
drv0_data_gen_inst (
  .clk           (clk                  ),
  .rst           (rst                  ),
  .alpg_work_busy(alpg_work_busy       ),
  .alpg_fmt      (cfg_alpg_fmt_c0      ),
  .pattern_data  (pattern_we           ),
  .pat_a_clk     (pat_a_clk_d0         ),
  .pat_b_clk     (pat_b_clk_d0         ),
  .pat_c_clk     (pat_c_clk_d0         ),
  .pat_timing_dly0_bus(pat_timing_dly0_bus[2:0]),
  .pat_drv_en    ('d1                  ),
  .pat_dout      (pat_drv0             )
);

alpg_data_gen # (
  .FMT_NUM(FMT_NUM),
  .PE_DUT (PE_DUT )
)
drv1_data_gen_inst (
  .clk           (clk                  ),
  .rst           (rst                  ),
  .alpg_work_busy(alpg_work_busy       ),
  .alpg_fmt      (cfg_alpg_fmt_c1      ),
  .pattern_data  (pattern_ck           ),
  .pat_a_clk     (pat_a_clk_d1         ),
  .pat_b_clk     (pat_b_clk_d1         ),
  .pat_c_clk     (pat_c_clk_d1         ),
  .pat_timing_dly0_bus(pat_timing_dly0_bus[5:3]),
  .pat_drv_en    ('d1                  ),
  .pat_dout      (pat_drv1             )
);

assign pat_drv0_bus = {PE_DUT{pat_drv0}};
assign pat_drv1_bus = {PE_DUT{pat_drv1}};

wire pat_drv_en ;

reg drv_r = 'd0;

always @(posedge pat_drv_r) 
begin
  drv_r <= pattern_data_bus[0];
end

reg  pat_drv_f_d1 = 'd0;
wire pat_drv_f_r;

always @(posedge clk) 
begin
  pat_drv_f_d1 <= pat_drv_f;
end

assign pat_drv_f_r = pat_drv_f && (!pat_drv_f_d1);

reg drerz = 'd0;

always @(posedge pat_drv_r or posedge pat_drv_f_r) 
begin
  if(pat_drv_f_r)
  begin
    drerz <= 'd0;
  end
  else
  begin
    drerz <= pattern_data_bus[0];
  end
end

wire drerz_dly0;

assign drerz_dly0 = pattern_data_bus[0] && pat_drv_r && (!pat_drv_f);

//assign pat_drv_en = (cfg_alpg_fmt_d0[5:4] == 'd1) ? drv_r : (drv_r && (!drv_f));
//assign pat_drv_en = (cfg_alpg_fmt_d0[5:4] == 'd1) ? (pat_timing_dly0_bus[9] ? pattern_data_bus[0] : drv_r) : 
//                                                    (pat_timing_dly0_bus[9] ? (pattern_data_bus[0] && (!drv_f)) : (drv_r && (!drv_f)));
assign pat_drv_en = (cfg_alpg_fmt_d0[5:4] == 'd1) ? (pat_timing_dly0_bus[9] ? pattern_data_bus[0] : drv_r) : 
                                                    (pat_timing_dly0_bus[9] ? drerz_dly0 : drerz);

genvar i;  

wire pat_dio;

    alpg_data_gen # (
      .FMT_NUM(FMT_NUM),
      .PE_DUT (PE_DUT )
    )
    io_data_gen_inst (
      .clk           (clk                  ),
      .rst           (rst                  ),
      .alpg_work_busy(alpg_work_busy       ),
      .alpg_fmt      (cfg_alpg_fmt_d0      ),
      .pattern_data  (pattern_data_bus[0]  ),
      .pat_a_clk     (pat_a_clk_io         ),
      .pat_b_clk     (pat_b_clk_io         ),
      .pat_c_clk     (pat_c_clk_io         ),
      .pat_timing_dly0_bus(pat_timing_dly0_bus[8:6]),
      .pat_drv_en    (pat_drv_en           ),
      .pat_dout      (pat_dio       )
    );

assign pat_dio_bus = {PE_DUT{pat_dio}};

generate
  for (i = 0;i < 4 ;i = i + 1 ) 
  begin:u_data_cmp
    alpg_data_cmp # (
      .BYTE_DW    (BYTE_DW     ),
      .MOD_DW     (MOD_DW      ),
      .MSKTB_DW   (MSKTB_DW    ),
      .CMD_DW     (CMD_DW      ),
      .FBC_SUM_DW (FBC_SUM_DW  ),
      .DDR_DW     (DDR_DW      )
    )
    u_data_cmp_inst (
      .clk                 (clk                                           ),
      .rst                 (rst                                           ),
      .alpg_start          (alpg_start                                    ),
      .alpg_restart        (alpg_restart                                  ),
      .cfg_alpg_run_mod    (cfg_alpg_run_mod                              ),
      .cfg_alpg_msktb      (cfg_alpg_msktb                                ),
      .cfg_alpg_me         (cfg_alpg_me                                   ),
      .strb_pluse          (strb_pluse                                    ),
      .base_rate_clk       (base_rate_clk                                 ),
      .pat_data_parse_vld  (pat_data_parse_vld                            ),
      .d_reg               (d_reg_bus[(i+1)*BYTE_DW-1:i*BYTE_DW]          ),
      .pattern_cmd         (pattern_cmd                                   ),
      //.bit_reg             (bit_reg                                       ),
      .pattern_me          (pattern_me                                    ),
      .pattern_msktb       (pattern_msktb                                 ),
      .dum_data            (dum_data[(i+1)*BYTE_DW-1:i*BYTE_DW]           ),
      .dut_din             (dut_din[i]                                    ),
      .fbc_cnt_lock        (fbc_cnt_lock_bus[(i+1)*FBC_SUM_DW-1:i*FBC_SUM_DW] ),
      .fbc_cnt_lock_vld    (fbc_cnt_lock_vld_bus[i]                           ),
      .fsr_out_lock        (fsr_out_lock_bus[(i+1)*BYTE_DW-1:i*BYTE_DW]       ),
      .fsr_out_lock_vld    (fsr_out_lock_vld_bus[i]                           ),
      .cmp_rslt_md         (cmp_rslt[i]                                   ),
      .mflg_out            (mflg_bus[i]                                   ),
      .fbc_cnt             (fbc_cnt_bus[(i+1)*FBC_SUM_DW-1:i*FBC_SUM_DW]  ),
      .fsr_out             (fsr_out_bus[(i+1)*BYTE_DW-1:i*BYTE_DW]        )
    );
  end
endgenerate

assign mflg_reg = &mflg_bus;



endmodule
