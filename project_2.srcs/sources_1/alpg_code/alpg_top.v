`timescale 1ns / 1ps
`define SIM
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-09-15
// Module Name           : alpg_top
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
module alpg_top
#(
     parameter GT_LANE    = 4  ,
     parameter CFG_NUM_DW = 9  ,
     parameter PE_DUT     = 16
) 
(
  input                   fpga_clk_p     ,   
  input                   fpga_clk_n     ,
  input                   gt_usrclk      ,
`ifdef SIM
  // Simulation-only inputs to drive internal RX path (avoids hierarchical force)
  // Use fixed/wider widths here to avoid referencing internal localparams in port list
  input  [511:0] sim_ddr_gt_rx_data,
  input  [31:0]  sim_ddr_gt_rx_data_vld,
  input           sim_rx_data_sof,
  input           sim_rx_data_eof,
  // Simulation-only cfg inputs
  input  [31:0]  sim_gtx_cfg_addr,
  input  [31:0]  sim_gtx_cfg_data,
  input           sim_gtx_cfg_vld,
`endif
    //PE IO
    input  [PE_DUT-1:0]     dut_din        ,
    output [PE_DUT-1:0]     pat_drv0_bus   ,
    output [PE_DUT-1:0]     pat_drv1_bus   ,
    output [PE_DUT-1:0]     pat_dio_bus    ,

    //gpio  
    (*mark_debug="true"*)(*keep="true"*)input                   tx_pck_suspend ,
    (*mark_debug="true"*)(*keep="true"*)output                  rx_pck_suspend ,
    (*mark_debug="true"*)(*keep="true"*)output                  gtp_rst_done   ,
    (*mark_debug="true"*)(*keep="true"*)input                   gtx_rst_done   ,
    input  [CFG_NUM_DW-1:0] cfg_num_rx     ,
    output                  alpg_dps_start ,
    output [3:0]            alpg_dps_type  ,
    input                   zynq_dps_busy  ,
    output                  dps_run_en     ,
    output                  alpg_rdy       
    
);
    
//assign gpio_test = {50{1'b0}};

assign rx_pck_suspend = 'd0;
assign alpg_rdy       = 'd0;

localparam  DDR_AW         = 18   ;
localparam  DDR_DW         = 32   ;
localparam  DATA_WIDTH     = 256  ; 
localparam  TIMING_DW      = 22   ;

//Ports
wire                sys_clk           ;
wire                sys_rst           ;
wire                alpg_start        ;
wire                alpg_done         ;
wire                pat_data_parse_vld;
wire[TIMING_DW-1:0] pattern_data_rate ;
wire[TIMING_DW-1:0] pattern_a_clk_drv0;
wire[TIMING_DW-1:0] pattern_b_clk_drv0;
wire[TIMING_DW-1:0] pattern_c_clk_drv0;
wire[TIMING_DW-1:0] pattern_a_clk_drv1;
wire[TIMING_DW-1:0] pattern_b_clk_drv1;
wire[TIMING_DW-1:0] pattern_c_clk_drv1;
wire[TIMING_DW-1:0] pattern_a_clk_io  ;
wire[TIMING_DW-1:0] pattern_b_clk_io  ;
wire[TIMING_DW-1:0] pattern_c_clk_io  ;
wire[TIMING_DW-1:0] pattern_drv_r     ;
wire[TIMING_DW-1:0] pattern_drv_f     ;
wire[TIMING_DW-1:0] pattern_strb      ;
wire                base_rate_clk     ;
wire                strb_pluse        ;
wire                pat_a_clk_d0      ;
wire                pat_b_clk_d0      ;
wire                pat_c_clk_d0      ;
wire                pat_a_clk_d1      ;
wire                pat_b_clk_d1      ;
wire                pat_c_clk_d1      ;
wire                pat_a_clk_io      ;
wire                pat_b_clk_io      ;
wire                pat_c_clk_io      ;
wire                pat_drv_r         ;
wire                pat_drv_f         ;
wire                fpga_clk          ;
wire                mig_ref_clk       ;
wire                gt_sys_clk        ;
wire [10:0]         pat_timing_dly0_bus;
wire               alpg_restart       ;
//(*mark_debug = "true"*)(*keep = "true"*)reg [49:0] test_gpio_d1 = 'd0;

//always @(posedge sys_clk)
//begin
//  test_gpio_d1 <= gpio_test;
//end

alpg_clk_core # (
  .TIMING_DW(TIMING_DW)
)
alpg_clk_core_inst (
  .fpga_clkn         (fpga_clk_n        ),
  .fpga_clkp         (fpga_clk_p        ),
  .sys_clk           (sys_clk           ),
  .sys_rst           (sys_rst           ),
  .alpg_start        (alpg_start || alpg_restart        ),
  .alpg_done         (alpg_done         ),
  .pat_data_parse_vld(pat_data_parse_vld),
  .pattern_data_rate (pattern_data_rate ),
  .pattern_a_clk_drv0(pattern_a_clk_drv0),
  .pattern_b_clk_drv0(pattern_b_clk_drv0),
  .pattern_c_clk_drv0(pattern_c_clk_drv0),
  .pattern_a_clk_drv1(pattern_a_clk_drv1),
  .pattern_b_clk_drv1(pattern_b_clk_drv1),
  .pattern_c_clk_drv1(pattern_c_clk_drv1),
  .pattern_a_clk_io  (pattern_a_clk_io  ),
  .pattern_b_clk_io  (pattern_b_clk_io  ),
  .pattern_c_clk_io  (pattern_c_clk_io  ),
  .pattern_drv_r     (pattern_drv_r     ),
  .pattern_drv_f     (pattern_drv_f     ),
  .pattern_strb      (pattern_strb      ),
  .base_rate_clk     (base_rate_clk     ),
  .strb_pluse        (strb_pluse        ),
  .pat_a_clk_d0      (pat_a_clk_d0      ),
  .pat_b_clk_d0      (pat_b_clk_d0      ),
  .pat_c_clk_d0      (pat_c_clk_d0      ),
  .pat_a_clk_d1      (pat_a_clk_d1      ),
  .pat_b_clk_d1      (pat_b_clk_d1      ),
  .pat_c_clk_d1      (pat_c_clk_d1      ),
  .pat_a_clk_io      (pat_a_clk_io      ),
  .pat_b_clk_io      (pat_b_clk_io      ),
  .pat_c_clk_io      (pat_c_clk_io      ),
  .pat_drv_r         (pat_drv_r         ),
  .pat_drv_f         (pat_drv_f         ),
  .pat_timing_dly0_bus(pat_timing_dly0_bus),
  .fpga_clk          (fpga_clk          ),
  .mig_ref_clk       (mig_ref_clk       ),
  .gt_sys_clk        (gt_sys_clk        )
);


  // Parameters
  localparam  GT_LANE_DW  = 32;
  localparam  DATA_NUM_DW = 32;
  localparam  GT_DFX_DW   = 4 ;
  //Ports
//  wire                          gt_usrclk      ;
  wire [GT_LANE/2-1:0]          tx_pck_start   ;
  wire                          tx_pck_done    ;
  wire [DATA_NUM_DW-1:0]        cfg_tx_data_num;
  wire [GT_LANE*GT_LANE_DW-1:0] tx_data_bus    ;
  wire [GT_LANE-1:0]            tx_data_vld_bus;
  wire                          rx_cfg_sof     ;
  wire                          rx_cfg_eof     ;
  wire                          rx_data_sof    ;
  wire                          rx_data_eof    ;
  wire [DATA_NUM_DW-1:0]        cfg_rx_data_num;
  wire [GT_LANE*GT_LANE_DW-1:0] rx_data_bus    ;
  wire [GT_LANE-1:0]            rx_data_vld_bus;
  wire [GT_LANE*GT_DFX_DW-1:0]  dfx_rx_err_bus ;
  wire [DATA_NUM_DW-1:0]        cfg_num_tx     ;
  wire                          alpg_rd_start  ;
  wire                          alpg_cfg_send_start;
  wire [DATA_NUM_DW-1:0]        cfg_alpg_data_num  ;

  wire gt_rst;

assign tx_pck_start = {alpg_rd_start,alpg_cfg_send_start};




// Parameters
localparam  CFG_AW            = 32         ;
localparam  CFG_DW            = 32         ;
localparam  DATA_TYPE_DW      = 2          ;
localparam  MEM_COPR_DW       = 2          ;
localparam  PC_DW             = 14         ;
//localparam  FBC_SUM_DW        = PC_DW + 3  ;
localparam  FBC_SUM_DW        = 24  ;
localparam  DUT_NUM           = 16         ;
localparam  MOD_DW            = 2          ;
localparam  MSKTB_DW          = 8          ;
localparam  X_AW              = 15         ;
localparam  Y_AW              = 13         ;
localparam  Z_AW              = 11         ;
localparam  TP_DW             = 32         ;
localparam  MSTA_DW           = 23         ;
localparam  PSTA_DW           = 22         ;
localparam  AS_NUM            = 8          ;
localparam  FMT_NUM           = 10         ;
localparam  INDX_DW           = 33         ;
localparam  REG_NUM0          = 8          ;
localparam  REG_NUM1          = 16         ;
localparam  REG_NUM2          = 32         ;
localparam  REG_DW            = 32         ;
localparam  RATE_DW           = 22         ;
localparam  AS_DW             = 24         ;
localparam  AFM_DW            = 24         ;
localparam  AFM_NUM           = 6          ;
//Ports
wire                          alpg_work_busy     ;
//wire                          alpg_cfg_send_start;
wire                          gt_clk             ;
wire [CFG_AW-1:0]             gtx_cfg_addr       ;
wire [CFG_DW-1:0]             gtx_cfg_data       ;
wire                          gtx_cfg_vld        ;
wire [CFG_AW-1:0]             gtp_cfg_addr       ;
wire [CFG_DW-1:0]             gtp_cfg_data       ;
wire                          alpg_wr_start      ;
//wire                          alpg_rd_start      ;
wire                          alpg_mem_rst       ;
wire                          alpg_mem_copy      ;
wire                          alpg_stop          ;
wire [DDR_AW-1:0]             cfg_alpg_base_addr ;
//wire [DATA_NUM_DW-1:0]        cfg_alpg_data_num  ;
wire [DATA_TYPE_DW-1:0]       cfg_alpg_data_type ;
wire [MEM_COPR_DW-1:0]        cfg_alpg_mem_copr  ;
wire [DDR_AW-1:0]             cfg_alpg_addr_d0   ;
wire [DDR_AW-1:0]             cfg_alpg_addr_d1   ;
wire [DDR_AW-1:0]             cfg_alpg_addr_p    ;
wire [DATA_NUM_DW-1:0]        cfg_alpg_mem_size  ;
wire [PC_DW-1:0]              alpg_start_pc      ;
wire [MOD_DW-1:0]             cfg_alpg_run_mod   ;
wire [MOD_DW-1:0]             cfg_alpg_idx_mod   ;
wire [MSKTB_DW-1:0]           cfg_alpg_msktb     ;
wire [X_AW-1:0]               cfg_alpg_x         ;
wire [Y_AW-1:0]               cfg_alpg_y         ;
wire [Z_AW-1:0]               cfg_alpg_z         ;
wire [X_AW-1:0]               cfg_alpg_x_max     ;
wire [Y_AW-1:0]               cfg_alpg_y_max     ;
wire [Z_AW-1:0]               cfg_alpg_z_max     ;
wire [TP_DW-1:0]              cfg_alpg_tp        ;
wire [REG_NUM2-1:0]           cfg_alpg_cflg      ;
wire                          cfg_alpg_me        ;
wire [PSTA_DW-1:0]            cfg_alpg_psta      ;
wire [MSTA_DW-1:0]            cfg_alpg_msta      ;
wire [INDX_DW*REG_NUM1-1:0]   cfg_alpg_indx_bus  ;
wire [TP_DW*REG_NUM2-1:0]     cfg_alpg_tph_bus   ;
wire [TP_DW*REG_NUM1-1:0]     cfg_alpg_dreg_bus  ;
wire [MSTA_DW*REG_NUM0-1:0]   cfg_alpg_qreg_bus  ;
wire [PSTA_DW*REG_NUM0-1:0]   cfg_alpg_preg_bus  ;
wire [AS_DW*REG_NUM0-1:0]     cfg_alpg_ash_bus   ;
wire [AS_DW*REG_NUM0-1:0]     cfg_alpg_asl_bus   ;
wire [PC_DW-1:0]              cfg_alpg_bar       ;
wire [FMT_NUM-1:0]            cfg_alpg_fmt_c0    ;
wire [FMT_NUM-1:0]            cfg_alpg_fmt_c1    ;
wire [FMT_NUM-1:0]            cfg_alpg_fmt_d0    ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_rate_bus  ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk1_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk2_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk3_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk1_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk2_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk3_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk1_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk2_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk3_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_dre_r_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_dre_f_bus ;
wire [RATE_DW*REG_NUM0-1:0]   cfg_alpg_strb_bus  ;
wire [AFM_DW*AFM_NUM-1:0]     cfg_alpg_afm_bus   ;
wire [PC_DW-1:0]              alpg_end_pc        ;
wire [FBC_SUM_DW*DUT_NUM-1:0] alpg_fbc_dut_bus   ;
wire                          alpg_fsr           ;
wire                          alpg_mflg          ;
wire [3:0]                    cmp_rslt           ;
wire [3:0]                    mflg_bus           ;
wire [4*FBC_SUM_DW-1:0]       fbc_cnt_bus        ;
wire                          pat_reg_rd_done    ;
wire                          send_cfg_done      ;
wire [REG_DW-1:0]             pattern_reg_data   ;
wire                          pattern_reg_data_vld;

//fake data for test
wire fack_stop;
reg fack_stop_d1 = 'd0;
wire fack_stop_r;

//vio_1 u_vio_top (
//  .clk(sys_clk),                // input wire clk
//  .probe_out0(fack_stop),  // output wire [0 : 0] probe_out0
//  .probe_out1(gt_rst)  // output wire [0 : 0] probe_out1
//);

always @(posedge sys_clk) 
begin
  fack_stop_d1 <= fack_stop;
end

assign fack_stop_r = fack_stop && (!fack_stop_d1);

alpg_cfg_core # (
  .CFG_AW        (CFG_AW         ),
  .CFG_DW        (CFG_DW         ),
  .DATA_NUM_DW   (DATA_NUM_DW    ),
  .DDR_AW        (DDR_AW         ),
  .DATA_TYPE_DW  (DATA_TYPE_DW   ),
  .MEM_COPR_DW   (MEM_COPR_DW    ),
  .PC_DW         (PC_DW          ),
  .FBC_SUM_DW    (FBC_SUM_DW     ),
  .DUT_NUM       (DUT_NUM        ),
  .MOD_DW        (MOD_DW         ),
  .MSKTB_DW      (MSKTB_DW       ),
  .X_AW          (X_AW           ),
  .Y_AW          (Y_AW           ),
  .Z_AW          (Z_AW           ),
  .TP_DW         (TP_DW          ),
  .MSTA_DW       (MSTA_DW        ),
  .PSTA_DW       (PSTA_DW        ),
  .AS_NUM        (AS_NUM         ),
  .FMT_NUM       (FMT_NUM        ),
  .INDX_DW       (INDX_DW        ),
  .REG_NUM0      (REG_NUM0       ),
  .REG_NUM1      (REG_NUM1       ),
  .REG_NUM2      (REG_NUM2       ),
  .REG_DW        (REG_DW         ),
  .RATE_DW       (RATE_DW        ),
  .AS_DW         (AS_DW          ),
  .AFM_DW        (AFM_DW         ),
  .AFM_NUM       (AFM_NUM        )
)
alpg_cfg_core_inst (
  .clk                   (sys_clk                    ),
  .rst                   (sys_rst                    ),
  .alpg_done             (alpg_done                  ),
  .pat_reg_rd_done       (pat_reg_rd_done            ),
  .send_cfg_done         (send_cfg_done              ),
  .alpg_work_busy        (alpg_work_busy             ),
  .alpg_cfg_send_start   (alpg_cfg_send_start        ),
  .gt_clk                (gt_usrclk                  ),
  .gtx_cfg_addr          (gtx_cfg_addr               ),
  .gtx_cfg_data          (gtx_cfg_data               ),
  .gtx_cfg_vld           (gtx_cfg_vld                ),
  .gtp_cfg_addr          (gtp_cfg_addr               ),
  .gtp_cfg_data          (gtp_cfg_data               ),
  .gtp_cfg_vld           (gtp_cfg_vld                ),
  .alpg_wr_start         (alpg_wr_start              ),
  .alpg_rd_start         (alpg_rd_start              ),
  .alpg_mem_rst          (alpg_mem_rst               ),
  .alpg_mem_copy         (alpg_mem_copy              ),
  .alpg_start            (alpg_start                 ),
  .alpg_restart          (alpg_restart               ),
  .alpg_stop             (alpg_stop                  ),
  .cfg_alpg_base_addr    (cfg_alpg_base_addr         ),
  .cfg_alpg_data_num     (cfg_alpg_data_num          ),
  .cfg_alpg_data_type    (cfg_alpg_data_type         ),
  .cfg_alpg_mem_copr     (cfg_alpg_mem_copr          ),
  .cfg_alpg_addr_d0      (cfg_alpg_addr_d0           ),
  .cfg_alpg_addr_d1      (cfg_alpg_addr_d1           ),
  .cfg_alpg_addr_p       (cfg_alpg_addr_p            ),
  .cfg_alpg_mem_size     (cfg_alpg_mem_size          ),
  .alpg_start_pc         (alpg_start_pc              ),
  .cfg_alpg_run_mod      (cfg_alpg_run_mod           ),
  .cfg_alpg_idx_mod      (cfg_alpg_idx_mod           ),
  .cfg_alpg_msktb        (cfg_alpg_msktb             ),
  .cfg_alpg_x            (cfg_alpg_x                 ),
  .cfg_alpg_y            (cfg_alpg_y                 ),
  .cfg_alpg_z            (cfg_alpg_z                 ),
  .cfg_alpg_x_max        (cfg_alpg_x_max             ),
  .cfg_alpg_y_max        (cfg_alpg_y_max             ),
  .cfg_alpg_z_max        (cfg_alpg_z_max             ),
  .cfg_alpg_tp           (cfg_alpg_tp                ),
  .cfg_alpg_cflg         (cfg_alpg_cflg              ),
  .cfg_alpg_me           (cfg_alpg_me                ),
  .cfg_alpg_psta         (cfg_alpg_psta              ),
  .cfg_alpg_msta         (cfg_alpg_msta              ),
  .cfg_alpg_indx_bus     (cfg_alpg_indx_bus          ),
  .cfg_alpg_tph_bus      (cfg_alpg_tph_bus           ),
  .cfg_alpg_dreg_bus     (cfg_alpg_dreg_bus          ),
  .cfg_alpg_qreg_bus     (cfg_alpg_qreg_bus          ),
  .cfg_alpg_preg_bus     (cfg_alpg_preg_bus          ),
  .cfg_alpg_ash_bus      (cfg_alpg_ash_bus           ),
  .cfg_alpg_asl_bus      (cfg_alpg_asl_bus           ),
  .cfg_alpg_bar          (cfg_alpg_bar               ),
  .cfg_alpg_fmt_c0       (cfg_alpg_fmt_c0            ),
  .cfg_alpg_fmt_c1       (cfg_alpg_fmt_c1            ),
  .cfg_alpg_fmt_d0       (cfg_alpg_fmt_d0            ),
  .cfg_alpg_rate_bus     (cfg_alpg_rate_bus          ),
  .cfg_alpg_aclk1_bus    (cfg_alpg_aclk1_bus         ),
  .cfg_alpg_aclk2_bus    (cfg_alpg_aclk2_bus         ),
  .cfg_alpg_aclk3_bus    (cfg_alpg_aclk3_bus         ),
  .cfg_alpg_bclk1_bus    (cfg_alpg_bclk1_bus         ),
  .cfg_alpg_bclk2_bus    (cfg_alpg_bclk2_bus         ),
  .cfg_alpg_bclk3_bus    (cfg_alpg_bclk3_bus         ),
  .cfg_alpg_cclk1_bus    (cfg_alpg_cclk1_bus         ),
  .cfg_alpg_cclk2_bus    (cfg_alpg_cclk2_bus         ),
  .cfg_alpg_cclk3_bus    (cfg_alpg_cclk3_bus         ),
  .cfg_alpg_dre_r_bus    (cfg_alpg_dre_r_bus         ),
  .cfg_alpg_dre_f_bus    (cfg_alpg_dre_f_bus         ),
  .cfg_alpg_strb_bus     (cfg_alpg_strb_bus          ),
  .cfg_alpg_afm_bus      (cfg_alpg_afm_bus           ),
  .pattern_reg_data      (pattern_reg_data           ),
  .pattern_reg_data_vld  (pattern_reg_data_vld       ),
  .alpg_end_pc           (alpg_end_pc                ),
  .alpg_stop_type        (alpg_stop_type             ),
  .alpg_fbc_dut_bus      (alpg_fbc_dut_bus           ),
  .alpg_fsr              ({12'd1,cmp_rslt}                  ),
  .alpg_mflg             ({12'd1,mflg_bus}                  )
);

assign alpg_fbc_dut_bus = {204'd0,fbc_cnt_bus};

`ifdef SIM
assign gtx_cfg_addr = sim_gtx_cfg_addr;
assign gtx_cfg_data = sim_gtx_cfg_data;
assign gtx_cfg_vld  = sim_gtx_cfg_vld;
`else
assign gtx_cfg_addr = rx_data_bus[GT_LANE_DW-1:0]            ;  
assign gtx_cfg_data = rx_data_bus[2*GT_LANE_DW-1:GT_LANE_DW] ; 
assign gtx_cfg_vld  = rx_data_vld_bus[0]                     ;
`endif
assign tx_data_bus[GT_LANE_DW-1:0]            = gtp_cfg_addr ;
assign tx_data_bus[2*GT_LANE_DW-1:GT_LANE_DW] = gtp_cfg_data ;
assign tx_data_vld_bus[GT_LANE/2-1:0]         = {2{gtp_cfg_vld}};

localparam  CMD_DW = 4;
localparam  MUX_DW = 4;
localparam  OPR_DW = 3;
localparam  AS_MAP_DW = 24;
localparam  BYTE_DW = 8;
localparam  REG_NUM = 3;
localparam  REG_SEL_DW = 7;

wire                ui_clk              ;
wire [DDR_DW-1:0]   ddr_wr_data         ;
wire                ddr_wr_data_vld     ;
wire [DDR_AW-1:0]   ddr_wr_addr         ;
wire                ddr_wr_addr_vld     ;
wire                ddr_wr_addr_vld_last;
wire                ddr_rd_fifo_full    ;
wire                ddr_wr_done         ;
wire [DDR_AW-1:0]   ddr_rd_addr         ;
wire                ddr_rd_addr_vld     ;
wire                ddr_rd_addr_vld_last;
wire                ddr_task_rdy        ;
wire [DDR_DW-1:0]   ddr_rd_data         ;
wire                ddr_rd_data_vld     ;
wire                ddr_rd_done         ;
//wire                alpg_dps_start          ;
wire                mflg_reg                ;
wire                pat_wr_req              ;
wire [DDR_AW-1:0]   pat_wr_ddr_addr         ;
wire                pat_wr_ddr_addr_vld     ;
wire                pat_wr_ddr_addr_vld_last;
wire [DDR_DW-1:0]   pat_wr_ddr_data         ;
wire                pat_wr_ddr_data_vld     ;
wire                ck_out                  ;
wire                we_out                  ;
wire [CMD_DW-1:0]   pattern_cmd             ;
wire                pattern_me              ;
wire [MSKTB_DW-1:0] pattern_msktb           ;
wire [BYTE_DW-1:0]  d_cmp_reg               ;
wire                pattern_dio             ;
wire                dfx_pattern_func        ;
wire [MSTA_DW-1:0]  msta_reg                ;
wire [PSTA_DW-1:0]  psta_reg                ;
wire                bit_reg                 ;

wire [(GT_LANE/2)*GT_LANE_DW-1:0]  ddr_gt_tx_data    ;
wire [GT_LANE/2-1:0]               ddr_gt_tx_data_vld;
wire [(GT_LANE/2)*GT_LANE_DW-1:0]  ddr_gt_rx_data    ;
wire [GT_LANE/2-1:0]               ddr_gt_rx_data_vld;

assign tx_data_bus[GT_LANE*GT_LANE_DW-1:(GT_LANE/2)*GT_LANE_DW] = ddr_gt_tx_data;
assign tx_data_vld_bus[GT_LANE-1:GT_LANE/2] = ddr_gt_tx_data_vld;
`ifdef SIM
assign ddr_gt_rx_data = sim_ddr_gt_rx_data;
assign ddr_gt_rx_data_vld = sim_ddr_gt_rx_data_vld;
assign rx_data_sof = sim_rx_data_sof;
assign rx_data_eof = sim_rx_data_eof;
`else
assign ddr_gt_rx_data = rx_data_bus[GT_LANE*GT_LANE_DW-1:(GT_LANE/2)*GT_LANE_DW];
assign ddr_gt_rx_data_vld = rx_data_vld_bus[GT_LANE-1:GT_LANE/2];
`endif

alpg_ctrl_core # (
  .GT_LANE_DW    (GT_LANE_DW     ),
  .GT_DATA_LANE  (GT_LANE/2      ),
  .DATA_NUM_DW   (DATA_NUM_DW    ),
  .MEM_COPR_DW   (MEM_COPR_DW    ),
  .PC_DW         (PC_DW          ),
  .DATA_TYPE_DW  (DATA_TYPE_DW   ),
  .IDX_DW        (INDX_DW        ),
  .FMT_NUM       (FMT_NUM        ),
  .TREG_NUM      (REG_NUM0       ),
  .RATE_DW       (RATE_DW        ),
  .TIMING_DW     (TIMING_DW      ),
  .CMD_DW        (CMD_DW         ),
  .MUX_DW        (MUX_DW         ),
  .OPR_DW        (OPR_DW         ),
  .MSKTB_DW      (MSKTB_DW       ),
  .X_AW          (X_AW           ),
  .Y_AW          (Y_AW           ),
  .Z_AW          (Z_AW           ),
  .TP_DW         (TP_DW          ),
  .MSTA_DW       (MSTA_DW        ),
  .PSTA_DW       (PSTA_DW        ),
  .AS_MAP_DW     (AS_MAP_DW      ),
  .DDR_DW        (DDR_DW         ),
  .DDR_AW        (DDR_AW         ),
  .BYTE_DW       (BYTE_DW        ),
  .REG_NUM0      (REG_NUM0       ),
  .REG_NUM1      (REG_NUM1       ),
  .REG_NUM2      (REG_NUM2       ),
  .REG_NUM       (REG_NUM        ),
  .REG_SEL_DW    (REG_SEL_DW     ),
  .REG_DW        (REG_DW         )
)
alpg_ctrl_core_inst (
  .clk                     (sys_clk                 ),
  .rst                     (sys_rst                 ),
  .gt_clk                  (gt_usrclk               ),
  .alpg_start              (alpg_start              ),
  .alpg_restart            (alpg_restart            ),
  .alpg_stop               (alpg_stop               ),
  .alpg_work_busy          (alpg_work_busy          ),
  .alpg_done               (alpg_done               ),
  .send_cfg_done           (send_cfg_done           ),
  .pat_reg_rd_done         (pat_reg_rd_done         ),
  .alpg_wr_start           (alpg_wr_start           ),
  .alpg_rd_start           (alpg_rd_start           ),
  .alpg_mem_rst            (alpg_mem_rst            ),
  .alpg_mem_copy           (alpg_mem_copy           ),
  .cfg_alpg_data_type      (cfg_alpg_data_type      ),
  .cfg_alpg_start_pc       (alpg_start_pc           ),
  .alpg_end_pc             (alpg_end_pc             ),
  .alpg_stop_type          (alpg_stop_type          ),
  .cfg_alpg_cflg           (cfg_alpg_cflg           ),
  .cfg_alpg_indx_bus       (cfg_alpg_indx_bus       ),
  .cfg_alpg_bar_pc         (cfg_alpg_bar            ),
  .cfg_alpg_fmt_c0         (cfg_alpg_fmt_c0         ),
  .cfg_alpg_fmt_c1         (cfg_alpg_fmt_c1         ),
  .cfg_alpg_fmt_d0         (cfg_alpg_fmt_d0         ),
  .cfg_alpg_rate_bus       (cfg_alpg_rate_bus       ),
  .cfg_alpg_aclk1_bus      (cfg_alpg_aclk1_bus      ),
  .cfg_alpg_cclk1_bus      (cfg_alpg_cclk1_bus      ),
  .cfg_alpg_bclk1_bus      (cfg_alpg_bclk1_bus      ),
  .cfg_alpg_aclk2_bus      (cfg_alpg_aclk2_bus      ),
  .cfg_alpg_bclk2_bus      (cfg_alpg_bclk2_bus      ),
  .cfg_alpg_cclk2_bus      (cfg_alpg_cclk2_bus      ),
  .cfg_alpg_aclk3_bus      (cfg_alpg_aclk3_bus      ),
  .cfg_alpg_bclk3_bus      (cfg_alpg_bclk3_bus      ),
  .cfg_alpg_cclk3_bus      (cfg_alpg_cclk3_bus      ),
  .cfg_alpg_dre_r_bus      (cfg_alpg_dre_r_bus      ),
  .cfg_alpg_dre_f_bus      (cfg_alpg_dre_f_bus      ),
  .cfg_alpg_strb_bus       (cfg_alpg_strb_bus       ),
  .cfg_alpg_msktb          (cfg_alpg_msktb          ),
  .cfg_alpg_x              (cfg_alpg_x              ),
  .cfg_alpg_y              (cfg_alpg_y              ),
  .cfg_alpg_z              (cfg_alpg_z              ),
  .cfg_alpg_tp             (cfg_alpg_tp             ),
  .cfg_alpg_me             (cfg_alpg_me             ),
  .cfg_alpg_psta           (cfg_alpg_psta           ),
  .cfg_alpg_msta           (cfg_alpg_msta           ),
  .cfg_alpg_tph_bus        (cfg_alpg_tph_bus        ),
  .cfg_alpg_dreg_bus       (cfg_alpg_dreg_bus       ),
  .cfg_alpg_qreg_bus       (cfg_alpg_qreg_bus       ),
  .cfg_alpg_preg_bus       (cfg_alpg_preg_bus       ),
  .cfg_alpg_ash_bus        (cfg_alpg_ash_bus        ),
  .cfg_alpg_asl_bus        (cfg_alpg_asl_bus        ),
  .cfg_alpg_mem_copr       (cfg_alpg_mem_copr       ),
  .cfg_alpg_addr_d0        (cfg_alpg_addr_d0        ),
  .cfg_alpg_addr_d1        (cfg_alpg_addr_d1        ),
  .cfg_alpg_addr_p         (cfg_alpg_addr_p         ),
  .cfg_alpg_mem_size       (cfg_alpg_mem_size       ),
  .cfg_alpg_base_addr      (cfg_alpg_base_addr      ),
  .cfg_alpg_data_num       (cfg_alpg_data_num       ),
  .pattern_reg_data        (pattern_reg_data        ),
  .pattern_reg_data_vld    (pattern_reg_data_vld    ),
  .rx_data_sof             (rx_data_sof             ),
  .rx_data_eof             (rx_data_eof             ),
  .rx_data_bus             (ddr_gt_rx_data          ),
  .rx_data_vld_bus         (ddr_gt_rx_data_vld      ),
  .tx_data_bus             (ddr_gt_tx_data          ),
  .tx_data_vld_bus         (ddr_gt_tx_data_vld      ),
  .ui_clk                  (ui_clk                  ),
  .ddr_wr_data             (ddr_wr_data             ),
  .ddr_wr_data_vld         (ddr_wr_data_vld         ),
  .ddr_wr_addr             (ddr_wr_addr             ),
  .ddr_wr_addr_vld         (ddr_wr_addr_vld         ),
  .ddr_wr_addr_vld_last    (ddr_wr_addr_vld_last    ),
  .ddr_rd_fifo_full        (ddr_rd_fifo_full        ),
  .ddr_wr_done             (ddr_wr_done             ),
  .ddr_rd_addr             (ddr_rd_addr             ),
  .ddr_rd_addr_vld         (ddr_rd_addr_vld         ),
  .ddr_rd_addr_vld_last    (ddr_rd_addr_vld_last    ),
  .ddr_task_rdy            (ddr_task_rdy            ),
  .ddr_rd_data             (ddr_rd_data             ),
  .ddr_rd_data_vld         (ddr_rd_data_vld         ),
  .ddr_rd_done             (ddr_rd_done             ),
  .alpg_dps_start          (alpg_dps_start          ),
  .alpg_dps_type           (alpg_dps_type           ),
  .zynq_dps_busy           (zynq_dps_busy           ),
  .dps_run_en              (dps_run_en              ),
  .base_rate_clk           (base_rate_clk           ),
  .pat_data_parse_vld      (pat_data_parse_vld      ),
  .pattern_data_rate       (pattern_data_rate       ),
  .pattern_a_clk_drv0      (pattern_a_clk_drv0      ),
  .pattern_b_clk_drv0      (pattern_b_clk_drv0      ),
  .pattern_c_clk_drv0      (pattern_c_clk_drv0      ),
  .pattern_a_clk_drv1      (pattern_a_clk_drv1      ),
  .pattern_b_clk_drv1      (pattern_b_clk_drv1      ),
  .pattern_c_clk_drv1      (pattern_c_clk_drv1      ),
  .pattern_a_clk_io        (pattern_a_clk_io        ),
  .pattern_b_clk_io        (pattern_b_clk_io        ),
  .pattern_c_clk_io        (pattern_c_clk_io        ),
  .pattern_drv_r           (pattern_drv_r           ),
  .pattern_drv_f           (pattern_drv_f           ),
  .pattern_strb            (pattern_strb            ),
  .mflg_reg                (mflg_reg                ),
  .msta_reg                (msta_reg                ),
  .psta_reg                (psta_reg                ),
  .pat_wr_req              (pat_wr_req              ),
  .pat_wr_ddr_addr         (pat_wr_ddr_addr         ),
  .pat_wr_ddr_addr_vld     (pat_wr_ddr_addr_vld     ),
  .pat_wr_ddr_addr_vld_last(pat_wr_ddr_addr_vld_last),
  .pat_wr_ddr_data         (pat_wr_ddr_data         ),
  .pat_wr_ddr_data_vld     (pat_wr_ddr_data_vld     ),
  .ck_out                  (ck_out                  ),
  .we_out                  (we_out                  ),
  .pattern_cmd             (pattern_cmd             ),
  .pattern_me              (pattern_me              ),
  .pattern_msktb           (pattern_msktb           ),
  .d_cmp_reg               (d_cmp_reg               ),
  .pattern_dio             (pattern_dio             ),
  .bit_reg                 (bit_reg                 ),
  .dfx_pattern_func        (dfx_pattern_func        )
);


wire [PE_DUT-1:0] pattern_data_bus;
wire [BYTE_DW*PE_DUT-1:0] d_reg_bus;
wire [4*DDR_DW-1:0] dum_data;

assign pattern_data_bus = {PE_DUT{pattern_dio}};
assign d_reg_bus        = {PE_DUT{d_cmp_reg}};

alpg_pat_core # (
  .FMT_NUM   (FMT_NUM   ),
  .PE_DUT    (PE_DUT    ),
  .BYTE_DW   (BYTE_DW   ),
  .MOD_DW    (MOD_DW    ),
  .MSKTB_DW  (MSKTB_DW  ),
  .CMD_DW    (CMD_DW    ),
  .FBC_SUM_DW(FBC_SUM_DW),
  .DDR_AW    (DDR_AW    ),
  .DDR_DW    (DDR_DW    )
)
alpg_pat_core_inst (
  .clk                     (sys_clk                 ),
  .rst                     (sys_rst                 ),
  .alpg_start              (alpg_start              ),
  .alpg_restart            (alpg_restart            ),
  .alpg_work_busy          (alpg_work_busy          ),
  .alpg_done               (alpg_done               ),
  .cfg_alpg_fmt_c0         (cfg_alpg_fmt_c0         ),
  .cfg_alpg_fmt_c1         (cfg_alpg_fmt_c1         ),
  .cfg_alpg_fmt_d0         (cfg_alpg_fmt_d0         ),
  .cfg_alpg_run_mod        (cfg_alpg_run_mod        ),
  .cfg_alpg_msktb          (cfg_alpg_msktb          ),
  .cfg_alpg_me             (cfg_alpg_me             ),
  .pattern_data_bus        (pattern_data_bus        ),
  .pattern_we              (we_out                  ),
  .pattern_ck              (ck_out                  ),
  .pat_data_parse_vld      (pat_data_parse_vld      ),
  .d_reg_bus               (d_reg_bus               ),
  .pattern_cmd             (pattern_cmd             ),
  .bit_reg                 (bit_reg                 ),
  .pattern_me              (pattern_me              ),
  .pattern_msktb           (pattern_msktb           ),
  .mflg_reg                (mflg_reg                ),
  .dum_data                (dum_data                ),
  .base_rate_clk           (base_rate_clk           ),
  .strb_pluse              (strb_pluse              ),
  .pat_a_clk_d0            (pat_a_clk_d0            ),
  .pat_b_clk_d0            (pat_b_clk_d0            ),
  .pat_c_clk_d0            (pat_c_clk_d0            ),
  .pat_a_clk_d1            (pat_a_clk_d1            ),
  .pat_b_clk_d1            (pat_b_clk_d1            ),
  .pat_c_clk_d1            (pat_c_clk_d1            ),
  .pat_a_clk_io            (pat_a_clk_io            ),
  .pat_b_clk_io            (pat_b_clk_io            ),
  .pat_c_clk_io            (pat_c_clk_io            ),
  .pat_drv_r               (pat_drv_r               ),
  .pat_drv_f               (pat_drv_f               ),
  .pat_timing_dly0_bus     (pat_timing_dly0_bus     ),
  .msta_reg                (msta_reg                ),
  .psta_reg                (psta_reg                ),
  .pat_wr_ddr_addr         (pat_wr_ddr_addr         ),
  .pat_wr_ddr_addr_vld     (pat_wr_ddr_addr_vld     ),
  .pat_wr_ddr_data         (pat_wr_ddr_data         ),
  .pat_wr_ddr_data_vld     (pat_wr_ddr_data_vld     ),
  .dut_din                 (dut_din                 ),
  .pat_drv0_bus            (pat_drv0_bus            ),
  .pat_drv1_bus            (pat_drv1_bus            ),
  .pat_dio_bus             (pat_dio_bus             ),
  .cmp_rslt                (cmp_rslt                ),
  .mflg_bus                (mflg_bus                ),
  .fbc_cnt_bus             (fbc_cnt_bus             ),
  .fsr_out_bus             (fsr_out_bus             )
);


endmodule
