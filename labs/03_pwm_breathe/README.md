# 实验 03：PWM 呼吸灯

## 目标

用板上 200 MHz 差分时钟驱动 D16，让 LED 逐渐变亮、再逐渐变暗。按下 PL 用户按键时复位亮度与计数器。

## 文件

- `led_breathe.v`：`IBUFDS` 差分时钟输入、8 位 PWM 计数器、亮度变化计数器与低有效复位。默认 `STEP_CYCLES = 390_625`。
- `led_breathe.xdc`：时钟 AE5 / AF5、按键 AE14、LED AE15，以及 5 ns 时钟周期约束。
- `tb_led_breathe.v`：行为仿真测试文件，使用 `STEP_CYCLES(10)` 缩短观察时间。

## 证据与结果

- **板上观察**：将生成的比特流通过 JTAG 下载后，D16 出现渐亮、渐暗的效果。此项来自实际操作时的目视反馈；未测量光强或周期。
- **行为仿真**：`brightness` 从 `00` 增加到 `ff`，`increasing` 随后由 1 变为 0；亮度再降到 `00` 并重新增加，方向位回到 1。仿真中每 10 个 5 ns 时钟周期更新一级亮度。
- **实现报告**：WNS 为 +3.544 ns，WHS 为 +0.055 ns，WPWS 为 +2.225 ns；截图中的三类失败端点数均为 0。布线后的 DRC 报告显示 `Checks found: 0`。已生成 `led_breathe.bit`，但比特流属于生成文件，不纳入仓库。

## 原理与计算

- `pwm_counter` 是 8 位计数器，经过 256 个时钟周期回绕。200 MHz 时钟周期为 5 ns，所以 PWM 周期是 `256 × 5 ns = 1.28 µs`，频率约 781.25 kHz。
- 当 `pwm_counter < brightness` 时，`pl_led` 输出 0。本板的 D16 实测为低电平点亮，因此 `brightness` 越大，一个 PWM 周期内 LED 点亮的比例越高。`brightness = 0` 时熄灭，`brightness = 255` 时点亮比例为 `255 / 256 ≈ 99.6%`。
- 默认每 `390_625 × 5 ns = 1.953125 ms` 改变一级亮度。从 0 到 255 再到 0 共 510 级变化，计算得到完整呼吸周期约 `510 × 1.953125 ms = 0.996 s`。这是由设计参数推算的周期，不是实测周期。
- 测试文件把 `STEP_CYCLES` 改为 10，使每级只需 50 ns，完整亮度往返约 25.5 µs。这个加速仿真验证了亮度计数与方向切换；此时亮度变化快于一个 PWM 周期，不能用该波形直接评价人眼看到的平滑程度。

## 学到的知识

1. PWM 用固定周期内的点亮时间比例控制 LED 的平均亮度，不需要连续改变输出电压。
2. 两个计数器承担不同任务：`pwm_counter` 生成快速 PWM，`step_counter` 控制缓慢的亮度变化。
3. `brightness` 是 8 位寄存器，范围为 0～255；`increasing` 决定亮度递增或递减。
4. XDC 中的 5 ns 约束供时序分析使用；仿真、综合、实现、DRC 和上板观察分别验证不同环节。

## 在 Vivado 重建

使用 Vivado 2025.2 新建 RTL 工程，器件选 `xczu4ev-sfvc784-1-i`。将 `led_breathe.v` 加入 Design Sources，`led_breathe.xdc` 加入 Constraints，`tb_led_breathe.v` 加入 Simulation Sources。运行 Behavioral Simulation，把 `dut/brightness` 和 `dut/increasing` 加入波形，选择 Restart、Run All 查看一轮亮度变化。随后运行综合、实现、生成比特流，通过 Hardware Manager 给 `xczu4_0` 下载。若需重新开始呼吸周期，可按一下并松开 PL 用户按键。
