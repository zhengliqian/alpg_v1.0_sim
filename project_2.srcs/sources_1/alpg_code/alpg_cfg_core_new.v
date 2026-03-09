`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company               : 
// Engineer              : 
// 
// Create Date           : 2025-06-19
// Module Name           : alpg_cfg_core
// Project Name          : 
// Target Devices        : 
// Tool Versions         : Vivado 2020.2
// Description           : 1.gt_clk(125M) -> sys_clk(200M)
// 
// Dependencies          : 
// 
// Revision              :
//                        Revision v0.01 - File Created
// Additional Comments   :
// 
//////////////////////////////////////////////////////////////////////////////////

module alpg_cfg_core 
#(
    parameter CFG_AW            = 32             ,
    parameter CFG_DW            = 32             ,
    parameter DATA_NUM_DW       = 32             ,   
    parameter DDR_AW            = 29             ,   
    parameter DATA_TYPE_DW      = 2              ,
    parameter MEM_COPR_DW       = 2              ,
    parameter PC_DW             = 14             ,
    parameter FBC_SUM_DW        = PC_DW + 3      ,
    parameter DUT_NUM           = 16             ,
    parameter MOD_DW            = 2              , 
    parameter MSKTB_DW          = 8              ,
    parameter X_AW              = 15             ,
    parameter Y_AW              = 13             ,
    parameter Z_AW              = 11             ,
    parameter TP_DW             = 32             ,
    parameter MSTA_DW           = 23             ,
    parameter PSTA_DW           = 22             ,
    parameter AS_NUM            = 8              ,
    parameter FMT_NUM           = 9              ,
    parameter INDX_DW           = 33             ,
    parameter REG_NUM0          = 8              ,
    parameter REG_NUM1          = 16             ,
    parameter REG_NUM2          = 32             ,
    parameter REG_DW            = 32             ,
    parameter RATE_DW           = 22             ,
    parameter AS_DW             = 24             ,
    parameter AFM_DW            = 24             ,
    parameter AFM_NUM           = 6
) 
(
    input                               clk                      ,
    input                               rst                      ,
    input                               alpg_done                ,
    input                               pat_reg_rd_done          ,
    output reg                          send_cfg_done      = 'd0 ,
	  input                               alpg_work_busy           ,
	  input                               alpg_cfg_send_start      ,
    //===============gt lane0&1 data @gt_tx_outclk2 = 125M===============
    input                               gt_clk                   ,
    (*mark_debug="true"*)(*keep="true"*)input      [CFG_AW-1:0]             gtx_cfg_addr             ,
    (*mark_debug="true"*)(*keep="true"*)input      [CFG_DW-1:0]             gtx_cfg_data             ,
    (*mark_debug="true"*)(*keep="true"*)input                               gtx_cfg_vld              ,
	  output reg [CFG_AW-1:0]             gtp_cfg_addr       = 'd0 ,
	  output reg [CFG_DW-1:0]             gtp_cfg_data       = 'd0 ,
    output reg                          gtp_cfg_vld        = 'd0 ,
    //======================cfg&cmd @sys_clk = 200M======================
    //mem cmd
    (*mark_debug="true"*)(*keep="true"*)output reg                          alpg_wr_start       = 'd0 , 
    output reg                          alpg_rd_start      = 'd0 , 
    output reg                          alpg_mem_rst       = 'd0 ,
    output reg                          alpg_mem_copy      = 'd0 ,
    //cmd
    (*mark_debug="true"*)(*keep="true"*)output reg                          alpg_start          = 'd0 ,
    output reg                          alpg_restart       = 'd0 ,
    output reg                          alpg_stop          = 'd0 ,
    //cfg of mem copr
    output reg [DDR_AW-1:0]             cfg_alpg_base_addr = 'd0 ,
    output reg [DATA_NUM_DW-1:0]        cfg_alpg_data_num  = 'd0 ,   //max dum_data is 512MB*3
    (*mark_debug="true"*)(*keep="true"*)output reg [DATA_TYPE_DW-1:0]       cfg_alpg_data_type = 'd0 ,   //0:PM;1:DUM;2:pattern_func
    output reg [MEM_COPR_DW-1:0]        cfg_alpg_mem_copr  = 'd0 ,   //0:DUM2DUM;1:OR_COPY_DUM;2:DUM2PM;3:PM2DUM;
    output reg [DDR_AW-1:0]             cfg_alpg_addr_d0   = 'd0 ,   //ddr addr of dum0
    output reg [DDR_AW-1:0]             cfg_alpg_addr_d1   = 'd0 ,   //ddr addr of dum1
    output reg [DDR_AW-1:0]             cfg_alpg_addr_p    = 'd0 ,   //ddr addr of pm
    output reg [DATA_NUM_DW-1:0]        cfg_alpg_mem_size  = 'd0 ,   //ddr copr size
    //cfg of pattern reg
    output reg [PC_DW-1:0]              alpg_start_pc  = 'd0 ,   
    output reg [MOD_DW-1:0]             cfg_alpg_run_mod   = 'd0 ,   //0:DUM;1:FBC;2:AFM
    output reg [MOD_DW-1:0]             cfg_alpg_idx_mod   = 'd0 ,   //0:loop start of 0;1:loop start of 1
    output reg [MSKTB_DW-1:0]           cfg_alpg_msktb     = 'd0 ,
    output reg [X_AW-1:0]               cfg_alpg_x         = 'd0 ,
    output reg [Y_AW-1:0]               cfg_alpg_y         = 'd0 ,
    output reg [Z_AW-1:0]               cfg_alpg_z         = 'd0 ,
    output reg [X_AW-1:0]               cfg_alpg_x_max     = 'd0 ,
    output reg [Y_AW-1:0]               cfg_alpg_y_max     = 'd0 ,
    output reg [Z_AW-1:0]               cfg_alpg_z_max     = 'd0 ,
    output reg [TP_DW-1:0]              cfg_alpg_tp        = 'd0 ,
    output reg [REG_NUM2-1:0]           cfg_alpg_cflg      = 'd0 ,
    output reg                          cfg_alpg_me        = 'd0 ,
    output reg [PSTA_DW-1:0]            cfg_alpg_psta      = 'd0 ,
    output reg [MSTA_DW-1:0]            cfg_alpg_msta      = 'd0 ,
    output reg [INDX_DW*REG_NUM1-1:0]   cfg_alpg_indx_bus  = {16{33'd1}} ,
    output reg [TP_DW*REG_NUM2-1:0]     cfg_alpg_tph_bus   = 'd0 ,
    output reg [TP_DW*REG_NUM1-1:0]     cfg_alpg_dreg_bus  = 'd0 ,
    output reg [MSTA_DW*REG_NUM0-1:0]   cfg_alpg_qreg_bus  = 'd0 ,
    output reg [PSTA_DW*REG_NUM0-1:0]   cfg_alpg_preg_bus  = 'd0 ,
    output reg [AS_DW*REG_NUM0-1:0]     cfg_alpg_ash_bus   = 'd0 ,
    output reg [AS_DW*REG_NUM0-1:0]     cfg_alpg_asl_bus   = 'd0 ,
    output reg [PC_DW-1:0]              cfg_alpg_bar       = 'd0 ,
    //cfg of timing
    output reg [FMT_NUM-1:0]            cfg_alpg_fmt_c0    = 'd0 ,
    output reg [FMT_NUM-1:0]            cfg_alpg_fmt_c1    = 'd0 ,
    output reg [FMT_NUM-1:0]            cfg_alpg_fmt_d0    = 'd0 ,
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_rate_bus  = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk1_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk2_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_aclk3_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk1_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk2_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_bclk3_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk1_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk2_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_cclk3_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_dre_r_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_dre_f_bus = 'd0 , 
    output reg [RATE_DW*REG_NUM0-1:0]   cfg_alpg_strb_bus  = 'd0 , 
    //cfg of AFM
    output reg [AFM_DW*AFM_NUM-1:0]     cfg_alpg_afm_bus   = 'd0 ,
    //pattern run result
    input      [REG_DW-1:0]             pattern_reg_data         ,
    input                               pattern_reg_data_vld     ,
    input      [PC_DW-1:0]              alpg_end_pc              , 
    input                               alpg_stop_type           ,
    input      [FBC_SUM_DW*DUT_NUM-1:0] alpg_fbc_dut_bus         , 
    input      [DUT_NUM-1:0]            alpg_fsr                 ,
    input                               alpg_mflg                
);

//=====================REG ADDR===========================
localparam PLUSE_NUM    = 7   ;
localparam WR_REG_NUM   = 233 ;
localparam RD_REG_NUM   = 251 ;
localparam RD_START_AD  = 94  ;

localparam RD_DLY           = 2                   ;
localparam BUFFER_DEP       = 256                 ;
localparam BUFFER_CNT_DW    = $clog2(BUFFER_DEP)+1;
localparam BUFFER_DW        = CFG_AW + CFG_DW     ;
//ALPG
localparam ADDR_ALPG_WR_START = 'h0414;   // WO
localparam ADDR_ALPG_RD_START = 'h0418;   // WO
localparam ADDR_ALPG_BASE_ADD = 'h041c;   // WR
localparam ADDR_ALPG_DATA_NUM = 'h0420;   // WR
localparam ADDR_ALPG_DATA_TYPE= 'h0424;   // WR
localparam ADDR_ALPG_MEM_RST  = 'h0428;   // WO
localparam ADDR_ALPG_MEM_COPY = 'h042c;   // WO
localparam ADDR_ALPG_MEM_COPR = 'h0430;   // WR
localparam ADDR_ALPG_ADDR_D0  = 'h0434;   // WR
localparam ADDR_ALPG_ADDR_D1  = 'h0438;   // WR
localparam ADDR_ALPG_ADDR_P   = 'h043c;   // WR
localparam ADDR_ALPG_MEM_SIZE = 'h0440;   // WR
localparam ADDR_ALPG_START    = 'h0444;   // WO
localparam ADDR_ALPG_RESTART  = 'h0448;   // WO
localparam ADDR_ALPG_STOP     = 'h044c;   // WO
localparam ADDR_ALPG_START_PC = 'h0450;   // WR
localparam ADDR_ALPG_END_PC   = 'h0454;   // RO
localparam ADDR_ALPG_FBC0     = 'h0458;   // RO
localparam ADDR_ALPG_FBC1     = 'h045c;   // RO
localparam ADDR_ALPG_FBC2     = 'h0460;   // RO
localparam ADDR_ALPG_FBC3     = 'h0464;   // RO
localparam ADDR_ALPG_FBC4     = 'h0468;   // RO
localparam ADDR_ALPG_FBC5     = 'h046c;   // RO
localparam ADDR_ALPG_FBC6     = 'h0470;   // RO
localparam ADDR_ALPG_FBC7     = 'h0474;   // RO
localparam ADDR_ALPG_FBC8     = 'h0478;   // RO
localparam ADDR_ALPG_FBC9     = 'h047c;   // RO
localparam ADDR_ALPG_FBC10    = 'h0480;   // RO
localparam ADDR_ALPG_FBC11    = 'h0484;   // RO
localparam ADDR_ALPG_FBC12    = 'h0488;   // RO
localparam ADDR_ALPG_FBC13    = 'h048c;   // RO
localparam ADDR_ALPG_FBC14    = 'h0490;   // RO
localparam ADDR_ALPG_FBC15    = 'h0494;   // RO
localparam ADDR_ALPG_FSR      = 'h0498;   // RO
localparam ADDR_ALPG_MFLG     = 'h049c;   // RO
localparam ADDR_ALPG_RUN_MOD  = 'h04a0;   // WR
localparam ADDR_ALPG_IDX_MOD  = 'h04a4;   // WR
localparam ADDR_ALPG_MSKSTB   = 'h04a8;   // WR
localparam ADDR_ALPG_X        = 'h04ac;   // WR
localparam ADDR_ALPG_Y        = 'h04b0;   // WR
localparam ADDR_ALPG_Z        = 'h04b4;   // WR
localparam ADDR_ALPG_XMAX     = 'h04b8;   // WR
localparam ADDR_ALPG_YMAX     = 'h04bc;   // WR
localparam ADDR_ALPG_ZMAX     = 'h04c0;   // WR
localparam ADDR_ALPG_TP       = 'h04c4;   // WR
localparam ADDR_ALPG_CFLAG    = 'h04c8;   // WR
localparam ADDR_ALPG_ME       = 'h04cc;   // WR
localparam ADDR_ALPG_PSTA     = 'h04d0;   // WR
localparam ADDR_ALPG_MSTA     = 'h04d4;   // WR
//localparam ADDR_ALPG_ASH      = 'h04d8;   // WR
//localparam ADDR_ALPG_ASL      = 'h04dc;   // WR
localparam ADDR_ALPG_FMT_C0   = 'h04e0;   // WR
localparam ADDR_ALPG_FMT_C1   = 'h04e4;   // WR
localparam ADDR_ALPG_FMT_D0   = 'h04e8;   // WR
localparam ADDR_ALPG_INDX0    = 'h04ec;   // WR
localparam ADDR_ALPG_INDX1    = 'h04f0;   // WR
localparam ADDR_ALPG_INDX2    = 'h04f4;   // WR
localparam ADDR_ALPG_INDX3    = 'h04f8;   // WR
localparam ADDR_ALPG_INDX4    = 'h04fc;   // WR
localparam ADDR_ALPG_INDX5    = 'h0500;   // WR
localparam ADDR_ALPG_INDX6    = 'h0504;   // WR
localparam ADDR_ALPG_INDX7    = 'h0508;   // WR
localparam ADDR_ALPG_INDX8    = 'h050c;   // WR
localparam ADDR_ALPG_INDX9    = 'h0510;   // WR
localparam ADDR_ALPG_INDX10   = 'h0514;   // WR
localparam ADDR_ALPG_INDX11   = 'h0518;   // WR
localparam ADDR_ALPG_INDX12   = 'h051c;   // WR
localparam ADDR_ALPG_INDX13   = 'h0520;   // WR
localparam ADDR_ALPG_INDX14   = 'h0524;   // WR
localparam ADDR_ALPG_INDX15   = 'h0528;   // WR
localparam ADDR_ALPG_TPH0     = 'h052c;   // WR
localparam ADDR_ALPG_TPH1     = 'h0530;   // WR
localparam ADDR_ALPG_TPH2     = 'h0534;   // WR
localparam ADDR_ALPG_TPH3     = 'h0538;   // WR
localparam ADDR_ALPG_TPH4     = 'h053c;   // WR
localparam ADDR_ALPG_TPH5     = 'h0540;   // WR
localparam ADDR_ALPG_TPH6     = 'h0544;   // WR
localparam ADDR_ALPG_TPH7     = 'h0548;   // WR
localparam ADDR_ALPG_TPH8     = 'h054c;   // WR
localparam ADDR_ALPG_TPH9     = 'h0550;   // WR
localparam ADDR_ALPG_TPH10    = 'h0554;   // WR
localparam ADDR_ALPG_TPH11    = 'h0558;   // WR
localparam ADDR_ALPG_TPH12    = 'h055c;   // WR
localparam ADDR_ALPG_TPH13    = 'h0560;   // WR
localparam ADDR_ALPG_TPH14    = 'h0564;   // WR
localparam ADDR_ALPG_TPH15    = 'h0568;   // WR
localparam ADDR_ALPG_TPH16    = 'h056c;   // WR
localparam ADDR_ALPG_TPH17    = 'h0570;   // WR
localparam ADDR_ALPG_TPH18    = 'h0574;   // WR
localparam ADDR_ALPG_TPH19    = 'h0578;   // WR
localparam ADDR_ALPG_TPH20    = 'h057c;   // WR
localparam ADDR_ALPG_TPH21    = 'h0580;   // WR
localparam ADDR_ALPG_TPH22    = 'h0584;   // WR
localparam ADDR_ALPG_TPH23    = 'h0588;   // WR
localparam ADDR_ALPG_TPH24    = 'h058c;   // WR
localparam ADDR_ALPG_TPH25    = 'h0590;   // WR
localparam ADDR_ALPG_TPH26    = 'h0594;   // WR
localparam ADDR_ALPG_TPH27    = 'h0598;   // WR
localparam ADDR_ALPG_TPH28    = 'h059c;   // WR
localparam ADDR_ALPG_TPH29    = 'h05a0;   // WR
localparam ADDR_ALPG_TPH30    = 'h05a4;   // WR
localparam ADDR_ALPG_TPH31    = 'h05a8;   // WR
localparam ADDR_ALPG_D0       = 'h05ac;   // WR
localparam ADDR_ALPG_D1       = 'h05b0;   // WR
localparam ADDR_ALPG_D2       = 'h05b4;   // WR
localparam ADDR_ALPG_D3       = 'h05b8;   // WR
localparam ADDR_ALPG_D4       = 'h05bc;   // WR
localparam ADDR_ALPG_D5       = 'h05c0;   // WR
localparam ADDR_ALPG_D6       = 'h05c4;   // WR
localparam ADDR_ALPG_D7       = 'h05c8;   // WR
localparam ADDR_ALPG_D8       = 'h05cc;   // WR
localparam ADDR_ALPG_D9       = 'h05d0;   // WR
localparam ADDR_ALPG_D10      = 'h05d4;   // WR
localparam ADDR_ALPG_D11      = 'h05d8;   // WR
localparam ADDR_ALPG_D12      = 'h05dc;   // WR
localparam ADDR_ALPG_D13      = 'h05e0;   // WR
localparam ADDR_ALPG_D14      = 'h05e4;   // WR
localparam ADDR_ALPG_D15      = 'h05e8;   // WR
localparam ADDR_ALPG_Q0       = 'h05ec;   // WR
localparam ADDR_ALPG_Q1       = 'h05f0;   // WR
localparam ADDR_ALPG_Q2       = 'h05f4;   // WR
localparam ADDR_ALPG_Q3       = 'h05f8;   // WR
localparam ADDR_ALPG_Q4       = 'h05fc;   // WR
localparam ADDR_ALPG_Q5       = 'h0600;   // WR
localparam ADDR_ALPG_Q6       = 'h0604;   // WR
localparam ADDR_ALPG_Q7       = 'h0608;   // WR
localparam ADDR_ALPG_P0       = 'h060c;   // WR
localparam ADDR_ALPG_P1       = 'h0610;   // WR
localparam ADDR_ALPG_P2       = 'h0614;   // WR
localparam ADDR_ALPG_P3       = 'h0618;   // WR
localparam ADDR_ALPG_P4       = 'h061c;   // WR
localparam ADDR_ALPG_P5       = 'h0620;   // WR
localparam ADDR_ALPG_P6       = 'h0624;   // WR
localparam ADDR_ALPG_P7       = 'h0628;   // WR
localparam ADDR_ALPG_RATE0    = 'h062c;   // WR
localparam ADDR_ALPG_ACLK1_0  = 'h0630;   // WR
localparam ADDR_ALPG_ACLK2_0  = 'h0634;   // WR
localparam ADDR_ALPG_ACLK3_0  = 'h0638;   // WR
localparam ADDR_ALPG_BCLK1_0  = 'h063c;   // WR
localparam ADDR_ALPG_BCLK2_0  = 'h0640;   // WR
localparam ADDR_ALPG_BCLK3_0  = 'h0644;   // WR
localparam ADDR_ALPG_CCLK1_0  = 'h0648;   // WR
localparam ADDR_ALPG_CCLK2_0  = 'h064c;   // WR
localparam ADDR_ALPG_CCLK3_0  = 'h0650;   // WR
localparam ADDR_ALPG_DRE_R0   = 'h0654;   // WR
localparam ADDR_ALPG_DRE_F0   = 'h0658;   // WR
localparam ADDR_ALPG_STRB0    = 'h065c;   // WR
localparam ADDR_ALPG_RATE1    = 'h0660;   // WR
localparam ADDR_ALPG_ACLK1_1  = 'h0664;   // WR
localparam ADDR_ALPG_ACLK2_1  = 'h0668;   // WR
localparam ADDR_ALPG_ACLK3_1  = 'h066c;   // WR
localparam ADDR_ALPG_BCLK1_1  = 'h0670;   // WR
localparam ADDR_ALPG_BCLK2_1  = 'h0674;   // WR
localparam ADDR_ALPG_BCLK3_1  = 'h0678;   // WR
localparam ADDR_ALPG_CCLK1_1  = 'h067c;   // WR
localparam ADDR_ALPG_CCLK2_1  = 'h0680;   // WR
localparam ADDR_ALPG_CCLK3_1  = 'h0684;   // WR
localparam ADDR_ALPG_DRE_R1   = 'h0688;   // WR
localparam ADDR_ALPG_DRE_F1   = 'h068c;   // WR
localparam ADDR_ALPG_STRB1    = 'h0690;   // WR
localparam ADDR_ALPG_RATE2    = 'h0694;   // WR
localparam ADDR_ALPG_ACLK1_2  = 'h0698;   // WR
localparam ADDR_ALPG_ACLK2_2  = 'h069c;   // WR
localparam ADDR_ALPG_ACLK3_2  = 'h06a0;   // WR
localparam ADDR_ALPG_BCLK1_2  = 'h06a4;   // WR
localparam ADDR_ALPG_BCLK2_2  = 'h06a8;   // WR
localparam ADDR_ALPG_BCLK3_2  = 'h06ac;   // WR
localparam ADDR_ALPG_CCLK1_2  = 'h06b0;   // WR
localparam ADDR_ALPG_CCLK2_2  = 'h06b4;   // WR
localparam ADDR_ALPG_CCLK3_2  = 'h06b8;   // WR
localparam ADDR_ALPG_DRE_R2   = 'h06bc;   // WR
localparam ADDR_ALPG_DRE_F2   = 'h06c0;   // WR
localparam ADDR_ALPG_STRB2    = 'h06c4;   // WR
localparam ADDR_ALPG_RATE3    = 'h06c8;   // WR
localparam ADDR_ALPG_ACLK1_3  = 'h06cc;   // WR
localparam ADDR_ALPG_ACLK2_3  = 'h06d0;   // WR
localparam ADDR_ALPG_ACLK3_3  = 'h06d4;   // WR
localparam ADDR_ALPG_BCLK1_3  = 'h06d8;   // WR
localparam ADDR_ALPG_BCLK2_3  = 'h06dc;   // WR
localparam ADDR_ALPG_BCLK3_3  = 'h06e0;   // WR
localparam ADDR_ALPG_CCLK1_3  = 'h06e4;   // WR
localparam ADDR_ALPG_CCLK2_3  = 'h06e8;   // WR
localparam ADDR_ALPG_CCLK3_3  = 'h06ec;   // WR
localparam ADDR_ALPG_DRE_R3   = 'h06f0;   // WR
localparam ADDR_ALPG_DRE_F3   = 'h06f4;   // WR
localparam ADDR_ALPG_STRB3    = 'h06f8;   // WR
localparam ADDR_ALPG_RATE4    = 'h06fc;   // WR
localparam ADDR_ALPG_ACLK1_4  = 'h0700;   // WR
localparam ADDR_ALPG_ACLK2_4  = 'h0704;   // WR
localparam ADDR_ALPG_ACLK3_4  = 'h0708;   // WR
localparam ADDR_ALPG_BCLK1_4  = 'h070c;   // WR
localparam ADDR_ALPG_BCLK2_4  = 'h0710;   // WR
localparam ADDR_ALPG_BCLK3_4  = 'h0714;   // WR
localparam ADDR_ALPG_CCLK1_4  = 'h0718;   // WR
localparam ADDR_ALPG_CCLK2_4  = 'h071c;   // WR
localparam ADDR_ALPG_CCLK3_4  = 'h0720;   // WR
localparam ADDR_ALPG_DRE_R4   = 'h0724;   // WR
localparam ADDR_ALPG_DRE_F4   = 'h0728;   // WR
localparam ADDR_ALPG_STRB4    = 'h072c;   // WR
localparam ADDR_ALPG_RATE5    = 'h0730;   // WR
localparam ADDR_ALPG_ACLK1_5  = 'h0734;   // WR
localparam ADDR_ALPG_ACLK2_5  = 'h0738;   // WR
localparam ADDR_ALPG_ACLK3_5  = 'h073c;   // WR
localparam ADDR_ALPG_BCLK1_5  = 'h0740;   // WR
localparam ADDR_ALPG_BCLK2_5  = 'h0744;   // WR
localparam ADDR_ALPG_BCLK3_5  = 'h0748;   // WR
localparam ADDR_ALPG_CCLK1_5  = 'h074c;   // WR
localparam ADDR_ALPG_CCLK2_5  = 'h0750;   // WR
localparam ADDR_ALPG_CCLK3_5  = 'h0754;   // WR
localparam ADDR_ALPG_DRE_R5   = 'h0758;   // WR
localparam ADDR_ALPG_DRE_F5   = 'h075c;   // WR
localparam ADDR_ALPG_STRB5    = 'h0760;   // WR
localparam ADDR_ALPG_RATE6    = 'h0764;   // WR
localparam ADDR_ALPG_ACLK1_6  = 'h0768;   // WR
localparam ADDR_ALPG_ACLK2_6  = 'h076c;   // WR
localparam ADDR_ALPG_ACLK3_6  = 'h0770;   // WR
localparam ADDR_ALPG_BCLK1_6  = 'h0774;   // WR
localparam ADDR_ALPG_BCLK2_6  = 'h0778;   // WR
localparam ADDR_ALPG_BCLK3_6  = 'h077c;   // WR
localparam ADDR_ALPG_CCLK1_6  = 'h0780;   // WR
localparam ADDR_ALPG_CCLK2_6  = 'h0784;   // WR
localparam ADDR_ALPG_CCLK3_6  = 'h0788;   // WR
localparam ADDR_ALPG_DRE_R6   = 'h078c;   // WR
localparam ADDR_ALPG_DRE_F6   = 'h0790;   // WR
localparam ADDR_ALPG_STRB6    = 'h0794;   // WR
localparam ADDR_ALPG_RATE7    = 'h0798;   // WR
localparam ADDR_ALPG_ACLK1_7  = 'h079c;   // WR
localparam ADDR_ALPG_ACLK2_7  = 'h07a0;   // WR
localparam ADDR_ALPG_ACLK3_7  = 'h07a4;   // WR
localparam ADDR_ALPG_BCLK1_7  = 'h07a8;   // WR
localparam ADDR_ALPG_BCLK2_7  = 'h07ac;   // WR
localparam ADDR_ALPG_BCLK3_7  = 'h07b0;   // WR
localparam ADDR_ALPG_CCLK1_7  = 'h07b4;   // WR
localparam ADDR_ALPG_CCLK2_7  = 'h07b8;   // WR
localparam ADDR_ALPG_CCLK3_7  = 'h07bc;   // WR
localparam ADDR_ALPG_DRE_R7   = 'h07c0;   // WR
localparam ADDR_ALPG_DRE_F7   = 'h07c4;   // WR
localparam ADDR_ALPG_STRB7    = 'h07c8;   // WR
localparam ADDR_ALPG_AS0L     = 'h07cc;   // WR
localparam ADDR_ALPG_AS0H     = 'h07d0;   // WR
localparam ADDR_ALPG_AS1L     = 'h07d4;   // WR
localparam ADDR_ALPG_AS1H     = 'h07d8;   // WR
localparam ADDR_ALPG_AS2L     = 'h07dc;   // WR
localparam ADDR_ALPG_AS2H     = 'h07e0;   // WR
localparam ADDR_ALPG_AS3L     = 'h07e4;   // WR
localparam ADDR_ALPG_AS3H     = 'h07e8;   // WR
localparam ADDR_ALPG_AS4L     = 'h07ec;   // WR
localparam ADDR_ALPG_AS4H     = 'h07f0;   // WR
localparam ADDR_ALPG_AS5L     = 'h07f4;   // WR
localparam ADDR_ALPG_AS5H     = 'h07f8;   // WR
localparam ADDR_ALPG_AS6L     = 'h07fc;   // WR
localparam ADDR_ALPG_AS6H     = 'h0800;   // WR
localparam ADDR_ALPG_AS7L     = 'h0804;   // WR
localparam ADDR_ALPG_AS7H     = 'h0808;   // WR
localparam ADDR_ALPG_AFM0     = 'h080c;   // WR
localparam ADDR_ALPG_AFM1     = 'h0810;   // WR
localparam ADDR_ALPG_AFM2     = 'h0814;   // WR
localparam ADDR_ALPG_AFM3     = 'h0818;   // WR
localparam ADDR_ALPG_AFM4     = 'h081c;   // WR
localparam ADDR_ALPG_AFM5     = 'h0820;   // WR
localparam ADDR_ALPG_BAR      = 'h0824;   // WR
localparam ADDR_ALPG_EXIT_SR  = 'h0838;   // RO

//=======================cfg rcv,cdc,gt_clk -> sys_clk(251 cfg regs)===========================
reg                  rcv_buffer_rd_en       = 'd0 ;
wire [BUFFER_DW-1:0] rcv_buffer_rd_data           ;
wire                 rcv_buffer_rd_data_vld       ;
reg                  rcv_buffer_wr_en       = 'd0 ;
reg  [BUFFER_DW-1:0] rcv_buffer_wr_data     = 'd0 ; 
(*mark_debug="true"*)(*keep="true"*)wire                 gt_alpg_sys_busy  ;
wire                 rcv_buffer_empty             ;
wire                 rcv_buffer_full              ;

//wr cfg data at gt clk
always @(posedge gt_clk) 
begin
  if((!gt_alpg_sys_busy) && gtx_cfg_vld)
  begin
    if((gtx_cfg_addr <= ADDR_ALPG_START_PC) || (gtx_cfg_addr >= ADDR_ALPG_RUN_MOD))
    begin
      rcv_buffer_wr_en <= 'd1;
    end
    else
    begin
      rcv_buffer_wr_en <= 'd0;
    end
  end
  else 
  begin
    rcv_buffer_wr_en <= 'd0;
  end
end

always @(posedge gt_clk) 
begin
  rcv_buffer_wr_data <= {gtx_cfg_addr,gtx_cfg_data};
end

//rd cfg data at sys clk
always @(posedge clk) 
begin
  rcv_buffer_rd_en <= (!rcv_buffer_empty);
end

xpm_fifo_async #(
      .CDC_SYNC_STAGES    (2             ),           // DECIMAL
      .DOUT_RESET_VALUE   ("0"           ),           // String
      .ECC_MODE           ("no_ecc"      ),           // String
      .FIFO_MEMORY_TYPE   ("block"       ),           // String
      .FIFO_READ_LATENCY  (RD_DLY        ),           // DECIMAL
      .FIFO_WRITE_DEPTH   (BUFFER_DEP    ),           // DECIMAL
      .FULL_RESET_VALUE   (0             ),           // DECIMAL
      .PROG_EMPTY_THRESH  (10            ),           // DECIMAL
      .PROG_FULL_THRESH   (10            ),           // DECIMAL
      .RD_DATA_COUNT_WIDTH(BUFFER_CNT_DW ),           // DECIMAL
      .READ_DATA_WIDTH    (BUFFER_DW     ),           // DECIMAL
      .READ_MODE          ("std"         ),           // String
      .RELATED_CLOCKS     (0             ),           // DECIMAL
      .SIM_ASSERT_CHK     (0             ),           // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
      .USE_ADV_FEATURES   ("1707"        ),           // String
      .WAKEUP_TIME        (0             ),           // DECIMAL
      .WRITE_DATA_WIDTH   (BUFFER_DW     ),           // DECIMAL
      .WR_DATA_COUNT_WIDTH(BUFFER_CNT_DW )            // DECIMAL
   )
   cfg_rcv_buffer (
      .almost_empty (                            ),                     // 1-bit output
      .almost_full  (                            ),                     // 1-bit output
      .data_valid   (rcv_buffer_rd_data_vld      ),                     // 1-bit output
      .dbiterr      (                            ),                     // 1-bit output
      .dout         (rcv_buffer_rd_data          ),                     // READ_DATA_WIDTH-bit output
      .empty        (rcv_buffer_empty            ),                     // 1-bit output
      .full         (rcv_buffer_full             ),                     // 1-bit output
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
      .din          (rcv_buffer_wr_data          ),                     // WRITE_DATA_WIDTH-bit input
      .injectdbiterr(1'b0                        ),                     // 1-bit input
      .injectsbiterr(1'b0                        ),                     // 1-bit input
      .rd_clk       (clk                         ),                     // 1-bit input
      .rd_en        ((!rcv_buffer_empty)            ),                     // 1-bit input
      .rst          (rst                         ),                     // 1-bit input
      .sleep        (1'b0                        ),                     // 1-bit input
      .wr_clk       (gt_clk                      ),                     // 1-bit input
      .wr_en        (rcv_buffer_wr_en            )                      // 1-bit input
   );


xpm_cdc_single #(
	.DEST_SYNC_FF  (4),   // DECIMAL; range: 2-10
	.INIT_SYNC_FF  (0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
	.SIM_ASSERT_CHK(0),   // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
	.SRC_INPUT_REG (1)    // DECIMAL; 0=do not register input, 1=register input
 )
 xpm_cdc_alpg_work_busy (
	.dest_out (gt_alpg_sys_busy),     // 1-bit output: src_in synchronized to the destination clock domain. This output is registered.
	.dest_clk (gt_clk          ),     // 1-bit input: Clock signal for the destination clock domain.
	.src_clk  (clk             ),     // 1-bit input: optional; required when SRC_INPUT_REG = 1
	.src_in   (alpg_work_busy  )      // 1-bit input: Input signal to be synchronized to dest_clk domain.
 );


//=======================================cfg analyzing @sys_clk========================================
//wire [CFG_AW-1:0] sys_cfg_addr;
//wire [CFG_DW-1:0] sys_cfg_data;
//
//assign sys_cfg_addr = rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] ;
//assign sys_cfg_data = rcv_buffer_rd_data[CFG_DW-1:0]       ;

(*mark_debug="true"*)(*keep="true"*)reg [CFG_AW-1:0] sys_cfg_addr = 'd0;
(*mark_debug="true"*)(*keep="true"*)reg [CFG_DW-1:0] sys_cfg_data = 'd0;
reg sys_cfg_vld = 'd0;

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld)
  begin
    sys_cfg_addr <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_data <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
    sys_cfg_vld  <= 'd1;
  end
  else
  begin
    sys_cfg_addr <= sys_cfg_addr;
    sys_cfg_data <= sys_cfg_data;
    sys_cfg_vld  <= 'd0;
  end  
end

//cmd rcv
wire [PLUSE_NUM-1:0]         cfg_rcv_pluse               ;

assign cfg_rcv_pluse[0] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_WR_START );
assign cfg_rcv_pluse[1] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_RD_START );
assign cfg_rcv_pluse[2] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_MEM_RST  );
assign cfg_rcv_pluse[3] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_MEM_COPY );
assign cfg_rcv_pluse[4] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_START    );
assign cfg_rcv_pluse[5] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_RESTART  );
assign cfg_rcv_pluse[6] = sys_cfg_vld && (sys_cfg_addr == ADDR_ALPG_STOP     );

always @(posedge clk) 
begin
  alpg_wr_start <= cfg_rcv_pluse[0] && sys_cfg_data[0];
  alpg_rd_start <= cfg_rcv_pluse[1] && sys_cfg_data[0];
  alpg_mem_rst  <= cfg_rcv_pluse[2] && sys_cfg_data[0];
  alpg_mem_copy <= cfg_rcv_pluse[3] && sys_cfg_data[0];
  alpg_start    <= (!alpg_work_busy) && cfg_rcv_pluse[4] && sys_cfg_data[0];
  alpg_restart  <= (!alpg_work_busy) && cfg_rcv_pluse[5] && sys_cfg_data[0];
  alpg_stop     <= cfg_rcv_pluse[6] && sys_cfg_data[0];
end

//rcv cfg
reg rcv_buffer_rd_data_vld_d1 = 'd0;

always @(posedge clk) 
begin
  rcv_buffer_rd_data_vld_d1 <= rcv_buffer_rd_data_vld;
end

reg [CFG_AW-1:0] sys_cfg_ad_group0 = 'd0;            //0x414~0x450,0x4a0~0x4e8
reg [CFG_AW-1:0] sys_cfg_ad_group1 = 'd0;            //0x4ec~0x5a8
reg [CFG_AW-1:0] sys_cfg_ad_group2 = 'd0;            //0x5ac~0x628
reg [CFG_AW-1:0] sys_cfg_ad_group3 = 'd0;            //0x62c~0x6f8
reg [CFG_AW-1:0] sys_cfg_ad_group4 = 'd0;            //0x6fc~0x7c8
reg [CFG_AW-1:0] sys_cfg_ad_group5 = 'd0;            //0x7cc~0x824

reg [CFG_DW-1:0] sys_cfg_da_group0 = 'd0;
reg [CFG_DW-1:0] sys_cfg_da_group1 = 'd0;
reg [CFG_DW-1:0] sys_cfg_da_group2 = 'd0;
reg [CFG_DW-1:0] sys_cfg_da_group3 = 'd0;
reg [CFG_DW-1:0] sys_cfg_da_group4 = 'd0;
reg [CFG_DW-1:0] sys_cfg_da_group5 = 'd0;

reg sys_cfg_group0_sel = 'd0;
reg sys_cfg_group1_sel = 'd0;
reg sys_cfg_group2_sel = 'd0;
reg sys_cfg_group3_sel = 'd0;
reg sys_cfg_group4_sel = 'd0;
reg sys_cfg_group5_sel = 'd0;

always @(posedge clk) 
begin
  sys_cfg_vld <= rcv_buffer_rd_data_vld;
end

always @(posedge clk) 
begin
  sys_cfg_group0_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_END_PC) || ((rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_MFLG) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_INDX0));
  sys_cfg_group1_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_FMT_D0) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_D0);
  sys_cfg_group2_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_TPH31) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_RATE0);
  sys_cfg_group3_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_P7) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_RATE4);
  sys_cfg_group4_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_STRB3) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_AS0L);
  sys_cfg_group5_sel <= (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] > ADDR_ALPG_STRB7) && (rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW] < ADDR_ALPG_EXIT_SR);
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group0_sel)
  begin
    sys_cfg_ad_group0 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group0 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group0 <= sys_cfg_ad_group0;
    sys_cfg_da_group0 <= sys_cfg_da_group0;
  end  
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group1_sel)
  begin
    sys_cfg_ad_group1 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group1 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group1 <= sys_cfg_ad_group1;
    sys_cfg_da_group1 <= sys_cfg_da_group1;
  end  
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group2_sel)
  begin
    sys_cfg_ad_group2 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group2 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group2 <= sys_cfg_ad_group2;
    sys_cfg_da_group2 <= sys_cfg_da_group2;
  end  
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group3_sel)
  begin
    sys_cfg_ad_group3 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group3 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group3 <= sys_cfg_ad_group3;
    sys_cfg_da_group3 <= sys_cfg_da_group3;
  end  
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group4_sel)
  begin
    sys_cfg_ad_group4 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group4 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group4 <= sys_cfg_ad_group4;
    sys_cfg_da_group4 <= sys_cfg_da_group4;
  end  
end

always @(posedge clk) 
begin
  if(rcv_buffer_rd_data_vld_d1 && sys_cfg_group5_sel)
  begin
    sys_cfg_ad_group5 <= rcv_buffer_rd_data[BUFFER_DW-1:CFG_DW];
    sys_cfg_da_group5 <= rcv_buffer_rd_data[CFG_DW-1:0]        ;
  end
  else
  begin
    sys_cfg_ad_group5 <= sys_cfg_ad_group5;
    sys_cfg_da_group5 <= sys_cfg_da_group5;
  end  
end

always @(posedge clk) 
begin
  case(sys_cfg_ad_group0)
    ADDR_ALPG_BASE_ADD : cfg_alpg_base_addr <= sys_cfg_da_group0[DDR_AW-1:0]            ;
    ADDR_ALPG_DATA_NUM : cfg_alpg_data_num  <= sys_cfg_da_group0[DATA_NUM_DW-1:0]       ;
    ADDR_ALPG_DATA_TYPE: cfg_alpg_data_type <= sys_cfg_da_group0[DATA_TYPE_DW-1:0]      ;
    ADDR_ALPG_MEM_COPR : cfg_alpg_mem_copr  <= sys_cfg_da_group0[MEM_COPR_DW-1:0]       ;
    ADDR_ALPG_ADDR_D0  : cfg_alpg_addr_d0   <= sys_cfg_da_group0[DDR_AW-1:0]            ;
    ADDR_ALPG_ADDR_D1  : cfg_alpg_addr_d1   <= sys_cfg_da_group0[DDR_AW-1:0]            ;
    ADDR_ALPG_ADDR_P   : cfg_alpg_addr_p    <= sys_cfg_da_group0[DDR_AW-1:0]            ;
    ADDR_ALPG_MEM_SIZE : cfg_alpg_mem_size  <= sys_cfg_da_group0[DATA_NUM_DW-1:0]       ;
    ADDR_ALPG_START_PC : alpg_start_pc      <= sys_cfg_da_group0[PC_DW-1:0]             ;
    ADDR_ALPG_RUN_MOD  : cfg_alpg_run_mod   <= sys_cfg_da_group0[MOD_DW-1:0]            ;
    ADDR_ALPG_IDX_MOD  : cfg_alpg_idx_mod   <= sys_cfg_da_group0[MOD_DW-1:0]            ;
    ADDR_ALPG_MSKSTB   : cfg_alpg_msktb     <= sys_cfg_da_group0[MSKTB_DW-1:0]          ;
    ADDR_ALPG_X        : cfg_alpg_x         <= sys_cfg_da_group0[X_AW-1:0]              ;
    ADDR_ALPG_Y        : cfg_alpg_y         <= sys_cfg_da_group0[Y_AW-1:0]              ;
    ADDR_ALPG_Z        : cfg_alpg_z         <= sys_cfg_da_group0[Z_AW-1:0]              ;
    ADDR_ALPG_XMAX     : cfg_alpg_x_max     <= sys_cfg_da_group0[X_AW-1:0]              ;
    ADDR_ALPG_YMAX     : cfg_alpg_y_max     <= sys_cfg_da_group0[Y_AW-1:0]              ;
    ADDR_ALPG_ZMAX     : cfg_alpg_z_max     <= sys_cfg_da_group0[Z_AW-1:0]              ;
    ADDR_ALPG_TP       : cfg_alpg_tp        <= sys_cfg_da_group0[TP_DW-1:0]             ;
    ADDR_ALPG_CFLAG    : cfg_alpg_cflg      <= sys_cfg_da_group0[REG_NUM2-1:0]          ;
    ADDR_ALPG_ME       : cfg_alpg_me        <= sys_cfg_da_group0[0]                     ;
    ADDR_ALPG_PSTA     : cfg_alpg_psta      <= sys_cfg_da_group0[PSTA_DW-1:0]           ;
    ADDR_ALPG_MSTA     : cfg_alpg_msta      <= sys_cfg_da_group0[MSTA_DW-1:0]           ;
    ADDR_ALPG_FMT_C0   : cfg_alpg_fmt_c0    <= sys_cfg_da_group0[FMT_NUM-1:0]           ;
    ADDR_ALPG_FMT_C1   : cfg_alpg_fmt_c1    <= sys_cfg_da_group0[FMT_NUM-1:0]           ;
    ADDR_ALPG_FMT_D0   : cfg_alpg_fmt_d0    <= sys_cfg_da_group0[FMT_NUM-1:0]           ;
  default:
  begin
    cfg_alpg_base_addr <= cfg_alpg_base_addr ;
    cfg_alpg_data_num  <= cfg_alpg_data_num  ;
    cfg_alpg_data_type <= cfg_alpg_data_type ;
    cfg_alpg_mem_copr  <= cfg_alpg_mem_copr  ;
    cfg_alpg_addr_d0   <= cfg_alpg_addr_d0   ;
    cfg_alpg_addr_d1   <= cfg_alpg_addr_d1   ;
    cfg_alpg_addr_p    <= cfg_alpg_addr_p    ;
    cfg_alpg_mem_size  <= cfg_alpg_mem_size  ;
    alpg_start_pc  <= alpg_start_pc  ;
    cfg_alpg_run_mod   <= cfg_alpg_run_mod   ;
    cfg_alpg_idx_mod   <= cfg_alpg_idx_mod   ;
    cfg_alpg_msktb     <= cfg_alpg_msktb     ;
    cfg_alpg_x         <= cfg_alpg_x         ;
    cfg_alpg_y         <= cfg_alpg_y         ;
    cfg_alpg_z         <= cfg_alpg_z         ;
    cfg_alpg_x_max     <= cfg_alpg_x_max     ;
    cfg_alpg_y_max     <= cfg_alpg_y_max     ;
    cfg_alpg_z_max     <= cfg_alpg_z_max     ;
    cfg_alpg_tp        <= cfg_alpg_tp        ;
    cfg_alpg_cflg      <= cfg_alpg_cflg      ;
    cfg_alpg_me        <= cfg_alpg_me        ;
    cfg_alpg_psta      <= cfg_alpg_psta      ;
    cfg_alpg_msta      <= cfg_alpg_msta      ;
    cfg_alpg_fmt_c0    <= cfg_alpg_fmt_c0    ;
    cfg_alpg_fmt_c1    <= cfg_alpg_fmt_c1    ;
    cfg_alpg_fmt_d0    <= cfg_alpg_fmt_d0    ;
  end
  endcase
end

always @(posedge clk) 
begin
  case(sys_cfg_ad_group1)
    ADDR_ALPG_INDX0    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-15)-1:INDX_DW*(REG_NUM1-16)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-15)-1:INDX_DW*(REG_NUM1-16)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX1    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-14)-1:INDX_DW*(REG_NUM1-15)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-14)-1:INDX_DW*(REG_NUM1-15)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX2    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-13)-1:INDX_DW*(REG_NUM1-14)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-13)-1:INDX_DW*(REG_NUM1-14)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX3    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-12)-1:INDX_DW*(REG_NUM1-13)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-12)-1:INDX_DW*(REG_NUM1-13)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX4    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-11)-1:INDX_DW*(REG_NUM1-12)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-11)-1:INDX_DW*(REG_NUM1-12)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX5    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-10)-1:INDX_DW*(REG_NUM1-11)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-10)-1:INDX_DW*(REG_NUM1-11)]  <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX6    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-9)-1:INDX_DW*(REG_NUM1-10)]   <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-9)-1:INDX_DW*(REG_NUM1-10)]   <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX7    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-8)-1:INDX_DW*(REG_NUM1-9)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-8)-1:INDX_DW*(REG_NUM1-9)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX8    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-7)-1:INDX_DW*(REG_NUM1-8)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-7)-1:INDX_DW*(REG_NUM1-8)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX9    :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-6)-1:INDX_DW*(REG_NUM1-7)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-6)-1:INDX_DW*(REG_NUM1-7)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX10   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-5)-1:INDX_DW*(REG_NUM1-6)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-5)-1:INDX_DW*(REG_NUM1-6)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX11   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-4)-1:INDX_DW*(REG_NUM1-5)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-4)-1:INDX_DW*(REG_NUM1-5)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX12   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-3)-1:INDX_DW*(REG_NUM1-4)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-3)-1:INDX_DW*(REG_NUM1-4)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX13   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-2)-1:INDX_DW*(REG_NUM1-3)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-2)-1:INDX_DW*(REG_NUM1-3)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX14   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-1)-1:INDX_DW*(REG_NUM1-2)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*(REG_NUM1-1)-1:INDX_DW*(REG_NUM1-2)]    <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_INDX15   :
      begin
        if(cfg_alpg_idx_mod)
        begin
          cfg_alpg_indx_bus[INDX_DW*REG_NUM1-1:INDX_DW*(REG_NUM1-1)]        <= sys_cfg_da_group1[CFG_DW-1:0] + 'd1;
        end
        else
        begin
          cfg_alpg_indx_bus[INDX_DW*REG_NUM1-1:INDX_DW*(REG_NUM1-1)]        <= sys_cfg_da_group1[CFG_DW-1:0] + 'd2;        
        end  
      end  
      ADDR_ALPG_TPH0     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-31)-1:TP_DW*(REG_NUM2-32)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH1     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-30)-1:TP_DW*(REG_NUM2-31)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH2     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-29)-1:TP_DW*(REG_NUM2-30)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH3     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-28)-1:TP_DW*(REG_NUM2-29)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH4     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-27)-1:TP_DW*(REG_NUM2-28)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH5     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-26)-1:TP_DW*(REG_NUM2-27)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH6     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-25)-1:TP_DW*(REG_NUM2-26)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH7     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-24)-1:TP_DW*(REG_NUM2-25)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH8     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-23)-1:TP_DW*(REG_NUM2-24)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH9     : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-22)-1:TP_DW*(REG_NUM2-23)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH10    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-21)-1:TP_DW*(REG_NUM2-22)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH11    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-20)-1:TP_DW*(REG_NUM2-21)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH12    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-19)-1:TP_DW*(REG_NUM2-20)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH13    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-18)-1:TP_DW*(REG_NUM2-19)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH14    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-17)-1:TP_DW*(REG_NUM2-18)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH15    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-16)-1:TP_DW*(REG_NUM2-17)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH16    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-15)-1:TP_DW*(REG_NUM2-16)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH17    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-14)-1:TP_DW*(REG_NUM2-15)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH18    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-13)-1:TP_DW*(REG_NUM2-14)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH19    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-12)-1:TP_DW*(REG_NUM2-13)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH20    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-11)-1:TP_DW*(REG_NUM2-12)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH21    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-10)-1:TP_DW*(REG_NUM2-11)]       <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH22    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-9)-1:TP_DW*(REG_NUM2-10)]        <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH23    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-8)-1:TP_DW*(REG_NUM2-9)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH24    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-7)-1:TP_DW*(REG_NUM2-8)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH25    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-6)-1:TP_DW*(REG_NUM2-7)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH26    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-5)-1:TP_DW*(REG_NUM2-6)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH27    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-4)-1:TP_DW*(REG_NUM2-5)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH28    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-3)-1:TP_DW*(REG_NUM2-4)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH29    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-2)-1:TP_DW*(REG_NUM2-3)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH30    : cfg_alpg_tph_bus[TP_DW*(REG_NUM2-1)-1:TP_DW*(REG_NUM2-2)]         <= sys_cfg_da_group1[TP_DW-1:0]   ;
      ADDR_ALPG_TPH31    : cfg_alpg_tph_bus[TP_DW*REG_NUM2-1:TP_DW*(REG_NUM2-1)]             <= sys_cfg_da_group1[TP_DW-1:0]   ;
    default:
    begin
      cfg_alpg_indx_bus  <= cfg_alpg_indx_bus  ;
      cfg_alpg_tph_bus   <= cfg_alpg_tph_bus   ;
    end 
  endcase
end

always @(posedge clk) 
begin
  case (sys_cfg_ad_group2)
    ADDR_ALPG_D0       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-15)-1:TP_DW*(REG_NUM1-16)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D1       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-14)-1:TP_DW*(REG_NUM1-15)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D2       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-13)-1:TP_DW*(REG_NUM1-14)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D3       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-12)-1:TP_DW*(REG_NUM1-13)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D4       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-11)-1:TP_DW*(REG_NUM1-12)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D5       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-10)-1:TP_DW*(REG_NUM1-11)]      <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D6       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-9)-1:TP_DW*(REG_NUM1-10)]       <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D7       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-8)-1:TP_DW*(REG_NUM1-9)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D8       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-7)-1:TP_DW*(REG_NUM1-8)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D9       : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-6)-1:TP_DW*(REG_NUM1-7)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D10      : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-5)-1:TP_DW*(REG_NUM1-6)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D11      : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-4)-1:TP_DW*(REG_NUM1-5)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D12      : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-3)-1:TP_DW*(REG_NUM1-4)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D13      : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-2)-1:TP_DW*(REG_NUM1-3)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D14      : cfg_alpg_dreg_bus[TP_DW*(REG_NUM1-1)-1:TP_DW*(REG_NUM1-2)]        <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_D15      : cfg_alpg_dreg_bus[TP_DW*REG_NUM1-1:TP_DW*(REG_NUM1-1)]            <= sys_cfg_da_group2[TP_DW-1:0]   ;
    ADDR_ALPG_Q0       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-7)-1:MSTA_DW*(REG_NUM0-8)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q1       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-6)-1:MSTA_DW*(REG_NUM0-7)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q2       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-5)-1:MSTA_DW*(REG_NUM0-6)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q3       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-4)-1:MSTA_DW*(REG_NUM0-5)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q4       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-3)-1:MSTA_DW*(REG_NUM0-4)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q5       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-2)-1:MSTA_DW*(REG_NUM0-3)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q6       : cfg_alpg_qreg_bus[MSTA_DW*(REG_NUM0-1)-1:MSTA_DW*(REG_NUM0-2)]    <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_Q7       : cfg_alpg_qreg_bus[MSTA_DW*REG_NUM0-1:MSTA_DW*(REG_NUM0-1)]        <= sys_cfg_da_group2[MSTA_DW-1:0] ;
    ADDR_ALPG_P0       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-7)-1:PSTA_DW*(REG_NUM0-8)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P1       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-6)-1:PSTA_DW*(REG_NUM0-7)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P2       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-5)-1:PSTA_DW*(REG_NUM0-6)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P3       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-4)-1:PSTA_DW*(REG_NUM0-5)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P4       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-3)-1:PSTA_DW*(REG_NUM0-4)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P5       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-2)-1:PSTA_DW*(REG_NUM0-3)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P6       : cfg_alpg_preg_bus[PSTA_DW*(REG_NUM0-1)-1:PSTA_DW*(REG_NUM0-2)]    <= sys_cfg_da_group2[PSTA_DW-1:0] ;
    ADDR_ALPG_P7       : cfg_alpg_preg_bus[PSTA_DW*REG_NUM0-1:PSTA_DW*(REG_NUM0-1)]        <= sys_cfg_da_group2[PSTA_DW-1:0] ;     
    default: 
    begin
      cfg_alpg_dreg_bus  <= cfg_alpg_dreg_bus  ;
      cfg_alpg_qreg_bus  <= cfg_alpg_qreg_bus  ;
      cfg_alpg_preg_bus  <= cfg_alpg_preg_bus  ;
    end
  endcase
end

always @(posedge clk) 
begin
  case (sys_cfg_ad_group3)
    ADDR_ALPG_RATE0    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_0  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_0  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_0  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_0  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_0  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_0  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_0  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_0  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_0  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R0   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F0   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_STRB0    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-7)-1:RATE_DW*(REG_NUM0-8)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_RATE1    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_1  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_1  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_1  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_1  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_1  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_1  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_1  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_1  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_1  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R1   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F1   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_STRB1    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-6)-1:RATE_DW*(REG_NUM0-7)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_RATE2    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_2  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_2  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_2  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_2  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_2  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_2  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_2  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_2  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_2  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R2   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F2   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_STRB2    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-5)-1:RATE_DW*(REG_NUM0-6)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_RATE3    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_3  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_3  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_3  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_3  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_3  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_3  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_3  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_3  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_3  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R3   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F3   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]   <= sys_cfg_da_group3[RATE_DW-1:0] ;
    ADDR_ALPG_STRB3    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-5)]    <= sys_cfg_da_group3[RATE_DW-1:0] ;
    default: 
    begin
      cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)]  <= cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)]  ;
      cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] <= cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)] ;
      cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)]  <= cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-4)-1:RATE_DW*(REG_NUM0-8)]  ;      
    end
  endcase
end

always @(posedge clk) 
begin
  case (sys_cfg_ad_group4)
    ADDR_ALPG_RATE4    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_4  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_4  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_4  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_4  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_4  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_4  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_4  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_4  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_4  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R4   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F4   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_STRB4    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-3)-1:RATE_DW*(REG_NUM0-4)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_RATE5    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_5  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_5  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_5  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_5  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_5  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_5  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_5  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_5  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_5  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R5   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F5   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_STRB5    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-2)-1:RATE_DW*(REG_NUM0-3)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_RATE6    : cfg_alpg_rate_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_6  : cfg_alpg_aclk1_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_6  : cfg_alpg_aclk2_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_6  : cfg_alpg_aclk3_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_6  : cfg_alpg_bclk1_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_6  : cfg_alpg_bclk2_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_6  : cfg_alpg_bclk3_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_6  : cfg_alpg_cclk1_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_6  : cfg_alpg_cclk2_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_6  : cfg_alpg_cclk3_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R6   : cfg_alpg_dre_r_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F6   : cfg_alpg_dre_f_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]   <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_STRB6    : cfg_alpg_strb_bus[RATE_DW*(REG_NUM0-1)-1:RATE_DW*(REG_NUM0-2)]    <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_RATE7    : cfg_alpg_rate_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]        <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK1_7  : cfg_alpg_aclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK2_7  : cfg_alpg_aclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_ACLK3_7  : cfg_alpg_aclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK1_7  : cfg_alpg_bclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK2_7  : cfg_alpg_bclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_BCLK3_7  : cfg_alpg_bclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK1_7  : cfg_alpg_cclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK2_7  : cfg_alpg_cclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_CCLK3_7  : cfg_alpg_cclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_R7   : cfg_alpg_dre_r_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_DRE_F7   : cfg_alpg_dre_f_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]       <= sys_cfg_da_group4[RATE_DW-1:0] ;
    ADDR_ALPG_STRB7    : cfg_alpg_strb_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-1)]        <= sys_cfg_da_group4[RATE_DW-1:0] ;
  default:
  begin
    cfg_alpg_rate_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)]  <= cfg_alpg_rate_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)]  ;
    cfg_alpg_aclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_aclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_aclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_aclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_aclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_aclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_bclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_bclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_bclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_bclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_bclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_bclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_cclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_cclk1_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_cclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_cclk2_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_cclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_cclk3_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_dre_r_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_dre_r_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_dre_f_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] <= cfg_alpg_dre_f_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)] ;
    cfg_alpg_strb_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)]  <= cfg_alpg_strb_bus[RATE_DW*REG_NUM0-1:RATE_DW*(REG_NUM0-4)]  ;    
  end
  endcase
end

always @(posedge clk) 
begin
  case (sys_cfg_ad_group5)
    ADDR_ALPG_AS0L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-7)-1:AS_DW*(REG_NUM0-8)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS0H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-7)-1:AS_DW*(REG_NUM0-8)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS1L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-6)-1:AS_DW*(REG_NUM0-7)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS1H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-6)-1:AS_DW*(REG_NUM0-7)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS2L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-5)-1:AS_DW*(REG_NUM0-6)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS2H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-5)-1:AS_DW*(REG_NUM0-6)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS3L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-4)-1:AS_DW*(REG_NUM0-5)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS3H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-4)-1:AS_DW*(REG_NUM0-5)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS4L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-3)-1:AS_DW*(REG_NUM0-4)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS4H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-3)-1:AS_DW*(REG_NUM0-4)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS5L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-2)-1:AS_DW*(REG_NUM0-3)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS5H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-2)-1:AS_DW*(REG_NUM0-3)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS6L     : cfg_alpg_asl_bus[AS_DW*(REG_NUM0-1)-1:AS_DW*(REG_NUM0-2)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS6H     : cfg_alpg_ash_bus[AS_DW*(REG_NUM0-1)-1:AS_DW*(REG_NUM0-2)]         <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS7L     : cfg_alpg_asl_bus[AS_DW*REG_NUM0-1:AS_DW*(REG_NUM0-1)]             <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AS7H     : cfg_alpg_ash_bus[AS_DW*REG_NUM0-1:AS_DW*(REG_NUM0-1)]             <= sys_cfg_da_group5[AS_DW-1:0]   ;
    ADDR_ALPG_AFM0     : cfg_alpg_afm_bus[AFM_DW*(AFM_NUM-5)-1:AFM_DW*(AFM_NUM-6)]         <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_AFM1     : cfg_alpg_afm_bus[AFM_DW*(AFM_NUM-4)-1:AFM_DW*(AFM_NUM-5)]         <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_AFM2     : cfg_alpg_afm_bus[AFM_DW*(AFM_NUM-3)-1:AFM_DW*(AFM_NUM-4)]         <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_AFM3     : cfg_alpg_afm_bus[AFM_DW*(AFM_NUM-2)-1:AFM_DW*(AFM_NUM-3)]         <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_AFM4     : cfg_alpg_afm_bus[AFM_DW*(AFM_NUM-1)-1:AFM_DW*(AFM_NUM-2)]         <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_AFM5     : cfg_alpg_afm_bus[AFM_DW*AFM_NUM-1:AFM_DW*(AFM_NUM-1)]             <= sys_cfg_da_group5[AFM_DW-1:0]  ;
    ADDR_ALPG_BAR      : cfg_alpg_bar                                                      <= sys_cfg_da_group5[PC_DW-1:0]   ;
    default: 
    begin
      cfg_alpg_ash_bus   <= cfg_alpg_ash_bus   ;
      cfg_alpg_asl_bus   <= cfg_alpg_asl_bus   ;
      cfg_alpg_afm_bus   <= cfg_alpg_afm_bus   ;
      cfg_alpg_bar       <= cfg_alpg_bar       ;
    end
  endcase
end
//=======================================cfg send @sys_clk========================================
reg send_cfg_flag = 'd0;
//reg send_cfg_done = 'd0;

always @(posedge clk) 
begin
  if(send_cfg_done)
  begin
    send_cfg_flag <= 'd0;
  end
  else if(pat_reg_rd_done)
  begin
    send_cfg_flag <= 'd1;
  end
  else
  begin
    send_cfg_flag <= send_cfg_flag;
  end
end

localparam WR_RO_REG_NUM = 253;

reg [CFG_AW-1:0] wr_ro_reg_addr [0:WR_RO_REG_NUM-1];
reg [CFG_DW-1:0] wr_ro_reg_data [0:WR_RO_REG_NUM-1];

initial
begin
  wr_ro_reg_addr[0]   = ADDR_ALPG_BASE_ADD;
  wr_ro_reg_addr[1]   = ADDR_ALPG_DATA_NUM;
  wr_ro_reg_addr[2]   = ADDR_ALPG_DATA_TYPE;
  wr_ro_reg_addr[3]   = ADDR_ALPG_MEM_COPR;
  wr_ro_reg_addr[4]   = ADDR_ALPG_ADDR_D0;
  wr_ro_reg_addr[5]   = ADDR_ALPG_ADDR_D1;
  wr_ro_reg_addr[6]   = ADDR_ALPG_ADDR_P;
  wr_ro_reg_addr[7]   = ADDR_ALPG_MEM_SIZE;
  wr_ro_reg_addr[8]   = ADDR_ALPG_START_PC;
  wr_ro_reg_addr[9]   = ADDR_ALPG_END_PC;
  wr_ro_reg_addr[10]  = ADDR_ALPG_FBC0;
  wr_ro_reg_addr[11]  = ADDR_ALPG_FBC1;
  wr_ro_reg_addr[12]  = ADDR_ALPG_FBC2;
  wr_ro_reg_addr[13]  = ADDR_ALPG_FBC3;
  wr_ro_reg_addr[14]  = ADDR_ALPG_FBC4;
  wr_ro_reg_addr[15]  = ADDR_ALPG_FBC5;
  wr_ro_reg_addr[16]  = ADDR_ALPG_FBC6;
  wr_ro_reg_addr[17]  = ADDR_ALPG_FBC7;
  wr_ro_reg_addr[18]  = ADDR_ALPG_FBC8;
  wr_ro_reg_addr[19]  = ADDR_ALPG_FBC9;
  wr_ro_reg_addr[20]  = ADDR_ALPG_FBC10;
  wr_ro_reg_addr[21]  = ADDR_ALPG_FBC11;
  wr_ro_reg_addr[22]  = ADDR_ALPG_FBC12;
  wr_ro_reg_addr[23]  = ADDR_ALPG_FBC13;
  wr_ro_reg_addr[24]  = ADDR_ALPG_FBC14;
  wr_ro_reg_addr[25]  = ADDR_ALPG_FBC15;
  wr_ro_reg_addr[26]  = ADDR_ALPG_FSR;
  wr_ro_reg_addr[27]  = ADDR_ALPG_MFLG;
  wr_ro_reg_addr[28]  = ADDR_ALPG_RUN_MOD;
  wr_ro_reg_addr[29]  = ADDR_ALPG_IDX_MOD;
  wr_ro_reg_addr[30]  = ADDR_ALPG_MSKSTB;
  wr_ro_reg_addr[31]  = ADDR_ALPG_X;
  wr_ro_reg_addr[32]  = ADDR_ALPG_Y;
  wr_ro_reg_addr[33]  = ADDR_ALPG_Z;
  wr_ro_reg_addr[34]  = ADDR_ALPG_XMAX;
  wr_ro_reg_addr[35]  = ADDR_ALPG_YMAX;
  wr_ro_reg_addr[36]  = ADDR_ALPG_ZMAX;
  wr_ro_reg_addr[37]  = ADDR_ALPG_TP;
  wr_ro_reg_addr[38]  = ADDR_ALPG_CFLAG;
  wr_ro_reg_addr[39]  = ADDR_ALPG_ME;
  wr_ro_reg_addr[40]  = ADDR_ALPG_PSTA;
  wr_ro_reg_addr[41]  = ADDR_ALPG_MSTA;
  wr_ro_reg_addr[42]  = ADDR_ALPG_FMT_C0;
  wr_ro_reg_addr[43]  = ADDR_ALPG_FMT_C1;
  wr_ro_reg_addr[44]  = ADDR_ALPG_FMT_D0;
  wr_ro_reg_addr[45]  = ADDR_ALPG_INDX0;
  wr_ro_reg_addr[46]  = ADDR_ALPG_INDX1;
  wr_ro_reg_addr[47]  = ADDR_ALPG_INDX2;
  wr_ro_reg_addr[48]  = ADDR_ALPG_INDX3;
  wr_ro_reg_addr[49]  = ADDR_ALPG_INDX4;
  wr_ro_reg_addr[50]  = ADDR_ALPG_INDX5;
  wr_ro_reg_addr[51]  = ADDR_ALPG_INDX6;
  wr_ro_reg_addr[52]  = ADDR_ALPG_INDX7;
  wr_ro_reg_addr[53]  = ADDR_ALPG_INDX8;
  wr_ro_reg_addr[54]  = ADDR_ALPG_INDX9;
  wr_ro_reg_addr[55]  = ADDR_ALPG_INDX10;
  wr_ro_reg_addr[56]  = ADDR_ALPG_INDX11;
  wr_ro_reg_addr[57]  = ADDR_ALPG_INDX12;
  wr_ro_reg_addr[58]  = ADDR_ALPG_INDX13;
  wr_ro_reg_addr[59]  = ADDR_ALPG_INDX14;
  wr_ro_reg_addr[60]  = ADDR_ALPG_INDX15;
  wr_ro_reg_addr[61]  = ADDR_ALPG_TPH0;
  wr_ro_reg_addr[62]  = ADDR_ALPG_TPH1;
  wr_ro_reg_addr[63]  = ADDR_ALPG_TPH2;
  wr_ro_reg_addr[64]  = ADDR_ALPG_TPH3;
  wr_ro_reg_addr[65]  = ADDR_ALPG_TPH4;
  wr_ro_reg_addr[66]  = ADDR_ALPG_TPH5;
  wr_ro_reg_addr[67]  = ADDR_ALPG_TPH6;
  wr_ro_reg_addr[68]  = ADDR_ALPG_TPH7;
  wr_ro_reg_addr[69]  = ADDR_ALPG_TPH8;
  wr_ro_reg_addr[70]  = ADDR_ALPG_TPH9;
  wr_ro_reg_addr[71]  = ADDR_ALPG_TPH10;
  wr_ro_reg_addr[72]  = ADDR_ALPG_TPH11;
  wr_ro_reg_addr[73]  = ADDR_ALPG_TPH12;
  wr_ro_reg_addr[74]  = ADDR_ALPG_TPH13;
  wr_ro_reg_addr[75]  = ADDR_ALPG_TPH14;
  wr_ro_reg_addr[76]  = ADDR_ALPG_TPH15;
  wr_ro_reg_addr[77]  = ADDR_ALPG_TPH16;
  wr_ro_reg_addr[78]  = ADDR_ALPG_TPH17;
  wr_ro_reg_addr[79]  = ADDR_ALPG_TPH18;
  wr_ro_reg_addr[80]  = ADDR_ALPG_TPH19;
  wr_ro_reg_addr[81]  = ADDR_ALPG_TPH20;
  wr_ro_reg_addr[82]  = ADDR_ALPG_TPH21;
  wr_ro_reg_addr[83]  = ADDR_ALPG_TPH22;
  wr_ro_reg_addr[84]  = ADDR_ALPG_TPH23;
  wr_ro_reg_addr[85]  = ADDR_ALPG_TPH24;
  wr_ro_reg_addr[86]  = ADDR_ALPG_TPH25;
  wr_ro_reg_addr[87]  = ADDR_ALPG_TPH26;
  wr_ro_reg_addr[88]  = ADDR_ALPG_TPH27;
  wr_ro_reg_addr[89]  = ADDR_ALPG_TPH28;
  wr_ro_reg_addr[90]  = ADDR_ALPG_TPH29;
  wr_ro_reg_addr[91]  = ADDR_ALPG_TPH30;
  wr_ro_reg_addr[92]  = ADDR_ALPG_TPH31;
  wr_ro_reg_addr[93]  = ADDR_ALPG_D0;
  wr_ro_reg_addr[94]  = ADDR_ALPG_D1;
  wr_ro_reg_addr[95]  = ADDR_ALPG_D2;
  wr_ro_reg_addr[96]  = ADDR_ALPG_D3;
  wr_ro_reg_addr[97]  = ADDR_ALPG_D4;
  wr_ro_reg_addr[98]  = ADDR_ALPG_D5;
  wr_ro_reg_addr[99]  = ADDR_ALPG_D6;
  wr_ro_reg_addr[100] = ADDR_ALPG_D7;
  wr_ro_reg_addr[101] = ADDR_ALPG_D8;
  wr_ro_reg_addr[102] = ADDR_ALPG_D9;
  wr_ro_reg_addr[103] = ADDR_ALPG_D10;
  wr_ro_reg_addr[104] = ADDR_ALPG_D11;
  wr_ro_reg_addr[105] = ADDR_ALPG_D12;
  wr_ro_reg_addr[106] = ADDR_ALPG_D13;
  wr_ro_reg_addr[107] = ADDR_ALPG_D14;
  wr_ro_reg_addr[108] = ADDR_ALPG_D15;
  wr_ro_reg_addr[109] = ADDR_ALPG_Q0;
  wr_ro_reg_addr[110] = ADDR_ALPG_Q1;
  wr_ro_reg_addr[111] = ADDR_ALPG_Q2;
  wr_ro_reg_addr[112] = ADDR_ALPG_Q3;
  wr_ro_reg_addr[113] = ADDR_ALPG_Q4;
  wr_ro_reg_addr[114] = ADDR_ALPG_Q5;
  wr_ro_reg_addr[115] = ADDR_ALPG_Q6;
  wr_ro_reg_addr[116] = ADDR_ALPG_Q7;
  wr_ro_reg_addr[117] = ADDR_ALPG_P0;
  wr_ro_reg_addr[118] = ADDR_ALPG_P1;
  wr_ro_reg_addr[119] = ADDR_ALPG_P2;
  wr_ro_reg_addr[120] = ADDR_ALPG_P3;
  wr_ro_reg_addr[121] = ADDR_ALPG_P4;
  wr_ro_reg_addr[122] = ADDR_ALPG_P5;
  wr_ro_reg_addr[123] = ADDR_ALPG_P6;
  wr_ro_reg_addr[124] = ADDR_ALPG_P7;
  wr_ro_reg_addr[125] = ADDR_ALPG_RATE0;
  wr_ro_reg_addr[126] = ADDR_ALPG_ACLK1_0;
  wr_ro_reg_addr[127] = ADDR_ALPG_ACLK2_0;
  wr_ro_reg_addr[128] = ADDR_ALPG_ACLK3_0;
  wr_ro_reg_addr[129] = ADDR_ALPG_BCLK1_0;
  wr_ro_reg_addr[130] = ADDR_ALPG_BCLK2_0;
  wr_ro_reg_addr[131] = ADDR_ALPG_BCLK3_0;
  wr_ro_reg_addr[132] = ADDR_ALPG_CCLK1_0;
  wr_ro_reg_addr[133] = ADDR_ALPG_CCLK2_0;
  wr_ro_reg_addr[134] = ADDR_ALPG_CCLK3_0;
  wr_ro_reg_addr[135] = ADDR_ALPG_DRE_R0;
  wr_ro_reg_addr[136] = ADDR_ALPG_DRE_F0;
  wr_ro_reg_addr[137] = ADDR_ALPG_STRB0;
  wr_ro_reg_addr[138] = ADDR_ALPG_RATE1;
  wr_ro_reg_addr[139] = ADDR_ALPG_ACLK1_1;
  wr_ro_reg_addr[140] = ADDR_ALPG_ACLK2_1;
  wr_ro_reg_addr[141] = ADDR_ALPG_ACLK3_1;
  wr_ro_reg_addr[142] = ADDR_ALPG_BCLK1_1;
  wr_ro_reg_addr[143] = ADDR_ALPG_BCLK2_1;
  wr_ro_reg_addr[144] = ADDR_ALPG_BCLK3_1;
  wr_ro_reg_addr[145] = ADDR_ALPG_CCLK1_1;
  wr_ro_reg_addr[146] = ADDR_ALPG_CCLK2_1;
  wr_ro_reg_addr[147] = ADDR_ALPG_CCLK3_1;
  wr_ro_reg_addr[148] = ADDR_ALPG_DRE_R1;
  wr_ro_reg_addr[149] = ADDR_ALPG_DRE_F1;
  wr_ro_reg_addr[150] = ADDR_ALPG_STRB1;
  wr_ro_reg_addr[151] = ADDR_ALPG_RATE2;
  wr_ro_reg_addr[152] = ADDR_ALPG_ACLK1_2;
  wr_ro_reg_addr[153] = ADDR_ALPG_ACLK2_2;
  wr_ro_reg_addr[154] = ADDR_ALPG_ACLK3_2;
  wr_ro_reg_addr[155] = ADDR_ALPG_BCLK1_2;
  wr_ro_reg_addr[156] = ADDR_ALPG_BCLK2_2;
  wr_ro_reg_addr[157] = ADDR_ALPG_BCLK3_2;
  wr_ro_reg_addr[158] = ADDR_ALPG_CCLK1_2;
  wr_ro_reg_addr[159] = ADDR_ALPG_CCLK2_2;
  wr_ro_reg_addr[160] = ADDR_ALPG_CCLK3_2;
  wr_ro_reg_addr[161] = ADDR_ALPG_DRE_R2;
  wr_ro_reg_addr[162] = ADDR_ALPG_DRE_F2;
  wr_ro_reg_addr[163] = ADDR_ALPG_STRB2;
  wr_ro_reg_addr[164] = ADDR_ALPG_RATE3;
  wr_ro_reg_addr[165] = ADDR_ALPG_ACLK1_3;
  wr_ro_reg_addr[166] = ADDR_ALPG_ACLK2_3;
  wr_ro_reg_addr[167] = ADDR_ALPG_ACLK3_3;
  wr_ro_reg_addr[168] = ADDR_ALPG_BCLK1_3;
  wr_ro_reg_addr[169] = ADDR_ALPG_BCLK2_3;
  wr_ro_reg_addr[170] = ADDR_ALPG_BCLK3_3;
  wr_ro_reg_addr[171] = ADDR_ALPG_CCLK1_3;
  wr_ro_reg_addr[172] = ADDR_ALPG_CCLK2_3;
  wr_ro_reg_addr[173] = ADDR_ALPG_CCLK3_3;
  wr_ro_reg_addr[174] = ADDR_ALPG_DRE_R3;
  wr_ro_reg_addr[175] = ADDR_ALPG_DRE_F3;
  wr_ro_reg_addr[176] = ADDR_ALPG_STRB3;
  wr_ro_reg_addr[177] = ADDR_ALPG_RATE4;
  wr_ro_reg_addr[178] = ADDR_ALPG_ACLK1_4;
  wr_ro_reg_addr[179] = ADDR_ALPG_ACLK2_4;
  wr_ro_reg_addr[180] = ADDR_ALPG_ACLK3_4;
  wr_ro_reg_addr[181] = ADDR_ALPG_BCLK1_4;
  wr_ro_reg_addr[182] = ADDR_ALPG_BCLK2_4;
  wr_ro_reg_addr[183] = ADDR_ALPG_BCLK3_4;
  wr_ro_reg_addr[184] = ADDR_ALPG_CCLK1_4;
  wr_ro_reg_addr[185] = ADDR_ALPG_CCLK2_4;
  wr_ro_reg_addr[186] = ADDR_ALPG_CCLK3_4;
  wr_ro_reg_addr[187] = ADDR_ALPG_DRE_R4;
  wr_ro_reg_addr[188] = ADDR_ALPG_DRE_F4;
  wr_ro_reg_addr[189] = ADDR_ALPG_STRB4;
  wr_ro_reg_addr[190] = ADDR_ALPG_RATE5;
  wr_ro_reg_addr[191] = ADDR_ALPG_ACLK1_5;
  wr_ro_reg_addr[192] = ADDR_ALPG_ACLK2_5;
  wr_ro_reg_addr[193] = ADDR_ALPG_ACLK3_5;
  wr_ro_reg_addr[194] = ADDR_ALPG_BCLK1_5;
  wr_ro_reg_addr[195] = ADDR_ALPG_BCLK2_5;
  wr_ro_reg_addr[196] = ADDR_ALPG_BCLK3_5;
  wr_ro_reg_addr[197] = ADDR_ALPG_CCLK1_5;
  wr_ro_reg_addr[198] = ADDR_ALPG_CCLK2_5;
  wr_ro_reg_addr[199] = ADDR_ALPG_CCLK3_5;
  wr_ro_reg_addr[200] = ADDR_ALPG_DRE_R5;
  wr_ro_reg_addr[201] = ADDR_ALPG_DRE_F5;
  wr_ro_reg_addr[202] = ADDR_ALPG_STRB5;
  wr_ro_reg_addr[203] = ADDR_ALPG_RATE6;
  wr_ro_reg_addr[204] = ADDR_ALPG_ACLK1_6;
  wr_ro_reg_addr[205] = ADDR_ALPG_ACLK2_6;
  wr_ro_reg_addr[206] = ADDR_ALPG_ACLK3_6;
  wr_ro_reg_addr[207] = ADDR_ALPG_BCLK1_6;
  wr_ro_reg_addr[208] = ADDR_ALPG_BCLK2_6;
  wr_ro_reg_addr[209] = ADDR_ALPG_BCLK3_6;
  wr_ro_reg_addr[210] = ADDR_ALPG_CCLK1_6;
  wr_ro_reg_addr[211] = ADDR_ALPG_CCLK2_6;
  wr_ro_reg_addr[212] = ADDR_ALPG_CCLK3_6;
  wr_ro_reg_addr[213] = ADDR_ALPG_DRE_R6;
  wr_ro_reg_addr[214] = ADDR_ALPG_DRE_F6;
  wr_ro_reg_addr[215] = ADDR_ALPG_STRB6;
  wr_ro_reg_addr[216] = ADDR_ALPG_RATE7;
  wr_ro_reg_addr[217] = ADDR_ALPG_ACLK1_7;
  wr_ro_reg_addr[218] = ADDR_ALPG_ACLK2_7;
  wr_ro_reg_addr[219] = ADDR_ALPG_ACLK3_7;
  wr_ro_reg_addr[220] = ADDR_ALPG_BCLK1_7;
  wr_ro_reg_addr[221] = ADDR_ALPG_BCLK2_7;
  wr_ro_reg_addr[222] = ADDR_ALPG_BCLK3_7;
  wr_ro_reg_addr[223] = ADDR_ALPG_CCLK1_7;
  wr_ro_reg_addr[224] = ADDR_ALPG_CCLK2_7;
  wr_ro_reg_addr[225] = ADDR_ALPG_CCLK3_7;
  wr_ro_reg_addr[226] = ADDR_ALPG_DRE_R7;
  wr_ro_reg_addr[227] = ADDR_ALPG_DRE_F7;
  wr_ro_reg_addr[228] = ADDR_ALPG_STRB7;
  wr_ro_reg_addr[229] = ADDR_ALPG_AS0L;
  wr_ro_reg_addr[230] = ADDR_ALPG_AS0H;
  wr_ro_reg_addr[231] = ADDR_ALPG_AS1L;
  wr_ro_reg_addr[232] = ADDR_ALPG_AS1H;
  wr_ro_reg_addr[233] = ADDR_ALPG_AS2L;
  wr_ro_reg_addr[234] = ADDR_ALPG_AS2H;
  wr_ro_reg_addr[235] = ADDR_ALPG_AS3L;
  wr_ro_reg_addr[236] = ADDR_ALPG_AS3H;
  wr_ro_reg_addr[237] = ADDR_ALPG_AS4L;
  wr_ro_reg_addr[238] = ADDR_ALPG_AS4H;
  wr_ro_reg_addr[239] = ADDR_ALPG_AS5L;
  wr_ro_reg_addr[240] = ADDR_ALPG_AS5H;
  wr_ro_reg_addr[241] = ADDR_ALPG_AS6L;
  wr_ro_reg_addr[242] = ADDR_ALPG_AS6H;
  wr_ro_reg_addr[243] = ADDR_ALPG_AS7L;
  wr_ro_reg_addr[244] = ADDR_ALPG_AS7H;
  wr_ro_reg_addr[245] = ADDR_ALPG_AFM0;
  wr_ro_reg_addr[246] = ADDR_ALPG_AFM1;
  wr_ro_reg_addr[247] = ADDR_ALPG_AFM2;
  wr_ro_reg_addr[248] = ADDR_ALPG_AFM3;
  wr_ro_reg_addr[249] = ADDR_ALPG_AFM4;
  wr_ro_reg_addr[250] = ADDR_ALPG_AFM5;
  wr_ro_reg_addr[251] = ADDR_ALPG_BAR;
  wr_ro_reg_addr[252] = ADDR_ALPG_EXIT_SR;
end

reg [7:0] pat_reg_cnt = 'd0;

always @(posedge clk) 
begin
  if(alpg_start || alpg_restart)
  begin
    pat_reg_cnt <= 'd0;
  end
  else if(pattern_reg_data_vld)
  begin
    pat_reg_cnt <= pat_reg_cnt + 'd1;
  end
  else
  begin
    pat_reg_cnt <= pat_reg_cnt;
  end
end

integer i;

always @(posedge clk)
begin
  if(rst)
  begin
    for(i = 0; i < WR_RO_REG_NUM; i = i + 1)
    begin
      wr_ro_reg_data[i] = 'd0;
    end
  end
  else
  begin
    wr_ro_reg_data[0]   = cfg_alpg_base_addr;
    wr_ro_reg_data[1]   = cfg_alpg_data_num;
    wr_ro_reg_data[2]   = cfg_alpg_data_type;
    wr_ro_reg_data[3]   = cfg_alpg_mem_copr;
    wr_ro_reg_data[4]   = cfg_alpg_addr_d0;
    wr_ro_reg_data[5]   = cfg_alpg_addr_d1;
    wr_ro_reg_data[6]   = cfg_alpg_addr_p;
    wr_ro_reg_data[7]   = cfg_alpg_mem_size;
    wr_ro_reg_data[8]   = alpg_start_pc;
    wr_ro_reg_data[9]   = alpg_end_pc;
    wr_ro_reg_data[10]  = alpg_fbc_dut_bus[FBC_SUM_DW*0+:FBC_SUM_DW];
    wr_ro_reg_data[11]  = alpg_fbc_dut_bus[FBC_SUM_DW*1+:FBC_SUM_DW];
    wr_ro_reg_data[12]  = alpg_fbc_dut_bus[FBC_SUM_DW*2+:FBC_SUM_DW];
    wr_ro_reg_data[13]  = alpg_fbc_dut_bus[FBC_SUM_DW*3+:FBC_SUM_DW];
    wr_ro_reg_data[14]  = alpg_fbc_dut_bus[FBC_SUM_DW*4+:FBC_SUM_DW];
    wr_ro_reg_data[15]  = alpg_fbc_dut_bus[FBC_SUM_DW*5+:FBC_SUM_DW];
    wr_ro_reg_data[16]  = alpg_fbc_dut_bus[FBC_SUM_DW*6+:FBC_SUM_DW];
    wr_ro_reg_data[17]  = alpg_fbc_dut_bus[FBC_SUM_DW*7+:FBC_SUM_DW];
    wr_ro_reg_data[18]  = alpg_fbc_dut_bus[FBC_SUM_DW*8+:FBC_SUM_DW];
    wr_ro_reg_data[19]  = alpg_fbc_dut_bus[FBC_SUM_DW*9+:FBC_SUM_DW];
    wr_ro_reg_data[20]  = alpg_fbc_dut_bus[FBC_SUM_DW*10+:FBC_SUM_DW];
    wr_ro_reg_data[21]  = alpg_fbc_dut_bus[FBC_SUM_DW*11+:FBC_SUM_DW];
    wr_ro_reg_data[22]  = alpg_fbc_dut_bus[FBC_SUM_DW*12+:FBC_SUM_DW];
    wr_ro_reg_data[23]  = alpg_fbc_dut_bus[FBC_SUM_DW*13+:FBC_SUM_DW];
    wr_ro_reg_data[24]  = alpg_fbc_dut_bus[FBC_SUM_DW*14+:FBC_SUM_DW];
    wr_ro_reg_data[25]  = alpg_fbc_dut_bus[FBC_SUM_DW*15+:FBC_SUM_DW];
    wr_ro_reg_data[26]  = alpg_fsr;
    wr_ro_reg_data[27]  = alpg_mflg;
    wr_ro_reg_data[28]  = cfg_alpg_run_mod;
    wr_ro_reg_data[29]  = cfg_alpg_idx_mod;
    wr_ro_reg_data[30]  = (pat_reg_cnt == 'd71) ? pattern_reg_data : wr_ro_reg_data[30];//msktb;
    wr_ro_reg_data[31]  = (pat_reg_cnt == 'd1) ? pattern_reg_data : wr_ro_reg_data[31];//x;
    wr_ro_reg_data[32]  = (pat_reg_cnt == 'd2) ? pattern_reg_data : wr_ro_reg_data[32];//y;
    wr_ro_reg_data[33]  = (pat_reg_cnt == 'd3) ? pattern_reg_data : wr_ro_reg_data[33];//z;
    wr_ro_reg_data[34]  = cfg_alpg_x_max;
    wr_ro_reg_data[35]  = cfg_alpg_y_max;
    wr_ro_reg_data[36]  = cfg_alpg_z_max;
    wr_ro_reg_data[37]  = (pat_reg_cnt == 'd0) ? pattern_reg_data : wr_ro_reg_data[37];//tp
    wr_ro_reg_data[38]  = cfg_alpg_cflg;
    wr_ro_reg_data[39]  = (pat_reg_cnt == 'd70) ? pattern_reg_data : wr_ro_reg_data[39];//me;
    wr_ro_reg_data[40]  = (pat_reg_cnt == 'd5) ? pattern_reg_data : wr_ro_reg_data[40];//psta;
    wr_ro_reg_data[41]  = (pat_reg_cnt == 'd4) ? pattern_reg_data : wr_ro_reg_data[41];//msta;
    wr_ro_reg_data[42]  = cfg_alpg_fmt_c0;
    wr_ro_reg_data[43]  = cfg_alpg_fmt_c1;
    wr_ro_reg_data[44]  = cfg_alpg_fmt_d0;
    wr_ro_reg_data[45]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*0+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*0+:INDX_DW]  - 'd1);
    wr_ro_reg_data[46]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*1+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*1+:INDX_DW]  - 'd1);
    wr_ro_reg_data[47]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*2+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*2+:INDX_DW]  - 'd1);
    wr_ro_reg_data[48]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*3+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*3+:INDX_DW]  - 'd1);
    wr_ro_reg_data[49]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*4+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*4+:INDX_DW]  - 'd1);
    wr_ro_reg_data[50]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*5+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*5+:INDX_DW]  - 'd1);
    wr_ro_reg_data[51]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*6+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*6+:INDX_DW]  - 'd1);
    wr_ro_reg_data[52]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*7+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*7+:INDX_DW]  - 'd1);
    wr_ro_reg_data[53]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*8+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*8+:INDX_DW]  - 'd1);
    wr_ro_reg_data[54]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*9+:INDX_DW]  - 'd2) : (cfg_alpg_indx_bus[INDX_DW*9+:INDX_DW]  - 'd1);
    wr_ro_reg_data[55]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*10+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*10+:INDX_DW] - 'd1);
    wr_ro_reg_data[56]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*11+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*11+:INDX_DW] - 'd1);
    wr_ro_reg_data[57]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*12+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*12+:INDX_DW] - 'd1);
    wr_ro_reg_data[58]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*13+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*13+:INDX_DW] - 'd1);
    wr_ro_reg_data[59]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*14+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*14+:INDX_DW] - 'd1);
    wr_ro_reg_data[60]  = (cfg_alpg_idx_mod == 'd0) ? (cfg_alpg_indx_bus[INDX_DW*15+:INDX_DW] - 'd2) : (cfg_alpg_indx_bus[INDX_DW*15+:INDX_DW] - 'd1);
    wr_ro_reg_data[61]  = (pat_reg_cnt == 'd6) ? pattern_reg_data : wr_ro_reg_data[61];//tphn
    wr_ro_reg_data[62]  = (pat_reg_cnt == 'd7) ? pattern_reg_data : wr_ro_reg_data[62];//tphn
    wr_ro_reg_data[63]  = (pat_reg_cnt == 'd8) ? pattern_reg_data : wr_ro_reg_data[63];//tphn
    wr_ro_reg_data[64]  = (pat_reg_cnt == 'd9) ? pattern_reg_data : wr_ro_reg_data[64];//tphn
    wr_ro_reg_data[65]  = (pat_reg_cnt == 'd10) ? pattern_reg_data : wr_ro_reg_data[65];//tphn
    wr_ro_reg_data[66]  = (pat_reg_cnt == 'd11) ? pattern_reg_data : wr_ro_reg_data[66];//tphn
    wr_ro_reg_data[67]  = (pat_reg_cnt == 'd12) ? pattern_reg_data : wr_ro_reg_data[67];//tphn
    wr_ro_reg_data[68]  = (pat_reg_cnt == 'd13) ? pattern_reg_data : wr_ro_reg_data[68];//tphn
    wr_ro_reg_data[69]  = (pat_reg_cnt == 'd14) ? pattern_reg_data : wr_ro_reg_data[69];//tphn
    wr_ro_reg_data[70]  = (pat_reg_cnt == 'd15) ? pattern_reg_data : wr_ro_reg_data[70];//tphn
    wr_ro_reg_data[71]  = (pat_reg_cnt == 'd16) ? pattern_reg_data : wr_ro_reg_data[71];//tphn
    wr_ro_reg_data[72]  = (pat_reg_cnt == 'd17) ? pattern_reg_data : wr_ro_reg_data[72];//tphn
    wr_ro_reg_data[73]  = (pat_reg_cnt == 'd18) ? pattern_reg_data : wr_ro_reg_data[73];//tphn
    wr_ro_reg_data[74]  = (pat_reg_cnt == 'd19) ? pattern_reg_data : wr_ro_reg_data[74];//tphn
    wr_ro_reg_data[75]  = (pat_reg_cnt == 'd20) ? pattern_reg_data : wr_ro_reg_data[75];//tphn
    wr_ro_reg_data[76]  = (pat_reg_cnt == 'd21) ? pattern_reg_data : wr_ro_reg_data[76];//tphn
    wr_ro_reg_data[77]  = (pat_reg_cnt == 'd22) ? pattern_reg_data : wr_ro_reg_data[77];//tphn
    wr_ro_reg_data[78]  = (pat_reg_cnt == 'd23) ? pattern_reg_data : wr_ro_reg_data[78];//tphn
    wr_ro_reg_data[79]  = (pat_reg_cnt == 'd24) ? pattern_reg_data : wr_ro_reg_data[79];//tphn
    wr_ro_reg_data[80]  = (pat_reg_cnt == 'd25) ? pattern_reg_data : wr_ro_reg_data[80];//tphn
    wr_ro_reg_data[81]  = (pat_reg_cnt == 'd26) ? pattern_reg_data : wr_ro_reg_data[81];//tphn
    wr_ro_reg_data[82]  = (pat_reg_cnt == 'd27) ? pattern_reg_data : wr_ro_reg_data[82];//tphn
    wr_ro_reg_data[83]  = (pat_reg_cnt == 'd28) ? pattern_reg_data : wr_ro_reg_data[83];//tphn
    wr_ro_reg_data[84]  = (pat_reg_cnt == 'd29) ? pattern_reg_data : wr_ro_reg_data[84];//tphn
    wr_ro_reg_data[85]  = (pat_reg_cnt == 'd30) ? pattern_reg_data : wr_ro_reg_data[85];//tphn
    wr_ro_reg_data[86]  = (pat_reg_cnt == 'd31) ? pattern_reg_data : wr_ro_reg_data[86];//tphn
    wr_ro_reg_data[87]  = (pat_reg_cnt == 'd32) ? pattern_reg_data : wr_ro_reg_data[87];//tphn
    wr_ro_reg_data[88]  = (pat_reg_cnt == 'd33) ? pattern_reg_data : wr_ro_reg_data[88];//tphn
    wr_ro_reg_data[89]  = (pat_reg_cnt == 'd34) ? pattern_reg_data : wr_ro_reg_data[89];//tphn
    wr_ro_reg_data[90]  = (pat_reg_cnt == 'd35) ? pattern_reg_data : wr_ro_reg_data[90];//tphn
    wr_ro_reg_data[91]  = (pat_reg_cnt == 'd36) ? pattern_reg_data : wr_ro_reg_data[91];//tphn
    wr_ro_reg_data[92]  = (pat_reg_cnt == 'd37) ? pattern_reg_data : wr_ro_reg_data[92];//tphn
    wr_ro_reg_data[93]  = (pat_reg_cnt == 'd38) ? pattern_reg_data : wr_ro_reg_data[93] ;//dreg
    wr_ro_reg_data[94]  = (pat_reg_cnt == 'd39) ? pattern_reg_data : wr_ro_reg_data[94] ;//dreg
    wr_ro_reg_data[95]  = (pat_reg_cnt == 'd40) ? pattern_reg_data : wr_ro_reg_data[95] ;//dreg
    wr_ro_reg_data[96]  = (pat_reg_cnt == 'd41) ? pattern_reg_data : wr_ro_reg_data[96] ;//dreg
    wr_ro_reg_data[97]  = (pat_reg_cnt == 'd42) ? pattern_reg_data : wr_ro_reg_data[97] ;//dreg
    wr_ro_reg_data[98]  = (pat_reg_cnt == 'd43) ? pattern_reg_data : wr_ro_reg_data[98] ;//dreg
    wr_ro_reg_data[99]  = (pat_reg_cnt == 'd44) ? pattern_reg_data : wr_ro_reg_data[99] ;//dreg
    wr_ro_reg_data[100] = (pat_reg_cnt == 'd45) ? pattern_reg_data : wr_ro_reg_data[100];//dreg
    wr_ro_reg_data[101] = (pat_reg_cnt == 'd46) ? pattern_reg_data : wr_ro_reg_data[101];//dreg
    wr_ro_reg_data[102] = (pat_reg_cnt == 'd47) ? pattern_reg_data : wr_ro_reg_data[102];//dreg
    wr_ro_reg_data[103] = (pat_reg_cnt == 'd48) ? pattern_reg_data : wr_ro_reg_data[103];//dreg
    wr_ro_reg_data[104] = (pat_reg_cnt == 'd49) ? pattern_reg_data : wr_ro_reg_data[104];//dreg
    wr_ro_reg_data[105] = (pat_reg_cnt == 'd50) ? pattern_reg_data : wr_ro_reg_data[105];//dreg
    wr_ro_reg_data[106] = (pat_reg_cnt == 'd51) ? pattern_reg_data : wr_ro_reg_data[106];//dreg
    wr_ro_reg_data[107] = (pat_reg_cnt == 'd52) ? pattern_reg_data : wr_ro_reg_data[107];//dreg
    wr_ro_reg_data[108] = (pat_reg_cnt == 'd53) ? pattern_reg_data : wr_ro_reg_data[108];//dreg
    wr_ro_reg_data[109] = (pat_reg_cnt == 'd54) ? pattern_reg_data : wr_ro_reg_data[109];//qreg
    wr_ro_reg_data[110] = (pat_reg_cnt == 'd55) ? pattern_reg_data : wr_ro_reg_data[110];//qreg
    wr_ro_reg_data[111] = (pat_reg_cnt == 'd56) ? pattern_reg_data : wr_ro_reg_data[111];//qreg
    wr_ro_reg_data[112] = (pat_reg_cnt == 'd57) ? pattern_reg_data : wr_ro_reg_data[112];//qreg
    wr_ro_reg_data[113] = (pat_reg_cnt == 'd58) ? pattern_reg_data : wr_ro_reg_data[113];//qreg
    wr_ro_reg_data[114] = (pat_reg_cnt == 'd59) ? pattern_reg_data : wr_ro_reg_data[114];//qreg
    wr_ro_reg_data[115] = (pat_reg_cnt == 'd60) ? pattern_reg_data : wr_ro_reg_data[115];//qreg
    wr_ro_reg_data[116] = (pat_reg_cnt == 'd61) ? pattern_reg_data : wr_ro_reg_data[116];//qreg
    wr_ro_reg_data[117] = (pat_reg_cnt == 'd62) ? pattern_reg_data : wr_ro_reg_data[117];//preg
    wr_ro_reg_data[118] = (pat_reg_cnt == 'd63) ? pattern_reg_data : wr_ro_reg_data[118];//preg
    wr_ro_reg_data[119] = (pat_reg_cnt == 'd64) ? pattern_reg_data : wr_ro_reg_data[119];//preg
    wr_ro_reg_data[120] = (pat_reg_cnt == 'd65) ? pattern_reg_data : wr_ro_reg_data[120];//preg
    wr_ro_reg_data[121] = (pat_reg_cnt == 'd66) ? pattern_reg_data : wr_ro_reg_data[121];//preg
    wr_ro_reg_data[122] = (pat_reg_cnt == 'd67) ? pattern_reg_data : wr_ro_reg_data[122];//preg
    wr_ro_reg_data[123] = (pat_reg_cnt == 'd68) ? pattern_reg_data : wr_ro_reg_data[123];//preg
    wr_ro_reg_data[124] = (pat_reg_cnt == 'd69) ? pattern_reg_data : wr_ro_reg_data[124];//preg
    wr_ro_reg_data[125] = cfg_alpg_rate_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[126] = cfg_alpg_aclk1_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[127] = cfg_alpg_aclk2_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[128] = cfg_alpg_aclk3_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[129] = cfg_alpg_bclk1_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[130] = cfg_alpg_bclk2_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[131] = cfg_alpg_bclk3_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[132] = cfg_alpg_cclk1_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[133] = cfg_alpg_cclk2_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[134] = cfg_alpg_cclk3_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[135] = cfg_alpg_dre_r_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[136] = cfg_alpg_dre_f_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[137] = cfg_alpg_strb_bus[RATE_DW*0+:RATE_DW];
    wr_ro_reg_data[138] = cfg_alpg_rate_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[139] = cfg_alpg_aclk1_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[140] = cfg_alpg_aclk2_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[141] = cfg_alpg_aclk3_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[142] = cfg_alpg_bclk1_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[143] = cfg_alpg_bclk2_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[144] = cfg_alpg_bclk3_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[145] = cfg_alpg_cclk1_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[146] = cfg_alpg_cclk2_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[147] = cfg_alpg_cclk3_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[148] = cfg_alpg_dre_r_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[149] = cfg_alpg_dre_f_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[150] = cfg_alpg_strb_bus[RATE_DW*1+:RATE_DW];
    wr_ro_reg_data[151] = cfg_alpg_rate_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[152] = cfg_alpg_aclk1_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[153] = cfg_alpg_aclk2_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[154] = cfg_alpg_aclk3_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[155] = cfg_alpg_bclk1_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[156] = cfg_alpg_bclk2_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[157] = cfg_alpg_bclk3_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[158] = cfg_alpg_cclk1_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[159] = cfg_alpg_cclk2_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[160] = cfg_alpg_cclk3_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[161] = cfg_alpg_dre_r_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[162] = cfg_alpg_dre_f_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[163] = cfg_alpg_strb_bus[RATE_DW*2+:RATE_DW];
    wr_ro_reg_data[164] = cfg_alpg_rate_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[165] = cfg_alpg_aclk1_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[166] = cfg_alpg_aclk2_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[167] = cfg_alpg_aclk3_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[168] = cfg_alpg_bclk1_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[169] = cfg_alpg_bclk2_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[170] = cfg_alpg_bclk3_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[171] = cfg_alpg_cclk1_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[172] = cfg_alpg_cclk2_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[173] = cfg_alpg_cclk3_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[174] = cfg_alpg_dre_r_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[175] = cfg_alpg_dre_f_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[176] = cfg_alpg_strb_bus[RATE_DW*3+:RATE_DW];
    wr_ro_reg_data[177] = cfg_alpg_rate_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[178] = cfg_alpg_aclk1_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[179] = cfg_alpg_aclk2_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[180] = cfg_alpg_aclk3_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[181] = cfg_alpg_bclk1_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[182] = cfg_alpg_bclk2_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[183] = cfg_alpg_bclk3_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[184] = cfg_alpg_cclk1_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[185] = cfg_alpg_cclk2_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[186] = cfg_alpg_cclk3_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[187] = cfg_alpg_dre_r_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[188] = cfg_alpg_dre_f_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[189] = cfg_alpg_strb_bus[RATE_DW*4+:RATE_DW];
    wr_ro_reg_data[190] = cfg_alpg_rate_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[191] = cfg_alpg_aclk1_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[192] = cfg_alpg_aclk2_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[193] = cfg_alpg_aclk3_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[194] = cfg_alpg_bclk1_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[195] = cfg_alpg_bclk2_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[196] = cfg_alpg_bclk3_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[197] = cfg_alpg_cclk1_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[198] = cfg_alpg_cclk2_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[199] = cfg_alpg_cclk3_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[200] = cfg_alpg_dre_r_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[201] = cfg_alpg_dre_f_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[202] = cfg_alpg_strb_bus[RATE_DW*5+:RATE_DW];
    wr_ro_reg_data[203] = cfg_alpg_rate_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[204] = cfg_alpg_aclk1_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[205] = cfg_alpg_aclk2_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[206] = cfg_alpg_aclk3_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[207] = cfg_alpg_bclk1_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[208] = cfg_alpg_bclk2_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[209] = cfg_alpg_bclk3_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[210] = cfg_alpg_cclk1_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[211] = cfg_alpg_cclk2_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[212] = cfg_alpg_cclk3_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[213] = cfg_alpg_dre_r_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[214] = cfg_alpg_dre_f_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[215] = cfg_alpg_strb_bus[RATE_DW*6+:RATE_DW];
    wr_ro_reg_data[216] = cfg_alpg_rate_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[217] = cfg_alpg_aclk1_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[218] = cfg_alpg_aclk2_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[219] = cfg_alpg_aclk3_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[220] = cfg_alpg_bclk1_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[221] = cfg_alpg_bclk2_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[222] = cfg_alpg_bclk3_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[223] = cfg_alpg_cclk1_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[224] = cfg_alpg_cclk2_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[225] = cfg_alpg_cclk3_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[226] = cfg_alpg_dre_r_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[227] = cfg_alpg_dre_f_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[228] = cfg_alpg_strb_bus[RATE_DW*7+:RATE_DW];
    wr_ro_reg_data[229] = cfg_alpg_ash_bus[AS_DW*0+:AS_DW];
    wr_ro_reg_data[230] = cfg_alpg_ash_bus[AS_DW*1+:AS_DW];
    wr_ro_reg_data[231] = cfg_alpg_asl_bus[AS_DW*0+:AS_DW];
    wr_ro_reg_data[232] = cfg_alpg_asl_bus[AS_DW*1+:AS_DW];
    wr_ro_reg_data[233] = cfg_alpg_ash_bus[AS_DW*2+:AS_DW];
    wr_ro_reg_data[234] = cfg_alpg_ash_bus[AS_DW*3+:AS_DW];
    wr_ro_reg_data[235] = cfg_alpg_asl_bus[AS_DW*2+:AS_DW];
    wr_ro_reg_data[236] = cfg_alpg_asl_bus[AS_DW*3+:AS_DW];
    wr_ro_reg_data[237] = cfg_alpg_ash_bus[AS_DW*4+:AS_DW];
    wr_ro_reg_data[238] = cfg_alpg_ash_bus[AS_DW*5+:AS_DW];
    wr_ro_reg_data[239] = cfg_alpg_asl_bus[AS_DW*4+:AS_DW];
    wr_ro_reg_data[240] = cfg_alpg_asl_bus[AS_DW*5+:AS_DW];
    wr_ro_reg_data[241] = cfg_alpg_ash_bus[AS_DW*6+:AS_DW];
    wr_ro_reg_data[242] = cfg_alpg_ash_bus[AS_DW*7+:AS_DW];
    wr_ro_reg_data[243] = cfg_alpg_asl_bus[AS_DW*6+:AS_DW];
    wr_ro_reg_data[244] = cfg_alpg_asl_bus[AS_DW*7+:AS_DW];
    wr_ro_reg_data[245] = cfg_alpg_afm_bus[AFM_DW*0+:AFM_DW];
    wr_ro_reg_data[246] = cfg_alpg_afm_bus[AFM_DW*1+:AFM_DW];
    wr_ro_reg_data[247] = cfg_alpg_afm_bus[AFM_DW*2+:AFM_DW];
    wr_ro_reg_data[248] = cfg_alpg_afm_bus[AFM_DW*3+:AFM_DW];
    wr_ro_reg_data[249] = cfg_alpg_afm_bus[AFM_DW*4+:AFM_DW];
    wr_ro_reg_data[250] = cfg_alpg_afm_bus[AFM_DW*5+:AFM_DW];
    wr_ro_reg_data[251] = cfg_alpg_bar;
    wr_ro_reg_data[252] = alpg_stop_type;
  end
end

reg [7:0] rd_idx_d1 = 'd0;

// Register read state machine
localparam RD_IDLE     = 3'd0;
localparam RD_PREPARE  = 3'd1;
localparam RD_SEND     = 3'd2;
localparam RD_WAIT     = 3'd3;
localparam RD_DONE     = 3'd4;

reg [2:0] rd_state = RD_IDLE;
reg [7:0] rd_idx = 'd0;
reg [CFG_AW-1:0] rd_addr_reg = 'd0;
reg [CFG_DW-1:0] rd_data_reg = 'd0;
reg rd_vld_reg = 'd0;
reg [7:0] rd_wait_cnt = 'd0;

// Register read state machine @sys_clk
always @(posedge clk or posedge rst)
begin
  if(rst)
  begin
    rd_state <= RD_IDLE;
    rd_idx <= 'd0;
    rd_idx_d1 <= 'd0;
    rd_addr_reg <= 'd0;
    rd_data_reg <= 'd0;
    rd_vld_reg <= 'd0;
    rd_wait_cnt <= 'd0;
    send_cfg_done <= 'd0;
  end
  else
  begin
    rd_idx_d1 <= rd_idx;
    
    case(rd_state)
      RD_IDLE:
      begin
        if(send_cfg_flag)
        begin
          rd_state <= RD_PREPARE;
          rd_idx <= 'd0;
        end
        else
        begin
          rd_state <= RD_IDLE;
        end
      end
      
      RD_PREPARE:
      begin
        if(rd_idx < WR_RO_REG_NUM)
        begin
          rd_addr_reg <= wr_ro_reg_addr[rd_idx];
          rd_data_reg <= wr_ro_reg_data[rd_idx];
          rd_state <= RD_SEND;
        end
        else
        begin
          rd_state <= RD_DONE;
          send_cfg_done <= 1'b1;
        end
      end
      
      RD_SEND:
      begin
        rd_vld_reg <= 1'b1;
        rd_state <= RD_WAIT;
      end
      
      RD_WAIT:
      begin
        rd_vld_reg <= 1'b0;
        if(rd_wait_cnt > 8'd4)  
        begin
          rd_wait_cnt <= 'd0;
          rd_idx <= rd_idx + 1'b1;
          rd_state <= RD_PREPARE;
        end
        else
        begin
          rd_wait_cnt <= rd_wait_cnt + 1'b1;
        end
      end
      
      RD_DONE:
      begin
        rd_vld_reg <= 1'b0;
        rd_state <= RD_IDLE;
        send_cfg_done <= 'd0;
      end
      
      default:
      begin
        rd_state <= RD_IDLE;
      end
    endcase
  end
end

// Simple and reliable CDC synchronization
wire [CFG_AW-1:0] gtp_cfg_addr_gt;
wire [CFG_DW-1:0] gtp_cfg_data_gt;
wire gtp_cfg_vld_gt;

xpm_cdc_array_single #(
   .DEST_SYNC_FF(4),   // DECIMAL; range: 2-10
   .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
   .SIM_ASSERT_CHK(0), // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   .SRC_INPUT_REG(1),  // DECIMAL; 0=do not register input, 1=register input
   .WIDTH(CFG_AW)           // DECIMAL; range: 1-1024
)
xpm_cdc_array_cfg_addr (
   .dest_out(gtp_cfg_addr_gt), // WIDTH-bit output: src_in synchronized to the destination clock domain. This
                        // output is registered.
   .dest_clk(gt_clk), // 1-bit input: Clock signal for the destination clock domain.
   .src_clk(clk),   // 1-bit input: optional; required when SRC_INPUT_REG = 1
   .src_in(rd_addr_reg)      // WIDTH-bit input: Input single-bit array to be synchronized to destination clock
                        // domain. It is assumed that each bit of the array is unrelated to the others. This
                        // is reflected in the constraints applied to this macro. To transfer a binary value
                        // losslessly across the two clock domains, use the XPM_CDC_GRAY macro instead.
);
   xpm_cdc_array_single #(
   .DEST_SYNC_FF(4),   // DECIMAL; range: 2-10
   .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
   .SIM_ASSERT_CHK(0), // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   .SRC_INPUT_REG(1),  // DECIMAL; 0=do not register input, 1=register input
   .WIDTH(CFG_DW)           // DECIMAL; range: 1-1024
)
xpm_cdc_array_cfg_data (
   .dest_out(gtp_cfg_data_gt), // WIDTH-bit output: src_in synchronized to the destination clock domain. This
                        // output is registered.
   .dest_clk(gt_clk), // 1-bit input: Clock signal for the destination clock domain.
   .src_clk(clk),   // 1-bit input: optional; required when SRC_INPUT_REG = 1
   .src_in(rd_data_reg)      // WIDTH-bit input: Input single-bit array to be synchronized to destination clock
                        // domain. It is assumed that each bit of the array is unrelated to the others. This
                        // is reflected in the constraints applied to this macro. To transfer a binary value
                        // losslessly across the two clock domains, use the XPM_CDC_GRAY macro instead.
);
 xpm_cdc_pulse #(
   .DEST_SYNC_FF(4),   // DECIMAL; range: 2-10
   .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
   .REG_OUTPUT(0),     // DECIMAL; 0=disable registered output, 1=enable registered output
   .RST_USED(1),       // DECIMAL; 0=no reset, 1=implement reset
   .SIM_ASSERT_CHK(0)  // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
)
xpm_cdc_pulse_gtp_vld (
   .dest_pulse(gtp_cfg_vld_gt), // 1-bit output: Outputs a pulse the size of one dest_clk period when a pulse
                            // transfer is correctly initiated on src_pulse input. This output is
                            // combinatorial unless REG_OUTPUT is set to 1.
   .dest_clk(gt_clk),     // 1-bit input: Destination clock.
   .dest_rst(rst),     // 1-bit input: optional; required when RST_USED = 1
   .src_clk(clk),       // 1-bit input: Source clock.
   .src_pulse(rd_vld_reg),   // 1-bit input: Rising edge of this signal initiates a pulse transfer to the
                            // destination clock domain. The minimum gap between each pulse transfer must be
                            // at the minimum 2*(larger(src_clk period, dest_clk period)). This is measured
                            // between the falling edge of a src_pulse to the rising edge of the next
                            // src_pulse. This minimum gap will guarantee that each rising edge of src_pulse
                            // will generate a pulse the size of one dest_clk period in the destination
                            // clock domain. When RST_USED = 1, pulse transfers will not be guaranteed while
                            // src_rst and/or dest_rst are asserted.
   .src_rst(rst)        // 1-bit input: optional; required when RST_USED = 1
);

always @(posedge gt_clk or posedge rst)
begin
  if(rst)
  begin
    gtp_cfg_addr <= 'd0;
    gtp_cfg_data <= 'd0;
    gtp_cfg_vld <= 'd0;
  end
  else
  begin
    gtp_cfg_addr <= gtp_cfg_addr_gt;
    gtp_cfg_data <= gtp_cfg_data_gt;
    gtp_cfg_vld <= gtp_cfg_vld_gt;
  end
end



endmodule                                                                  

