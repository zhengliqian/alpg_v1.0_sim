# ALPG GTP Core 仿真测试说明

## 项目概述

本项目提供了一个专门用于测试 `alpg_gtp_core` 模块的仿真测试用例，特别关注测试4个GT lane中两两一组数据不同步的多种情况。测试用例可以在Vivado环境中运行。

## 目录结构

```
gtp_sim/
├── alpg_gtp_core.v          # GTP核心模块
├── alpg_gtp_defrm.v         # GTP解帧模块
├── alpg_gtp_frming.v        # GTP成帧模块
├── alpg_gtp_core_tb.v       # GTP核心模块测试用例
├── create_gtp_sim_project.tcl  # Vivado项目创建脚本
└── README.md                # 本说明文件
```

## 使用方法

### 在Vivado中运行仿真

1. 打开Vivado软件
2. 在Vivado Tcl控制台中，导航到 `gtp_sim` 目录：
   ```tcl
   cd <path_to_gtp_sim>
   ```
3. 运行Tcl脚本创建项目：
   ```tcl
   source create_gtp_sim_project.tcl
   ```
4. 打开创建的项目：
   ```tcl
   open_project vivado_project/alpg_gtp_core_sim.xpr
   ```
5. 在Flow Navigator中，展开"Simulation"，点击"Run Simulation" → "Run Behavioral Simulation"
6. 观察仿真结果，检查波形和控制台输出

### 直接使用仿真器（如ModelSim）

如果您希望使用其他仿真器，可以直接编译以下文件：

```
alpg_gtp_core.v
alpg_gtp_defrm.v
alpg_gtp_frming.v
alpg_gtp_core_tb.v
```

## 测试用例说明

测试用例设计用于测试4个GT lane中，lane0/1和lane2/3两两一组数据不同步的多种情况：

### 测试场景

1. **测试用例1：所有lane同步**
   - 所有lane没有延迟
   - 验证基本功能是否正常

2. **测试用例2：lane0/1领先lane2/3 1个周期**
   - lane2/3有1个周期的延迟
   - 测试短时间不同步情况

3. **测试用例3：lane2/3领先lane0/1 1个周期**
   - lane0/1有1个周期的延迟
   - 测试反向不同步情况

4. **测试用例4：lane0/1领先lane2/3 2个周期**
   - lane2/3有2个周期的延迟
   - 测试中等时间不同步情况

5. **测试用例5：lane2/3领先lane0/1 2个周期**
   - lane0/1有2个周期的延迟
   - 测试反向中等不同步情况

6. **测试用例6：最大不同步（3个周期）**
   - lane0/1有2个周期延迟，lane2/3有3个周期延迟
   - 测试极端不同步情况

### 测试流程

1. 等待GTP模块初始化完成
2. 配置发送数据参数
3. 发送测试数据（每个lane发送不同的数据）
4. 接收数据并检查完整性
5. 报告测试结果

## 仿真特性

### 改进的GT仿真模型

测试用例中包含了一个改进的GT仿真模型 `alpg_gtp_sim_with_delay`，支持：
- 可配置的lane延迟
- lane pair（0/1和2/3）之间的不同步测试
- 最多3个周期的延迟模拟

### 错误检测

测试用例自动检测并报告以下错误：
- 帧头错误
- 数据数量错误

### 可视化输出

仿真过程中，控制台会显示：
- 测试用例执行状态
- RX数据接收情况
- 错误检测结果
- 测试用例通过/失败信息

## 注意事项

1. 本测试用例使用的FPGA器件为 `xc7a100tcsg324-1`（Artix-7系列），这是一个在大多数Vivado安装中都可用的器件。如果需要使用其他器件，可以：
   - 在Vivado中运行 `list_parts` 命令查看可用器件
   - 修改Tcl脚本中的 `part` 参数
   - 或者在创建项目后通过Vivado GUI更改器件

2. 默认仿真运行时间为100微秒，如果需要更长的仿真时间，请修改Tcl脚本中的 `xsim.simulate.runtime` 参数

3. 测试用例假设所有GT lane的工作频率为50MHz，数据宽度为32位

4. 仿真结果会自动保存为VCD格式的波形文件 `alpg_gtp_core_tb.vcd`

## 技术支持

如果您在使用本测试用例时遇到问题，请检查：

1. 所有文件是否都在正确的目录中
2. Vivado版本是否与设计兼容（推荐使用Vivado 2020.2或更高版本）
3. 仿真参数是否正确配置

## 版本历史

- v1.0：初始版本，支持基本的不同步测试场景