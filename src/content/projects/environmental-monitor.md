---
title: STM32F407 环境监测终端
summary: 4.3 寸触摸屏本地显示 + ESP8266 WiFi 上报 + 红外遥控，配套 Python 图形化上位机。
period: 2025.09 – 2026.11
stack: [STM32F407, C, FSMC, I2C, UART, ESP8266 AT, TCP/JSON, Python, SQLite]
cover: /projects/envmonitor.png
github: https://github.com/Duanbit/STM32F407-EnvMonitor
order: 1
---

## 项目背景

想做一个“完整闭环”的嵌入式项目：不只是点灯读传感器，而是从屏幕、触摸、存储、联网到电脑端软件全部自己实现，用来检验对 STM32 全链路的掌握程度。

## 硬件与架构

- 主控：STM32F407ZGT6，外部 25 MHz 晶振，PLL 倍频到 168 MHz；
- 显示：4.3 寸 480×800 OTM8009A，FSMC 8080-16bit 接口；
- 触摸：GT911，软件 I2C（SCL=PD7，SDA=PD3）；
- 联网：板载 ESP8266，USART3 AT 指令；
- 遥控：HS0038B 红外接收头，接 PA8。

主循环采用裸机调度：采集 → 刷新界面 → 触摸 → 红外 → WiFi 上报，各模块用 `HAL_GetTick()` 做时间片。

## 我做了什么

### 1. 屏幕驱动移植

OTM8009A 不是标准 DCS 指令集，必须使用 NT35510 风格的 16 位命令协议：

```c
LCD_WRITE_CMD((cmd << 8) | index);
LCD_WRITE_DATA(value);
```

移植厂商初始化序列后解决黑屏/花屏；同时发现这块板子的 **PF11 不能拉低**（会整板掉电），最终改用面板软复位。

### 2. 中文字库

把 SimHei 16×16 渲染成 32 字节点阵，运行时 UTF-8 解码 → 查表 → 逐点写 GRAM，不依赖任何 GUI 框架。

### 3. 触摸坐标标定

GT911 报的是横屏坐标，按实测四点反推映射：

```c
screen_x = 479 - raw_y;
screen_y = raw_x;
```

再配合单点过滤和 300 ms 防抖，按钮命中率从“经常点不中”提升到稳定可用。

### 4. 红外遥控

用 DWT 周期计数器测量下降沿间隔，严格校验 13.5 ms 帧头与“命令/反码”互补关系，映射 7 个按键完成启停、调阈值、翻页。

### 5. 参数持久化

Flash 扇区整块擦除 → 按字写入，数据结构带 magic + CRC16，读出校验失败自动回退默认值。

### 6. WiFi 上报与上位机

ESP8266 状态机：复位 → AT → CWMODE → CWJAP → CIPSTART → 每秒 JSON；发送失败重试一次，TCP 断开只重连不重新联网。

电脑端 Python + Tkinter 一键启动：自动识别本机 IP 与串口、下发服务器地址、实时表格、SQLite 入库、CSV 导出，PyInstaller 打包单文件 exe。

## 结果

- 固件 0 Error / 0 Warning，RAM 占用约 9 KB；
- 屏幕、触摸、红外、WiFi、上位机全部跑通；
- 服务器 IP 支持串口下发并存入 Flash，换网络无需重新编译。

## 收获

最大的收获不是“会用了某个外设”，而是学会了**用示波器、逻辑分析和对照手册定位问题**：黑屏、坐标乱跳、HardFault 这些坑，最后都是靠“看现象 → 查手册 → 做实验 → 验证”解决的。
