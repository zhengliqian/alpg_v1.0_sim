`timescale 1ns/1ps
`define SIM
// Testbench for alpg_top
// - Generates 200 MHz differential fpga clock (fpga_clk_p / fpga_clk_n)
// - Forces internal rx_data_* / rx_data_vld_* / rx_data_sof / rx_data_eof to configure
//   - First: data-flow configuration (upper lanes)
//   - Then: register configuration (lower lanes) via mapping: gtx_cfg_addr = rx_data_bus[31:0], gtx_cfg_data = rx_data_bus[63:32], gtx_cfg_vld = rx_data_vld_bus[0]
// - Finally asserts alpg_start (forced) to start ALPG
// NOTE: If hierarchical signal names differ in your simulation, adjust the `force` targets accordingly.

module alpg_top_tb();

  // Clock inputs to DUT
  reg fpga_clk_p = 1'b0;
  reg fpga_clk_n = 1'b1;
  reg gt_usrclk  = 1'b0;

  // GPIO / control inputs
  reg tx_pck_suspend = 1'b0;
  reg gtx_rst_done   = 1'b1; // assume GTX reset done
  reg [8:0] cfg_num_rx = 9'd0;
  // helper regs used in stimulus
  reg [127:0] db;
  reg [3:0]  vb;
  reg        sof_reg;
  reg        eof_reg;
  // regs for direct internal driving
  reg [63:0] ddr_data_reg;
  reg [1:0]   ddr_vld_reg;
  reg [31:0]  gtx_addr_reg;
  reg [31:0]  gtx_data_reg;
  reg         gtx_vld_reg;
  // file/frame buffers (moved to module scope for Verilog compatibility)
  integer fdbin, nbin, i_bin, nframe;
  reg [7:0] binbuf[0:16383]; // up to 16K bytes
  reg [63:0] frame64;
  reg [1:0] frame_vld;
  integer nbytes, nwords;
  integer k;
  // CSV/file parser variables
  integer fd;
  reg [8*256:1] line;
  integer r;
  reg [31:0] addr32;
  reg [31:0] data32;
  integer addr_iter;
  // default cfg register range (module scope)
  localparam [31:0] CFG_REG_START = 32'h00000000;
  localparam [31:0] CFG_REG_END   = 32'h000000FC;

  // DUT instantiation
  alpg_top #(
    .GT_LANE(4)
  ) uut (
    .fpga_clk_p      (fpga_clk_p),
    .fpga_clk_n      (fpga_clk_n),
    .gt_usrclk       (gt_usrclk ),
    .dut_din         ({16{1'b0}}),
    .pat_drv0_bus    (),
    .pat_drv1_bus    (),
    .pat_dio_bus     (),
    .tx_pck_suspend  (tx_pck_suspend),
    .rx_pck_suspend  (),
    .gtp_rst_done    (),
    .alpg_dps_start  (),
    .zynq_dps_busy   (),
`ifdef SIM
  .sim_ddr_gt_rx_data(ddr_data_reg),
  .sim_ddr_gt_rx_data_vld(ddr_vld_reg),
  .sim_rx_data_sof(sof_reg),
  .sim_rx_data_eof(eof_reg),
  .sim_gtx_cfg_addr(gtx_addr_reg),
  .sim_gtx_cfg_data(gtx_data_reg),
  .sim_gtx_cfg_vld(gtx_vld_reg),
`endif
    .gtx_rst_done    (gtx_rst_done),
    .cfg_num_rx      (cfg_num_rx),
    .alpg_rdy        ()
  );

  // 200 MHz differential clock: period = 5 ns, half = 2.5 ns
//  initial begin
//    forever begin
//      #2.5 fpga_clk_p = ~fpga_clk_p;
//      #2.5 fpga_clk_n = ~fpga_clk_n;
//      #10  gt_usrclk  = ~gt_usrclk; // 100 MHz user clock
//    end
//  end
always #2.5 fpga_clk_p = ~fpga_clk_p;
always #2.5 fpga_clk_n = ~fpga_clk_n;
always #10   gt_usrclk = ~gt_usrclk;
  // Waveform dump
  initial begin
    $dumpfile("alpg_top_tb.vcd");
    $dumpvars(0, alpg_top_tb);
  end

  // Simple monitor for alpg_start (internal net). Adjust hierarchical name if needed.
  initial begin
    // small delay to allow nets to be created
    #1;
    $display("[TB] Monitoring internal alpg_start (hier: uut.alpg_start)");
    // Print on changes (if signal exists)
    // If your simulator does not allow watching internal wires this way, remove these lines and use waveform viewer.
    $display("[TB] Time    alpg_start");
    $monitor("[TB] %0t  %b", $time, uut.alpg_start);
  end



  // Helper task: force rx_data bus / vld / sof / eof for several sys_clk cycles
  task automatic send_rx_frame;
    input [127:0] data_in; // assumes GT_LANE*GT_LANE_DW = 128 for GT_LANE=4, GT_LANE_DW=32
    input [3:0]   vld_in;
    input         sof_in;
    input         eof_in;
    input integer cycles_hold; // number of sys_clk cycles to hold
    integer i;
    begin
      // copy automatic inputs into module-level regs to avoid forcing automatic vars
      db = data_in;
      vb = vld_in;
      sof_reg = sof_in;
      eof_reg = eof_in;
      // Use hierarchical force to override internal wires inside uut using module regs
      force uut.rx_data_bus = db;
      force uut.rx_data_vld_bus = vb;
      force uut.rx_data_sof = sof_reg;
      force uut.rx_data_eof = eof_reg;
      for (i=0;i<cycles_hold;i=i+1) begin
        @(posedge uut.sys_clk);
      end
      // release forces
      release uut.rx_data_bus;
      release uut.rx_data_vld_bus;
      release uut.rx_data_sof;
      release uut.rx_data_eof;
      // give one sys_clk for internal processing
      @(posedge uut.sys_clk);
    end
  endtask

  // Drive 128-bit frames directly into uut.ddr_gt_rx_data and related signals
  task automatic send_ddr_frame;
    input [63:0] data_in;
    input [1:0]   vld_in;
    input         sof_in;
    input         eof_in;
    input integer cycles_hold;
    integer i;
    begin
      ddr_data_reg = data_in;
      ddr_vld_reg  = vld_in;
      sof_reg = sof_in;
      eof_reg = eof_in;
`ifdef SIM
      // Drive DUT via top-level SIM ports (no hierarchical force)
      $display("[TB] SIM drive ddr_gt_rx_data=0x%0h vld=%b sof=%b eof=%b", ddr_data_reg, ddr_vld_reg, sof_reg, eof_reg);
      for (i=0;i<cycles_hold;i=i+1) begin
        @(posedge uut.gt_usrclk);
      end
      // clear validity/markers
      ddr_vld_reg = {2{1'b0}};
      sof_reg = 1'b0;
      eof_reg = 1'b0;
      @(posedge uut.gt_usrclk);
`else
      $display("[TB] forcing ddr_gt_rx_data=0x%0h vld=%b sof=%b eof=%b", ddr_data_reg, ddr_vld_reg, sof_reg, eof_reg);
      force uut.ddr_gt_rx_data = ddr_data_reg;
      force uut.ddr_gt_rx_data_vld = ddr_vld_reg;
      force uut.rx_data_sof = 1'b0;
      force uut.rx_data_eof = eof_reg;
      for (i=0;i<cycles_hold;i=i+1) begin
        @(posedge uut.gt_usrclk);
      end
      // clear vld/sof/eof after holding, then release forced signals
      force uut.ddr_gt_rx_data_vld = {2{1'b0}};
      force uut.rx_data_sof = 1'b0;
      force uut.rx_data_eof = 1'b0;
      @(posedge uut.gt_usrclk);
      release uut.ddr_gt_rx_data;
      release uut.ddr_gt_rx_data_vld;
      release uut.rx_data_sof;
      release uut.rx_data_eof;
`endif
    end
  endtask

    // Wrapper to send frames at ~50 MHz spacing using fpga clock (200 MHz)
    // 200 MHz fpga_clk_p -> posedge every 5 ns; 4 posedges = 20 ns = 50 MHz period
    task automatic send_ddr_frame_50M;
      input [63:0] data_in;
      input [1:0]   vld_in;
      input         sof_in;
      input         eof_in;
      input integer cycles_hold;
      integer wait_i;
      begin
        send_ddr_frame(data_in, vld_in, sof_in, eof_in, cycles_hold);
        // wait 4 fpga clock posedges to achieve ~50 MHz spacing
        for (wait_i = 0; wait_i < 4; wait_i = wait_i + 1) begin
          @(posedge fpga_clk_p);
        end
      end
    endtask

  // Helper task: write register via lower lanes mapping
  // Mapping in alpg_top: gtx_cfg_addr = rx_data_bus[31:0], gtx_cfg_data = rx_data_bus[63:32], gtx_cfg_vld = rx_data_vld_bus[0]
  task automatic write_reg;
    input [31:0] addr;
    input [31:0] data;
    begin
    // copy into module-scope regs so RHS does not reference automatic vars
    gtx_addr_reg = addr;
    gtx_data_reg = data;
  `ifdef SIM
    // Drive DUT via top-level SIM ports (no hierarchical force)
    gtx_vld_reg  = 1'b1;
    $display("[TB] SIM write addr=0x%0h data=0x%0h vld=1", gtx_addr_reg, gtx_data_reg);
    @(posedge uut.gt_usrclk);
    // deassert validity
    gtx_vld_reg = 1'b0;
    @(posedge uut.gt_usrclk);
  `else
    gtx_vld_reg  = 1'b1;
    $display("[TB] forcing gtx_cfg addr=0x%0h data=0x%0h vld=1", gtx_addr_reg, gtx_data_reg);
    force uut.gtx_cfg_addr = gtx_addr_reg;
    force uut.gtx_cfg_data = gtx_data_reg;
    force uut.gtx_cfg_vld = gtx_vld_reg;
    @(posedge uut.gt_usrclk);
    // deassert then release
    gtx_vld_reg = 1'b0;
    force uut.gtx_cfg_vld = gtx_vld_reg;
    @(posedge uut.gt_usrclk);
    release uut.gtx_cfg_addr;
    release uut.gtx_cfg_data;
    release uut.gtx_cfg_vld;
  `endif
    end
  endtask

  // Main stimulus: sequence described by user
  initial begin
    force uut.zynq_dps_busy = 'd0;
    // Wait some time for internal clocks/initialization
    #2000; // 2 us for everything to settle

    force uut.cfg_alpg_data_type = 'd2;
    repeat (10) @(posedge uut.gt_usrclk);
    
    $display("[TB] clearing uut.cfg_alpg_data_type");

    force uut.rx_data_sof = 'd1;
    @(posedge uut.gt_usrclk);
    force uut.rx_data_sof = 'd0;
    @(posedge uut.gt_usrclk);
    $display("[TB] clearing uut.cfg_alpg_data_type");

    $display("[TB] STEP 1: Configure data flow (from sim/function_converted_0128.pbd)");
    // Attempt to open binary file from several likely locations so simulators
    // with different working directories still find it. We try relative path
    // 'sim/function_converted_0128.pbd', plain filename, and an absolute workspace path.
    fdbin = $fopen("sim/function_converted_0128.pbd", "rb");
    if (fdbin == 0) begin
      $display("[TB] WARNING: sim/function_converted_0128.pbd not found at 'sim/function_converted_0128.pbd', trying './function_converted_0128.pbd'");
      fdbin = $fopen("function_converted_0128.pbd", "rb");
    end
    if (fdbin == 0) begin
      $display("[TB] WARNING: not found at './function_converted_0128.pbd', trying absolute path 'e:/code/alpg_code/sim/function_converted_0128.pbd'");
      fdbin = $fopen("e:/code/alpg_code/sim/function_converted_0128.pbd", "rb");
    end
    if (fdbin == 0) begin
      $display("[TB] WARNING: not found with forward-slash absolute path, trying backslash absolute path 'E:\\code\\alpg_code\\sim\\function_converted_0128.pbd'");
      fdbin = $fopen("E:\\code\\alpg_code\\sim\\function_converted_0128.pbd", "rb");
    end
    $display("[TB] fdbin handle = %0d", fdbin);
    if (fdbin == 0) begin
      $display("[TB] ERROR: Cannot open function_converted_0128.pbd from any tried location.");
      $display("[TB] Tried paths: 'sim/function_converted_0128.pbd', './function_converted_0128.pbd', 'e:/code/alpg_code/sim/function_converted_0128.pbd'");
      // Try to show simulator working directory and listing (best-effort).
      // These $system calls may or may not be supported in all simulators.
      $display("[TB] NOTE: simulator does not support $system calls so TB cannot show working directory here.");
      $display("[TB] Please run the following on the host to inspect paths from your simulation working directory:");
      $display("[TB] PowerShell: Test-Path .\\sim\\function_converted_0128.pbd ; Get-Item .\\sim\\function_converted_0128.pbd -ErrorAction SilentlyContinue | Format-List FullName,Length");
      $display("[TB] PowerShell: Get-ChildItem -Path .\\sim | Select-Object Name,Length");
      $display("[TB] Or in cmd: dir sim");
      $display("[TB] Falling back to default in-TB data flow (no file)");
      // fallback: use default example data flow
      $display("[TB] ERROR: Cannot open sim/.pbd, fallback to默认数据�?????");
      // fallback: 仍然用原有例�?????
      db = 128'd0;
      db[127:96] = 32'hDEADBEEF;
      db[95:64]  = 32'hCAFEBABE;
      vb = 4'b1100;
      // map upper two lanes validity (bits 3:2) to ddr vld (2 bits)
      send_ddr_frame(db, vb[3:2], 1'b1, 1'b1, 3);
    end else begin
      // 读取全部内容到binbuf
      nbin = 0;
      while (!$feof(fdbin) && nbin < 16384) begin
        binbuf[nbin] = $fgetc(fdbin);
        nbin = nbin + 1;
      end
      $fclose(fdbin);
      $display("[TB] Loaded %0d bytes from sim/function_converted_0128.pbd", nbin);
      nwords = nbin / 8;
      if (nbin % 8 != 0) nwords = nwords + 1;
      for (i_bin = 0; i_bin < nwords; i_bin = i_bin + 1) begin
        // 拼一�????? 8 字节 -> 64 bit
        frame64 = 64'd0;
        for (k = 0; k < 8; k = k + 1) begin
          if ((i_bin*8+k) < nbin)
            frame64[8*(7-k) +: 8] = binbuf[i_bin*8+k];
        end
        // SOF/EOF -> send to internal ddr interface (use 2-bit vld) at 50 MHz spacing
        send_ddr_frame(frame64, 2'b11, (i_bin==0), (i_bin==nwords-1), 1);
      end
      $display("[TB] 数据流配置完成，�?????%0d�?????", nwords);
    end

    $display("[TB] STEP 2: Configure registers (lower lanes) - loading from sim/cfg_regs_0128.csv if present");
    // Try to open CSV file in workspace: sim/cfg_regs_0128.csv
    // CSV format (simple): addr_hex,data_hex  (hex without or with 0x prefix both supported)
    fd = $fopen("sim/cfg_regs_0128.csv","r");
    if (fd == 0) begin
      $display("[TB] WARNING: sim/cfg_regs_0128.csv not found at 'sim/cfg_regs_0128.csv', trying './cfg_regs_0128.csv'");
      fd = $fopen("cfg_regs_0128.csv","r");
    end
    if (fd == 0) begin
      $display("[TB] WARNING: not found at './cfg_regs_0128.csv', trying absolute path 'e:/code/alpg_code/sim/cfg_regs_0128.csv'");
      fd = $fopen("e:/code/alpg_code/sim/cfg_regs_0128.csv","r");
    end
    if (fd == 0) begin
      $display("[TB] WARNING: trying backslash absolute path 'E:\\code\\alpg_code\\sim\\cfg_regs_0128.csv'");
      fd = $fopen("E:\\code\\alpg_code\\sim\\cfg_regs_0128.csv","r");
    end
    $display("[TB] fd handle = %0d", fd);
    if (fd == 0) begin
      $display("[TB] cfg_regs_0128.csv not found, falling back to default full-range writes");
      // Configure "all" cfg_core registers: default range CFG_REG_START .. CFG_REG_END step 4
      for (addr_iter = CFG_REG_START; addr_iter <= CFG_REG_END; addr_iter = addr_iter + 4) begin
        write_reg(addr_iter, addr_iter ^ 32'hA5A5A5A5);
      end
    end else begin
      $display("[TB] Opened sim/cfg_regs_0128.csv, parsing lines...");
      // optionally skip header line if it contains non-hex
      r = $fgets(line, fd);
      // If header looks like hex line (contains comma and hex) we will process it below
      // Rewind by moving file pointer back not supported; instead we'll attempt to sscanf each read line
      while (!$feof(fd)) begin
        r = $fgets(line, fd);
        if (r <= 0) begin
          // empty read - skip
        end
        // Try parsing two hex values separated by comma or whitespace
        // Accept formats like: 0x10,0x1234 or 10,1234 or 0A,FF
        // Use %h to parse hex tokens
        // Remove possible windows line endings by sscanf ignoring non-hex characters
        if ($sscanf(line, "%h , %h", addr32, data32) == 2) begin
          $display("[TB] CSV => write addr=0x%0h data=0x%0h", addr32, data32);
          write_reg(addr32, data32);
        end else if ($sscanf(line, "%d , %d", addr32, data32) == 2) begin
          // decimal fallback
          $display("[TB] CSV(dec) => write addr=0x%0h data=0x%0h", addr32, data32);
          write_reg(addr32, data32);
        end else begin
          // skip non-parseable lines (e.g., header)
          //$display("[TB] skipping line: %s", line);
        end
        // small spacing between writes
        repeat (1) @(posedge uut.sys_clk);
      end
      $fclose(fd);
      $display("[TB] Finished loading cfg_regs_0128.csv");
    end

    $display("[TB] STEP 3: assert alpg_start (forced) to start ALPG");
    // Drive internal alpg_start for simulation using $deposit (avoids 'force' parser issues)
    // Note: if your simulator does not support $deposit on hierarchical nets, you may
    // need to use the simulator GUI/tcl to force the net or adapt the DUT for test.
//    $display("[TB] forcing uut.alpg_start = 1'b1");
          repeat (10) @(posedge uut.sys_clk);
          force uut.alpg_start = 1'b1;
          @(posedge uut.sys_clk);
          $display("[TB] clearing uut.alpg_start");
          force uut.alpg_start = 1'b0;
          @(posedge uut.sys_clk);
          release uut.alpg_start;
//frm2
          //#20000
          //repeat (10) @(posedge uut.sys_clk);
          ////force uut.alpg_start_pc = 'hb9;
          //@(posedge uut.sys_clk);
          //force uut.alpg_start = 1'b1;
          //@(posedge uut.sys_clk);
          //$display("[TB] clearing uut.alpg_start");
          //force uut.alpg_start = 1'b0;
          //@(posedge uut.sys_clk);
          //release uut.alpg_start;

//restart
//          #13000
//          repeat (10) @(posedge uut.sys_clk);
//          force uut.alpg_start_pc = 'h60;
//          @(posedge uut.sys_clk);
//          force uut.alpg_restart = 1'b1;
//          @(posedge uut.sys_clk);
//          $display("[TB] clearing uut.alpg_restart");
//          force uut.alpg_restart = 1'b0;
//          @(posedge uut.sys_clk);
//          release uut.alpg_restart;
//    $display("[TB] Stimulus finished. Letting simulation run a bit more.");
    //repeat (200) @(posedge uut.sys_clk);
    //$display("[TB] Ending simulation.");
    //$finish;
//          #13000
//          repeat (10) @(posedge uut.sys_clk);
//          force uut.alpg_start_pc = 'h60;
//          @(posedge uut.sys_clk);
//          force uut.alpg_restart = 1'b1;
//          @(posedge uut.sys_clk);
//          $display("[TB] clearing uut.alpg_restart");
//          force uut.alpg_restart = 1'b0;
//          @(posedge uut.sys_clk);
//          release uut.alpg_restart;
//    $display("[TB] Stimulus finished. Letting simulation run a bit more.");
//          #13000
//          repeat (10) @(posedge uut.sys_clk);
//          force uut.alpg_start_pc = 'h60;
//          @(posedge uut.sys_clk);
//          force uut.alpg_restart = 1'b1;
//          @(posedge uut.sys_clk);
//          $display("[TB] clearing uut.alpg_restart");
//          force uut.alpg_restart = 1'b0;
//          @(posedge uut.sys_clk);
//          release uut.alpg_restart;
//    $display("[TB] Stimulus finished. Letting simulation run a bit more.");
//dps
//      // 循环检测alpg_dps_start上升沿
//      forever begin
//      // 等待alpg_dps_start上升沿
//      @(posedge uut.alpg_dps_start);
      
      // 检测到上升沿，等待100ns（20个sys_clk周期）
//      repeat (20) @(posedge uut.sys_clk);
      
      // 拉高zynq_dps_busy
//      force uut.zynq_dps_busy = 1'b1;
//      $display("[TB] alpg_dps_start上升沿检测到，100ns后拉高zynq_dps_busy");
      
      // 保持1us（200个sys_clk周期）
//      repeat (200) @(posedge uut.sys_clk);
      
      // 拉低zynq_dps_busy
//      force uut.zynq_dps_busy = 1'b0;
//      $display("[TB] zynq_dps_busy持续1us后拉低");
      
      // 等待一段时间后继续检测下一个上升沿
      //repeat (100) @(posedge uut.sys_clk);
//      end
  end

  // TODO: If simulator gives errors about hierarchical forces, change the force targets
  // to the proper hierarchical paths. Example: uut.alpg_ctrl_core_inst.rx_data_bus
  // or adjust instance name `uut` if you instantiate DUT with different name.

endmodule
